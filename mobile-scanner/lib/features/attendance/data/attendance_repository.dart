import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/services/device_info_service.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/services/local_scan_audit_service.dart';
import '../../../../core/services/food_mesh_sync_service.dart';
import '../../../../core/utils/qr_decoder.dart';

enum AttendanceScanStatus {
  marked,
  alreadyPresent,
  invalidQr,
  readyToConfirm,
}

class AttendanceScanResult {
  final AttendanceScanStatus status;
  final String registrationId;
  final String? participantName;
  final String? college;
  final String? course;
  final String? semester;
  final String? phone;
  final String? eventId;
  final DateTime? firstScannedTime;
  final String? scannedBy;
  final String message;
  final int latencyMs;

  AttendanceScanResult({
    required this.status,
    required this.registrationId,
    this.participantName,
    this.college,
    this.course,
    this.semester,
    this.phone,
    this.eventId,
    this.firstScannedTime,
    this.scannedBy,
    required this.message,
    this.latencyMs = 0,
  });
}

class AttendanceRepository {
  final AppDatabase _db;
  final SecureStorageService _storage;
  final DeviceInfoService _deviceInfo;
  final LocalScanAuditService _auditService;

  AttendanceRepository({
    AppDatabase? db,
    SecureStorageService? storage,
    DeviceInfoService? deviceInfo,
    LocalScanAuditService? auditService,
  })  : _db = db ?? AppDatabase(),
        _storage = storage ?? SecureStorageService(),
        _deviceInfo = deviceInfo ?? DeviceInfoService(),
        _auditService = auditService ?? LocalScanAuditService();

  Future<AttendanceScanResult> processQrScan(String rawQr) async {
    final stopwatch = Stopwatch()..start();

    // 1. Check if session is locked (read-only)
    final hasSession = await _storage.hasValidSession();
    if (!hasSession) {
      stopwatch.stop();
      return AttendanceScanResult(
        status: AttendanceScanStatus.invalidQr,
        registrationId: '',
        message: 'Scanner Locked: Read-Only Session',
        latencyMs: stopwatch.elapsedMilliseconds,
      );
    }

    // 2. Validate QR signature and Decrypt
    final decoded = QrDecoder.parseRawQr(rawQr);
    if (!decoded.isValid) {
      stopwatch.stop();
      final lat = stopwatch.elapsedMilliseconds;
      await _db.recordScanMetric(registrationId: '', latencyMs: lat, scanStatus: 'INVALID');
      return AttendanceScanResult(
        status: AttendanceScanStatus.invalidQr,
        registrationId: '',
        message: 'Invalid QR signature or decryption failed',
        latencyMs: lat,
      );
    }

    final cleanId = decoded.registrationId;
    final eventId = await _storage.getAssignedEventId() ?? '';
    final volunteerId = await _storage.getVolunteerId() ?? 'volunteer';
    final telemetry = await _deviceInfo.getDeviceTelemetry();
    final isEntryGate = eventId.toUpperCase() == 'CAMPUS_ENTRY' || eventId.toUpperCase().contains('ENTRY');
    final isFoodEvent = eventId.toUpperCase().contains('FOOD') ||
        eventId.toUpperCase().contains('COUPON') ||
        eventId.toUpperCase().contains('MEAL');

    // 3. Verify participant belongs to the assigned event (local scoped database check)
    var participant = await (_db.select(_db.participantsTable)
          ..where((t) => t.registrationId.upper().equals(cleanId.toUpperCase()))
          ..limit(1))
        .getSingleOrNull();

    if (participant == null) {
      if (isEntryGate || isFoodEvent) {
        // Universal access for campus entry gates and food counters:
        // Any participant with a valid decrypted QR is eligible for food and campus entry!
        await _db.into(_db.participantsTable).insertOnConflictUpdate(
              ParticipantsTableCompanion.insert(
                registrationId: cleanId.toUpperCase().trim(),
                name: decoded.name != null && decoded.name!.isNotEmpty
                    ? decoded.name!
                    : 'Decrypted Participant ($cleanId)',
                college: isFoodEvent ? 'Food Coupon Participant' : 'Entry Gate Decrypted',
                isVerified: const Value(true),
              ),
            );
        participant = await (_db.select(_db.participantsTable)
              ..where((t) => t.registrationId.upper().equals(cleanId.toUpperCase()))
              ..limit(1))
            .getSingleOrNull();
      } else {
        stopwatch.stop();
        final lat = stopwatch.elapsedMilliseconds;
        await _db.recordScanMetric(registrationId: cleanId, latencyMs: lat, scanStatus: 'INVALID');
        await _auditService.recordScan(
          registrationId: cleanId,
          name: 'Unknown',
          college: 'Unknown',
          eventId: eventId,
          scannedBy: volunteerId,
          deviceId: telemetry.deviceId,
          scanMode: 'ONLINE',
          status: 'INVALID',
          message: 'Participant not registered for event',
        );
        return AttendanceScanResult(
          status: AttendanceScanStatus.invalidQr,
          registrationId: cleanId,
          message: 'Invalid QR: Participant not registered for this event',
          latencyMs: lat,
        );
      }
    }

    final activeParticipant = participant!;

    // 4. Verify existing local attendance record for THIS event (prevent duplicate)
    final existingAttendance = await _db.findAttendanceByRegIdAndEventId(cleanId, eventId);
    if (existingAttendance != null && existingAttendance.present) {
      stopwatch.stop();
      final lat = stopwatch.elapsedMilliseconds;
      await _db.recordScanMetric(registrationId: cleanId, latencyMs: lat, scanStatus: 'DUPLICATE');

      await _auditService.recordScan(
        registrationId: cleanId,
        name: activeParticipant.name,
        college: activeParticipant.college,
        eventId: eventId,
        scannedBy: volunteerId,
        deviceId: telemetry.deviceId,
        scanMode: 'ONLINE',
        status: 'DUPLICATE',
        message: 'Already Scanned at ${existingAttendance.scanTime}',
      );

      return AttendanceScanResult(
        status: AttendanceScanStatus.alreadyPresent,
        registrationId: cleanId,
        participantName: activeParticipant.name,
        college: activeParticipant.college,
        course: activeParticipant.course,
        semester: activeParticipant.semester,
        phone: activeParticipant.phone,
        eventId: eventId,
        firstScannedTime: existingAttendance.scanTime,
        scannedBy: existingAttendance.scannedBy,
        message: isEntryGate
            ? 'Already Checked In'
            : isFoodEvent
                ? 'Food Coupon Already Redeemed'
                : 'Already Scanned',
        latencyMs: lat,
      );
    }

    // 5. If not already marked, return readyToConfirm for volunteer visual ID verification
    stopwatch.stop();
    return AttendanceScanResult(
      status: AttendanceScanStatus.readyToConfirm,
      registrationId: cleanId,
      participantName: activeParticipant.name,
      college: activeParticipant.college,
      course: activeParticipant.course,
      semester: activeParticipant.semester,
      phone: activeParticipant.phone,
      eventId: eventId,
      scannedBy: volunteerId,
      message: 'Participant Verified. Awaiting Volunteer Confirmation.',
      latencyMs: stopwatch.elapsedMilliseconds,
    );
  }

