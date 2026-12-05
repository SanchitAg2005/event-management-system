import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  VolunteersTable,
  AssignedEventsTable,
  ParticipantsTable,
  AttendanceTable,
  WinnersTable,
  NotificationsTable,
  ContactsTable,
  SyncQueueTable,
  DiagnosticsLogsTable,
  ScannerMetricsTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.connection);

  @override
  int get schemaVersion => 3;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'technika_volunteer.db',
      native: const DriftNativeOptions(
        shareAcrossIsolates: true,
      ),
    );
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(diagnosticsLogsTable);
            await m.createTable(scannerMetricsTable);
            await m.addColumn(syncQueueTable, syncQueueTable.queueUuid);
            await m.addColumn(syncQueueTable, syncQueueTable.status);
          }
          if (from < 3) {
            // Re-create winners table to ensure 3-column composite PK: (event_id, position, registration_id)
            await m.drop(winnersTable);
            await m.createTable(winnersTable);
          }
        },
      );

  // Clean wipe on explicit Logout or Cache Wipe
  Future<void> clearAllData() async {
    await transaction(() async {
      await delete(volunteersTable).go();
      await delete(assignedEventsTable).go();
      await delete(participantsTable).go();
      await delete(attendanceTable).go();
      await delete(winnersTable).go();
      await delete(notificationsTable).go();
      await delete(contactsTable).go();
      await delete(syncQueueTable).go();
      await delete(scannerMetricsTable).go();
    });
  }

  // Smart Ranked Participants Search (Exact -> Starts With -> Contains)
  Future<List<ParticipantsTableData>> searchParticipants(String query) async {
    final cleanQuery = query.trim().toUpperCase();
    if (cleanQuery.isEmpty) {
      return (select(participantsTable)..orderBy([(t) => OrderingTerm(expression: t.name, mode: OrderingMode.asc)])).get();
    }

    final allMatches = await (select(participantsTable)
          ..where((t) =>
              t.registrationId.contains(cleanQuery) |
              t.name.upper().contains(cleanQuery) |
              t.college.upper().contains(cleanQuery)))
        .get();

    allMatches.sort((a, b) {
      final aReg = a.registrationId.toUpperCase();
      final bReg = b.registrationId.toUpperCase();
      final aName = a.name.toUpperCase();
      final bName = b.name.toUpperCase();

      if (aReg == cleanQuery && bReg != cleanQuery) return -1;
      if (bReg == cleanQuery && aReg != cleanQuery) return 1;

      final aStarts = aReg.startsWith(cleanQuery) || aName.startsWith(cleanQuery);
      final bStarts = bReg.startsWith(cleanQuery) || bName.startsWith(cleanQuery);
      if (aStarts && !bStarts) return -1;
      if (bStarts && !aStarts) return 1;

      return aName.compareTo(bName);
    });

    return allMatches;
  }

  // Smart Ranked Present-Only Search
  /// If [requireAttendance] is false (e.g. for non-technical events where scanner is disabled),
  /// searches across all participants directly without filtering by attendance table.
  Future<List<ParticipantsTableData>> searchPresentParticipants(
    String query, {
    bool requireAttendance = true,
  }) async {
    final cleanQuery = query.trim().toUpperCase();

    if (!requireAttendance) {
      return searchParticipants(cleanQuery);
    }

    final presentRegIds = await (select(attendanceTable)
          ..where((a) => a.present.equals(true)))
        .map((a) => a.registrationId)
        .get();

    if (presentRegIds.isEmpty) return [];

    List<ParticipantsTableData> matches;
    if (cleanQuery.isEmpty) {
      matches = await (select(participantsTable)
            ..where((p) => p.registrationId.isIn(presentRegIds))
            ..orderBy([(t) => OrderingTerm(expression: t.name, mode: OrderingMode.asc)]))
          .get();
    } else {
      matches = await (select(participantsTable)
            ..where((p) =>
                p.registrationId.isIn(presentRegIds) &
                (p.registrationId.contains(cleanQuery) |
                    p.name.upper().contains(cleanQuery) |
                    p.college.upper().contains(cleanQuery))))
          .get();
    }

    matches.sort((a, b) {
      final aReg = a.registrationId.toUpperCase();
      final bReg = b.registrationId.toUpperCase();
      final aName = a.name.toUpperCase();
      final bName = b.name.toUpperCase();

      if (aReg == cleanQuery && bReg != cleanQuery) return -1;
      if (bReg == cleanQuery && aReg != cleanQuery) return 1;

      final aStarts = aReg.startsWith(cleanQuery) || aName.startsWith(cleanQuery);
      final bStarts = bReg.startsWith(cleanQuery) || bName.startsWith(cleanQuery);
      if (aStarts && !bStarts) return -1;
      if (bStarts && !aStarts) return 1;

      return aName.compareTo(bName);
    });

    return matches;
  }

  // Attendance Queries
  Future<AttendanceTableData?> findAttendanceByRegId(String registrationId) {
    return (select(attendanceTable)
          ..where((t) => t.registrationId.upper().equals(registrationId.toUpperCase()))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<AttendanceTableData?> findAttendanceByRegIdAndEventId(String registrationId, String eventId) {
    return (select(attendanceTable)
          ..where((t) =>
              t.registrationId.upper().equals(registrationId.toUpperCase()) &
              t.eventId.upper().equals(eventId.toUpperCase()))
          ..limit(1))
        .getSingleOrNull();
  }

  // Counts for Dashboard
  Future<int> getTotalParticipantsCount() async {
    final count = countAll();
    final query = selectOnly(participantsTable)..addColumns([count]);
    return await query.map((row) => row.read(count)!).getSingle();
  }

  Future<int> getPresentAttendanceCount() async {
    final count = countAll();
    final query = selectOnly(attendanceTable)
      ..where(attendanceTable.present.equals(true))
      ..addColumns([count]);
    return await query.map((row) => row.read(count)!).getSingle();
  }

  Future<int> getPendingSyncCount() async {
    final count = countAll();
    final query = selectOnly(syncQueueTable)
      ..where(syncQueueTable.status.equals('QUEUED') | syncQueueTable.status.equals('FAILED'))
      ..addColumns([count]);
    return await query.map((row) => row.read(count)!).getSingle();
  }

  // Safe Outbox Queue with UUIDs & Statuses
  Future<int> enqueueSyncItem(String actionType, String payloadJson) {
    const uuid = Uuid();
    return into(syncQueueTable).insert(
      SyncQueueTableCompanion.insert(
        queueUuid: uuid.v4(),
        actionType: actionType,
        payloadJson: payloadJson,
        createdAt: DateTime.now(),
        retryCount: const Value(0),
        status: const Value('QUEUED'),
      ),
    );
  }

  Future<List<SyncQueueTableData>> getPendingQueueItems({int limit = 100}) {
    return (select(syncQueueTable)
          ..where((t) => t.status.equals('QUEUED') | t.status.equals('FAILED'))
          ..orderBy([(t) => OrderingTerm(expression: t.id, mode: OrderingMode.asc)])
          ..limit(limit))
        .get();
  }

  Future<void> updateQueueStatus(int id, String status, {int? retryCount}) {
    return (update(syncQueueTable)..where((t) => t.id.equals(id))).write(
      SyncQueueTableCompanion(
        status: Value(status),
        retryCount: retryCount != null ? Value(retryCount) : const Value.absent(),
      ),
    );
  }

  Future<void> removeQueueItem(int id) {
    return (delete(syncQueueTable)..where((t) => t.id.equals(id))).go();
  }

  /// Atomically records attendance and inserts the sync queue outbox item in a single transaction.
  /// If either fails, both are rolled back.
  /// If attendance already exists (duplicate), returns null and does not enqueue duplicate sync item.
  Future<AttendanceTableData?> recordAttendanceWithOutboxAtomic({
    required AttendanceTableCompanion attendance,
    required String actionType,
    required String payloadJson,
    bool updateIfDuplicate = false,
  }) {
    return transaction(() async {
      final regId = attendance.registrationId.value;
      final evId = attendance.eventId.value;

      // Check duplicate within the same transaction to prevent race conditions
      final existing = await (select(attendanceTable)
            ..where((t) =>
                t.registrationId.upper().equals(regId.toUpperCase()) &
                t.eventId.upper().equals(evId.toUpperCase()))
            ..limit(1))
          .getSingleOrNull();

      if (existing != null && existing.present && !updateIfDuplicate) {
        return null; // Signals duplicate: preserve original record and original scan timestamp
      }

      await into(attendanceTable).insertOnConflictUpdate(attendance);

      const uuid = Uuid();
      await into(syncQueueTable).insert(
        SyncQueueTableCompanion.insert(
          queueUuid: uuid.v4(),
          actionType: actionType,
          payloadJson: payloadJson,
          createdAt: DateTime.now(),
          retryCount: const Value(0),
          status: const Value('QUEUED'),
        ),
      );

      return (select(attendanceTable)
            ..where((t) =>
                t.registrationId.upper().equals(regId.toUpperCase()) &
                t.eventId.upper().equals(evId.toUpperCase()))
            ..limit(1))
          .getSingle();
    });
  }

  // Diagnostics Logging Methods
  Future<int> insertDiagnosticLog({
    required String level,
    required String category,
    required String message,
    String? details,
  }) {
    return into(diagnosticsLogsTable).insert(
      DiagnosticsLogsTableCompanion.insert(
        timestamp: DateTime.now(),
        level: level,
        category: category,
        message: message,
        details: Value(details),
      ),
    );
  }

  Future<List<DiagnosticsLogsTableData>> getRecentLogs({int limit = 200}) {
    return (select(diagnosticsLogsTable)
          ..orderBy([(t) => OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)])
          ..limit(limit))
        .get();
  }

  Future<void> purgeLogsOlderThan(DateTime threshold) {
    return (delete(diagnosticsLogsTable)..where((t) => t.timestamp.isSmallerThanValue(threshold))).go();
  }

  // Scanner Performance Telemetry
  Future<int> recordScanMetric({
    required String registrationId,
    required int latencyMs,
    required String scanStatus,
  }) {
    return into(scannerMetricsTable).insert(
      ScannerMetricsTableCompanion.insert(
        timestamp: DateTime.now(),
        registrationId: registrationId,
        latencyMs: latencyMs,
        scanStatus: scanStatus,
      ),
    );
  }

  Future<Map<String, dynamic>> getScannerPerformanceStats() async {
    final metrics = await select(scannerMetricsTable).get();
    if (metrics.isEmpty) {
      return {
        'totalScans': 0,
        'avgLatencyMs': 0,
        'minLatencyMs': 0,
        'maxLatencyMs': 0,
        'successfulScans': 0,
        'duplicateScans': 0,
        'invalidScans': 0,
      };
    }

    int totalLat = 0;
    int minLat = metrics.first.latencyMs;
    int maxLat = metrics.first.latencyMs;
    int success = 0;
    int duplicate = 0;
    int invalid = 0;

    for (final m in metrics) {
      totalLat += m.latencyMs;
      if (m.latencyMs < minLat) minLat = m.latencyMs;
      if (m.latencyMs > maxLat) maxLat = m.latencyMs;

      if (m.scanStatus == 'SUCCESS') success++;
      if (m.scanStatus == 'DUPLICATE') duplicate++;
      if (m.scanStatus == 'INVALID') invalid++;
    }

    return {
      'totalScans': metrics.length,
      'avgLatencyMs': (totalLat / metrics.length).round(),
      'minLatencyMs': minLat,
      'maxLatencyMs': maxLat,
      'successfulScans': success,
      'duplicateScans': duplicate,
      'invalidScans': invalid,
    };
  }
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});
