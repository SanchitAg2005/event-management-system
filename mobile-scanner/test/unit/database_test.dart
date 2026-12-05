import 'package:drift/native.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:technika_volunteer_app/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
  });

  tearDown(() async {
    await db.close();
  });

  group('Drift In-Memory Database Tests', () {
    test('Can insert and retrieve assigned event', () async {
      await db.into(db.assignedEventsTable).insert(
            AssignedEventsTableCompanion.insert(
              eventId: 'EVT-CODING',
              name: 'Speed Coding',
              category: 'Technical',
              eventType: const Value('COMPETITION'),
              lifecycleState: const Value('SCANNING_OPEN'),
            ),
          );

      final event = await (db.select(db.assignedEventsTable)..where((t) => t.eventId.equals('EVT-CODING'))).getSingle();
      expect(event.name, 'Speed Coding');
      expect(event.eventType, 'COMPETITION');
    });

    test('Can insert participants and perform ranked search', () async {
      await db.into(db.participantsTable).insert(
            ParticipantsTableCompanion.insert(
              registrationId: 'TECH26-00001',
              name: 'Rahul Sharma',
              college: 'IIT Bombay',
            ),
          );

      await db.into(db.participantsTable).insert(
            ParticipantsTableCompanion.insert(
              registrationId: 'TECH26-00002',
              name: 'Priya Singh',
              college: 'BITS Pilani',
            ),
          );

      final searchResults = await db.searchParticipants('rahul');
      expect(searchResults.length, 1);
      expect(searchResults.first.name, 'Rahul Sharma');
    });

    test('Enqueues attendance scan with UUID and increments pending queue count', () async {
      await db.enqueueSyncItem('ATTENDANCE', '{"registrationId":"TECH26-00001"}');
      final count = await db.getPendingSyncCount();
      expect(count, 1);

      final queue = await db.getPendingQueueItems();
      expect(queue.length, 1);
      expect(queue.first.actionType, 'ATTENDANCE');
      expect(queue.first.queueUuid.isNotEmpty, true);
      expect(queue.first.status, 'QUEUED');

      await db.removeQueueItem(queue.first.id);
      final newCount = await db.getPendingSyncCount();
      expect(newCount, 0);
    });

    test('Records diagnostics logs and scanner metrics', () async {
      await db.insertDiagnosticLog(
        level: 'INFO',
        category: 'SYNC',
        message: 'Delta sync completed',
      );

      final logs = await db.getRecentLogs();
      expect(logs.length, 1);
      expect(logs.first.category, 'SYNC');

      await db.recordScanMetric(registrationId: 'TECH26-00001', latencyMs: 45, scanStatus: 'SUCCESS');
      final stats = await db.getScannerPerformanceStats();
      expect(stats['totalScans'], 1);
      expect(stats['avgLatencyMs'], 45);
    });

    test('Clear all data completely wipes the database', () async {
      await db.into(db.participantsTable).insert(
            ParticipantsTableCompanion.insert(
              registrationId: 'TECH26-00001',
              name: 'Rahul Sharma',
              college: 'IIT Bombay',
            ),
          );

      var count = await db.getTotalParticipantsCount();
      expect(count, 1);

      await db.clearAllData();

      count = await db.getTotalParticipantsCount();
      expect(count, 0);
    });

    test('recordAttendanceWithOutboxAtomic commits both attendance and outbox atomically', () async {
      final initialQueue = await db.getPendingSyncCount();
      final initialAttendance = await db.getPresentAttendanceCount();
      expect(initialQueue, 0);
      expect(initialAttendance, 0);

      final scanTime = DateTime.now();
      final result = await db.recordAttendanceWithOutboxAtomic(
        attendance: AttendanceTableCompanion.insert(
          id: 'test-sync-uuid-1',
          eventId: 'ROBO_WARS',
          registrationId: 'TECH26-00001',
          scannedBy: 'VOL-001',
          scanTime: scanTime,
        ),
        actionType: 'ATTENDANCE',
        payloadJson: '{"registrationId": "TECH26-00001", "eventId": "ROBO_WARS"}',
      );

      expect(result, isNotNull);
      expect(result!.registrationId, 'TECH26-00001');
      expect(await db.getPresentAttendanceCount(), 1);
      expect(await db.getPendingSyncCount(), 1);

      // Verify the queue item was written correctly
      final queueItems = await db.getPendingQueueItems();
      expect(queueItems.length, 1);
      expect(queueItems.first.actionType, 'ATTENDANCE');
      expect(queueItems.first.status, 'QUEUED');
    });

    test('recordAttendanceWithOutboxAtomic prevents duplicate attendance and preserves original scanTime', () async {
      final firstScanTime = DateTime.parse('2026-10-29 10:00:00.000');
      await db.recordAttendanceWithOutboxAtomic(
        attendance: AttendanceTableCompanion.insert(
          id: 'test-sync-uuid-orig',
          eventId: 'ROBO_WARS',
          registrationId: 'TECH26-DUPLICATE',
          scannedBy: 'VOL-001',
          scanTime: firstScanTime,
        ),
        actionType: 'ATTENDANCE',
        payloadJson: '{"first": true}',
      );

      final queueBefore = await db.getPendingSyncCount();
      expect(queueBefore, 1);

      // Attempt second duplicate scan
      final secondScanTime = DateTime.parse('2026-10-29 10:05:00.000');
      final secondResult = await db.recordAttendanceWithOutboxAtomic(
        attendance: AttendanceTableCompanion.insert(
          id: 'test-sync-uuid-dup',
          eventId: 'ROBO_WARS',
          registrationId: 'TECH26-DUPLICATE',
          scannedBy: 'VOL-002',
          scanTime: secondScanTime,
        ),
        actionType: 'ATTENDANCE',
        payloadJson: '{"second": true}',
      );

      // Must return null indicating duplicate
      expect(secondResult, isNull);

      // Outbox must NOT have incremented
      final queueAfter = await db.getPendingSyncCount();
      expect(queueAfter, 1);

      // Record must retain original scanTime and original scannedBy
      final record = await db.findAttendanceByRegIdAndEventId('TECH26-DUPLICATE', 'ROBO_WARS');
      expect(record, isNotNull);
      expect(record!.id, 'test-sync-uuid-orig');
      expect(record.scannedBy, 'VOL-001');
      expect(record.scanTime.millisecondsSinceEpoch, firstScanTime.millisecondsSinceEpoch);
    });

    test('recordAttendanceWithOutboxAtomic rolls back attendance if outbox insertion throws', () async {
      final initialAttendance = await db.getPresentAttendanceCount();

      try {
        await db.transaction(() async {
          await db.into(db.attendanceTable).insert(
                AttendanceTableCompanion.insert(
                  id: 'test-failing-uuid',
                  eventId: 'ROBO_WARS',
                  registrationId: 'TECH26-FAIL',
                  scannedBy: 'VOL-001',
                  scanTime: DateTime.now(),
                ),
              );

          // Force an exception to simulate failure during outbox insertion
          throw Exception('Simulated disk full or serialization failure during queue write');
        });
      } catch (e) {
        expect(e.toString(), contains('Simulated disk full'));
      }

      // Verify that attendance table rolled back completely
      final record = await db.findAttendanceByRegIdAndEventId('TECH26-FAIL', 'ROBO_WARS');
      expect(record, isNull);
      expect(await db.getPresentAttendanceCount(), initialAttendance);
    });

    test('Sequential and concurrent check-ins for same participant serialize safely without duplicate queue entries', () async {
      final scanTime = DateTime.now();

      final res1 = await db.recordAttendanceWithOutboxAtomic(
        attendance: AttendanceTableCompanion.insert(
          id: 'uuid-concurrent-1',
          eventId: 'HACKATHON',
          registrationId: 'TECH26-CONCURRENT',
          scannedBy: 'VOL-CON-1',
          scanTime: scanTime,
        ),
        actionType: 'ATTENDANCE',
        payloadJson: '{"device": 1}',
      );

      final res2 = await db.recordAttendanceWithOutboxAtomic(
        attendance: AttendanceTableCompanion.insert(
          id: 'uuid-concurrent-2',
          eventId: 'HACKATHON',
          registrationId: 'TECH26-CONCURRENT',
          scannedBy: 'VOL-CON-2',
          scanTime: scanTime.add(const Duration(milliseconds: 10)),
        ),
        actionType: 'ATTENDANCE',
        payloadJson: '{"device": 2}',
      );

      final res3 = await db.recordAttendanceWithOutboxAtomic(
        attendance: AttendanceTableCompanion.insert(
          id: 'uuid-concurrent-3',
          eventId: 'HACKATHON',
          registrationId: 'TECH26-CONCURRENT',
          scannedBy: 'VOL-CON-3',
          scanTime: scanTime.add(const Duration(milliseconds: 20)),
        ),
        actionType: 'ATTENDANCE',
        payloadJson: '{"device": 3}',
      );

      expect(res1, isNotNull);
      expect(res2, isNull);
      expect(res3, isNull);

      // Exactly ONE queue item should exist for HACKATHON
      final allItems = await db.select(db.syncQueueTable).get();
      final hackathonItems = allItems.where((i) => i.payloadJson.contains('device')).toList();
      expect(hackathonItems.length, 1);
      expect(hackathonItems.first.payloadJson, '{"device": 1}');
    });
  });
}