  /// Explicitly confirms and commits attendance to SQLite & Outbox
  Future<AttendanceScanResult> confirmAttendance(String registrationId) async {
    final stopwatch = Stopwatch()..start();
    final cleanId = registrationId.trim().toUpperCase();
    final eventId = await _storage.getAssignedEventId() ?? '';
    final volunteerId = await _storage.getVolunteerId() ?? 'volunteer';
    final telemetry = await _deviceInfo.getDeviceTelemetry();
    final isEntryGate = eventId.toUpperCase() == 'CAMPUS_ENTRY' || eventId.toUpperCase().contains('ENTRY');
    final isFoodEvent = eventId.toUpperCase().contains('FOOD') ||
        eventId.toUpperCase().contains('COUPON') ||
        eventId.toUpperCase().contains('MEAL');

    final participant = await (_db.select(_db.participantsTable)
          ..where((t) => t.registrationId.upper().equals(cleanId))
          ..limit(1))
        .getSingleOrNull();

    final activeParticipant = participant;
    final teamId = activeParticipant?.teamId;

    // Check duplicate once more
    final existingAttendance = await _db.findAttendanceByRegIdAndEventId(cleanId, eventId);
    if (existingAttendance != null && existingAttendance.present) {
      stopwatch.stop();
      return AttendanceScanResult(
        status: AttendanceScanStatus.alreadyPresent,
        registrationId: cleanId,
        participantName: activeParticipant?.name,
        college: activeParticipant?.college,
        course: activeParticipant?.course,
        semester: activeParticipant?.semester,
        phone: activeParticipant?.phone,
        eventId: eventId,
        firstScannedTime: existingAttendance.scanTime,
        scannedBy: existingAttendance.scannedBy,
        message: isEntryGate
            ? 'Already Checked In'
            : isFoodEvent
                ? 'Food Coupon Already Redeemed'
                : 'Already Scanned',
        latencyMs: stopwatch.elapsedMilliseconds,
      );
    }

    // Mark Present locally in SQLite with unique UUID atomically with outbox queue
    const uuidGen = Uuid();
    final syncUuid = uuidGen.v4();
    final scanTime = DateTime.now();

    final payload = {
      'registrationId': cleanId,
      'teamId': teamId,
      'deviceId': telemetry.deviceId,
      'scanMode': 'ONLINE',
      'scanTime': scanTime.toIso8601String(),
      'deviceTimestamp': scanTime.toIso8601String(),
      'offlineSyncId': syncUuid,
    };

    final record = await _db.recordAttendanceWithOutboxAtomic(
      attendance: AttendanceTableCompanion.insert(
        id: syncUuid,
        eventId: eventId,
        registrationId: cleanId,
        teamId: Value(teamId),
        scannedBy: volunteerId,
        deviceId: Value(telemetry.deviceId),
        scanMode: const Value('ONLINE'),
        scanTime: scanTime,
        syncStatus: const Value('PENDING_SYNC'),
        present: const Value(true),
      ),
      actionType: 'ATTENDANCE',
      payloadJson: jsonEncode(payload),
    );

    if (record == null) {
      final existing = await _db.findAttendanceByRegIdAndEventId(cleanId, eventId);
      stopwatch.stop();
      return AttendanceScanResult(
        status: AttendanceScanStatus.alreadyPresent,
        registrationId: cleanId,
        participantName: activeParticipant?.name,
        college: activeParticipant?.college,
        course: activeParticipant?.course,
        semester: activeParticipant?.semester,
        phone: activeParticipant?.phone,
        eventId: eventId,
        firstScannedTime: existing?.scanTime ?? scanTime,
        scannedBy: existing?.scannedBy ?? volunteerId,
        message: isEntryGate ? 'Already Checked In' : 'Already Scanned',
        latencyMs: stopwatch.elapsedMilliseconds,
      );
    }

    try {
      await _auditService.recordScan(
        registrationId: cleanId,
        name: activeParticipant?.name ?? 'Participant',
        college: activeParticipant?.college ?? 'College',
        eventId: eventId,
        scannedBy: volunteerId,
        deviceId: telemetry.deviceId,
        scanMode: 'ONLINE',
        status: 'SUCCESS',
        message: 'Approved by Volunteer',
      );
    } catch (_) {}

    if (isFoodEvent) {
      unawaited(FoodMeshSyncService().broadcastFoodClaim(
        registrationId: cleanId,
        eventId: eventId,
        counterName: volunteerId,
      ));
    }

    await HapticService.lightPulse();
    stopwatch.stop();
    final lat = stopwatch.elapsedMilliseconds;
    await _db.recordScanMetric(registrationId: cleanId, latencyMs: lat, scanStatus: 'SUCCESS');

    return AttendanceScanResult(
      status: AttendanceScanStatus.marked,
      registrationId: cleanId,
      participantName: activeParticipant?.name,
      college: activeParticipant?.college,
      course: activeParticipant?.course,
      semester: activeParticipant?.semester,
      phone: activeParticipant?.phone,
      eventId: eventId,
      firstScannedTime: scanTime,
      scannedBy: volunteerId,
      message: isEntryGate ? 'Entry Approved' : 'Attendance Scanned Successfully',
      latencyMs: lat,
    );
  }

