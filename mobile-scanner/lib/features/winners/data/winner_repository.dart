import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/services/device_info_service.dart';

class WinnerRepository {
  final AppDatabase _db;
  final SecureStorageService _storage;
  final DeviceInfoService _deviceInfo;

  WinnerRepository({
    AppDatabase? db,
    SecureStorageService? storage,
    DeviceInfoService? deviceInfo,
  })  : _db = db ?? AppDatabase(),
        _storage = storage ?? SecureStorageService(),
        _deviceInfo = deviceInfo ?? DeviceInfoService();

  Future<String> getAssignedEventId() async {
    return await _storage.getAssignedEventId() ?? '';
  }

  Future<void> assignWinner({
    required int position,
    required String registrationId,
    String? teamId,
    String? remarks,
    String? customEventId,
  }) async {
    final eventId = customEventId ?? await _storage.getAssignedEventId() ?? '';
    final volunteerId = await _storage.getVolunteerId() ?? 'volunteer';
    final telemetry = await _deviceInfo.getDeviceTelemetry();
    final now = DateTime.now();
    const uuidGen = Uuid();
    final queueUuid = uuidGen.v4();

    // 1. Commit locally in Drift SQLite
    await _db.into(_db.winnersTable).insertOnConflictUpdate(
          WinnersTableCompanion.insert(
            eventId: eventId,
            position: position,
            registrationId: registrationId,
            teamId: Value(teamId),
            declaredBy: volunteerId,
            declaredAt: now,
            syncStatus: const Value('PENDING_SYNC'),
            remarks: Value(remarks),
          ),
        );

    // 2. Enqueue in Safe Outbox Queue
    final payload = {
      'queueUuid': queueUuid,
      'eventId': eventId,
      'position': position,
      'registrationId': registrationId,
      'teamId': teamId,
      'declaredBy': volunteerId,
      'deviceId': telemetry.deviceId,
      'declaredAt': now.toIso8601String(),
      'remarks': remarks,
    };
    await _db.enqueueSyncItem('WINNER', jsonEncode(payload));
  }

  Future<void> removeWinner({
    required String eventId,
    required int position,
    required String registrationId,
  }) async {
    // 1. Delete from local SQLite winners table
    await (_db.delete(_db.winnersTable)
          ..where((w) =>
              w.eventId.equals(eventId) &
              w.position.equals(position) &
              w.registrationId.equals(registrationId)))
        .go();

    // 2. Also remove from local sync outbox queue so old data is NOT pushed to server!
    final pendingItems = await (_db.select(_db.syncQueueTable)
          ..where((t) => t.actionType.equals('WINNER')))
        .get();

    for (final item in pendingItems) {
      try {
        final payload = jsonDecode(item.payloadJson);
        if (payload['eventId'] == eventId &&
            payload['position'] == position &&
            payload['registrationId'] == registrationId) {
          await _db.removeQueueItem(item.id);
        }
      } catch (_) {}
    }
  }

  Future<void> clearPositionWinners({
    required String eventId,
    required int position,
  }) async {
    // 1. Delete from local SQLite winners table
    await (_db.delete(_db.winnersTable)
          ..where((w) => w.eventId.equals(eventId) & w.position.equals(position)))
        .go();

    // 2. Remove all pending sync outbox items for this event and position
    final pendingItems = await (_db.select(_db.syncQueueTable)
          ..where((t) => t.actionType.equals('WINNER')))
        .get();

    for (final item in pendingItems) {
      try {
        final payload = jsonDecode(item.payloadJson);
        if (payload['eventId'] == eventId && payload['position'] == position) {
          await _db.removeQueueItem(item.id);
        }
      } catch (_) {}
    }
  }

  Future<List<WinnersTableData>> getExistingWinners(String eventId) {
    return (_db.select(_db.winnersTable)
          ..where((w) => w.eventId.equals(eventId))
          ..orderBy([(w) => OrderingTerm(expression: w.position, mode: OrderingMode.asc)]))
        .get();
  }

  Future<List<WinnersTableData>> getLocalWinners({String? eventId}) async {
    final targetEventId = eventId ?? await _storage.getAssignedEventId();
    if (targetEventId != null && targetEventId.isNotEmpty && targetEventId != 'ALL_EVENTS') {
      return (_db.select(_db.winnersTable)
            ..where((w) => w.eventId.equals(targetEventId))
            ..orderBy([(w) => OrderingTerm(expression: w.position, mode: OrderingMode.asc)]))
          .get();
    }
    return (_db.select(_db.winnersTable)
          ..orderBy([(w) => OrderingTerm(expression: w.position, mode: OrderingMode.asc)]))
        .get();
  }
}