  /// Direct manual check-in for students without smartphones
  Future<AttendanceScanResult> markManualAttendance(String registrationId) async {
    final stopwatch = Stopwatch()..start();
    final cleanId = registrationId.trim().toUpperCase();
    final eventId = await _storage.getAssignedEventId() ?? '';
    final volunteerId = await _storage.getVolunteerId() ?? 'volunteer';
    final telemetry = await _deviceInfo.getDeviceTelemetry();
    final isEntryGate = eventId.toUpperCase() == 'CAMPUS_ENTRY' || eventId.toUpperCase().contains('ENTRY');

    final isFoodEvent = eventId.toUpperCase().contains('FOOD') ||
        eventId.toUpperCase().contains('COUPON') ||
        eventId.toUpperCase().contains('MEAL');

    var participant = await (_db.select(_db.participantsTable)
          ..where((t) => t.registrationId.upper().equals(cleanId))
          ..limit(1))
        .getSingleOrNull();

    if (participant == null) {
      if (isEntryGate || isFoodEvent) {
        // Universal access for campus entry and food counters even on manual search
        await _db.into(_db.participantsTable).insertOnConflictUpdate(
              ParticipantsTableCompanion.insert(
                registrationId: cleanId,
                name: 'Manual Participant ($cleanId)',
                college: isFoodEvent ? 'Food Coupon Participant' : 'Entry Gate Participant',
                isVerified: const Value(true),
              ),
            );
        participant = await (_db.select(_db.participantsTable)
              ..where((t) => t.registrationId.upper().equals(cleanId))
              ..limit(1))
            .getSingleOrNull();
      } else {
        stopwatch.stop();
        return AttendanceScanResult(
          status: AttendanceScanStatus.invalidQr,
          registrationId: cleanId,
          message: 'Participant record not found',
          latencyMs: stopwatch.elapsedMilliseconds,
        );
      }
    }

    final activeParticipant = participant!;

    // Check duplicate
    final existingAttendance = await _db.findAttendanceByRegIdAndEventId(cleanId, eventId);
    if (existingAttendance != null && existingAttendance.present) {
      stopwatch.stop();
      return AttendanceScanResult(
        status: AttendanceScanStatus.alreadyPresent,
        registrationId: cleanId,
        participantName: activeParticipant.name,
        college: activeParticipant.college,
        course: activeParticipant.course,
        semester: activeParticipant.semester,
        phone: activeParticipant.phone,
        eventId: eventId,
        firstScannedTime: existingAttendance.scanTime,
        scannedBy: existingAttendance.scannedBy,
        message: isEntryGate
            ? 'Already Checked In'
            : isFoodEvent
                ? 'Food Coupon Already Redeemed'
                : 'Already Marked Present',
        latencyMs: stopwatch.elapsedMilliseconds,
      );
    }

    const uuidGen = Uuid();
    final syncUuid = uuidGen.v4();
    final scanTime = DateTime.now();

    final payload = {
      'registrationId': cleanId,
      'teamId': activeParticipant.teamId,
      'deviceId': telemetry.deviceId,
      'scanMode': 'MANUAL',
      'scanTime': scanTime.toIso8601String(),
      'deviceTimestamp': scanTime.toIso8601String(),
      'offlineSyncId': syncUuid,
    };

    final record = await _db.recordAttendanceWithOutboxAtomic(
      attendance: AttendanceTableCompanion.insert(
        id: syncUuid,
        eventId: eventId,
        registrationId: cleanId,
        teamId: Value(activeParticipant.teamId),
        scannedBy: volunteerId,
        deviceId: Value(telemetry.deviceId),
        scanMode: const Value('MANUAL'),
        scanTime: scanTime,
        syncStatus: const Value('PENDING_SYNC'),
        present: const Value(true),
      ),
      actionType: 'ATTENDANCE',
      payloadJson: jsonEncode(payload),
    );

    if (record == null) {
      final existing = await _db.findAttendanceByRegIdAndEventId(cleanId, eventId);
      stopwatch.stop();
      return AttendanceScanResult(
        status: AttendanceScanStatus.alreadyPresent,
        registrationId: cleanId,
        participantName: activeParticipant.name,
        college: activeParticipant.college,
        course: activeParticipant.course,
        semester: activeParticipant.semester,
        phone: activeParticipant.phone,
        eventId: eventId,
        firstScannedTime: existing?.scanTime ?? scanTime,
        scannedBy: existing?.scannedBy ?? volunteerId,
        message: isEntryGate ? 'Already Checked In' : 'Already Marked Present',
        latencyMs: stopwatch.elapsedMilliseconds,
      );
    }

    try {
      await _auditService.recordScan(
        registrationId: cleanId,
        name: activeParticipant.name,
        college: activeParticipant.college,
        eventId: eventId,
        scannedBy: volunteerId,
        deviceId: telemetry.deviceId,
        scanMode: 'MANUAL',
        status: 'SUCCESS',
        message: 'Manual Check-in',
      );
    } catch (_) {}

    // Broadcast across local hotspot mesh if Food or Coupon pass
    if (eventId.toUpperCase().contains('FOOD') || eventId.toUpperCase().contains('COUPON') || eventId.toUpperCase().contains('MEAL')) {
      unawaited(FoodMeshSyncService().broadcastFoodClaim(
        registrationId: cleanId,
        eventId: eventId,
        counterName: volunteerId,
      ));
    }

    await HapticService.lightPulse();
    stopwatch.stop();

    return AttendanceScanResult(
      status: AttendanceScanStatus.marked,
      registrationId: cleanId,
      participantName: activeParticipant.name,
      college: activeParticipant.college,
      course: activeParticipant.course,
      semester: activeParticipant.semester,
      phone: activeParticipant.phone,
      eventId: eventId,
      firstScannedTime: scanTime,
      scannedBy: volunteerId,
      message: isEntryGate ? 'Manual Entry Approved' : 'Marked Present Successfully',
      latencyMs: stopwatch.elapsedMilliseconds,
    );
  }
}
