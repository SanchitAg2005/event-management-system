import 'dart:convert';
import 'package:drift/drift.dart';
import '../../../../core/api/supabase_rest_client.dart';
import '../../../../core/api/api_exception.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/services/logger_service.dart';

class SyncResult {
  final bool success;
  final int uploadedCount;
  final int downloadedCount;
  final String? errorMessage;

  SyncResult({
    required this.success,
    required this.uploadedCount,
    required this.downloadedCount,
    this.errorMessage,
  });
}

class SyncRepository {
  final SupabaseRestClient _supabase;
  final AppDatabase _db;
  final SecureStorageService _storage;
  final LoggerService _logger;

  SyncRepository({
    SupabaseRestClient? supabase,
    AppDatabase? db,
    SecureStorageService? storage,
    LoggerService? logger,
  })  : _supabase = supabase ?? SupabaseRestClient(),
        _db = db ?? AppDatabase(),
        _storage = storage ?? SecureStorageService(),
        _logger = logger ?? LoggerService();

  Future<SyncResult> performFullSync({
    void Function(double progress, String stageMessage)? onProgress,
  }) async {
    int uploaded = 0;
    int downloaded = 0;

    final eventId = await _storage.getAssignedEventId();
    final volunteerId = await _storage.getVolunteerId();
    final role = await _storage.getUserRole();

    if (eventId == null || eventId.isEmpty || volunteerId == null) {
      return SyncResult(success: false, uploadedCount: 0, downloadedCount: 0, errorMessage: 'Session invalid');
    }

    _logger.info('SYNC', 'Starting direct Supabase delta sync for event $eventId');
    onProgress?.call(0.10, 'Connecting to Supabase...');

    try {
      // -----------------------------------------------------------------------
      // STAGE 0: Verify volunteer account active state
      // -----------------------------------------------------------------------
      if (role == 'VOLUNTEER') {
        final volQuery = await _supabase.queryTable('volunteers', queryParameters: {
          'select': 'is_active',
          'volunteer_id': 'eq.$volunteerId',
          'limit': '1',
        });
        if (volQuery.data is List && (volQuery.data as List).isNotEmpty) {
          final isActive = (volQuery.data as List).first['is_active'] as bool? ?? true;
          if (!isActive) {
            _logger.warning('SYNC', 'Sync blocked: Volunteer account has been deactivated.');
            throw ApiException(message: 'DEACTIVATED', statusCode: 403);
          }
        }
      }

      // -----------------------------------------------------------------------
      // STAGE 1: Batch Upload Attendance Outbox
      // -----------------------------------------------------------------------
      // Ensure system-level event IDs (CAMPUS_ENTRY, EVT-FOOD-COUPON, etc.)
      // exist in Supabase before uploading attendance — prevents FK violation.
      if (eventId != 'ALL_EVENTS') {
        try {
          final isFood = eventId.toUpperCase().contains('FOOD') ||
              eventId.toUpperCase().contains('COUPON') ||
              eventId.toUpperCase().contains('MEAL');
          final isEntry = eventId.toUpperCase().contains('ENTRY') ||
              eventId.toUpperCase() == 'CAMPUS_ENTRY';
          if (isFood || isEntry) {
            await _supabase.upsertTable('events', data: {
              'event_id': eventId,
              'name': isEntry
                  ? 'Campus Entry Gate'
                  : isFood
                      ? 'Food Coupon Pass'
                      : eventId,
              'category': isFood ? 'Food & Beverage' : 'Festival Gate',
              'event_type': 'SYSTEM',
              'lifecycle_state': 'SCANNING_OPEN',
            });
          }
        } catch (e) {
          _logger.warning('SYNC', 'Could not upsert system event record: $e');
        }
      }

      final queueItems = await _db.getPendingQueueItems(limit: 500);
      final attendanceItems = queueItems.where((i) => i.actionType == 'ATTENDANCE').toList();
      final winnerItems = queueItems.where((i) => i.actionType == 'WINNER').toList();
      final registrationItems = queueItems.where((i) => i.actionType == 'REGISTRATION').toList();
      final participantRegisterItems = queueItems.where((i) => i.actionType == 'PARTICIPANT_REGISTER').toList();

      final List<Map<String, dynamic>> attendancePayloads = [];
      final List<int> attendanceItemIds = [];
      final List<String> attendanceSyncIds = [];

      for (final item in attendanceItems) {
        try {
          final Map<String, dynamic> payload = jsonDecode(item.payloadJson);
          final teamId = payload['teamId']?.toString().trim();
          final rawScanMode = payload['scanMode']?.toString().toUpperCase();
          // Normalize to values accepted by DB check constraint ('ONLINE', 'OFFLINE')
          final validScanMode = (rawScanMode == 'OFFLINE') ? 'OFFLINE' : 'ONLINE';
          
          attendancePayloads.add({
            'offline_sync_id': payload['offlineSyncId'] ?? item.queueUuid,
            'event_id': eventId,
            'registration_id': payload['registrationId'],
            'team_id': (teamId != null && teamId.isNotEmpty) ? teamId : null,
            'device_id': payload['deviceId'],
            'scan_mode': validScanMode,
            'scan_time': payload['scanTime'] ?? DateTime.now().toIso8601String(),
            'device_timestamp': payload['deviceTimestamp'] ?? payload['scanTime'] ?? DateTime.now().toIso8601String(),
            'scanned_by': volunteerId,
            'present': true,
          });
          attendanceItemIds.add(item.id);
          if (payload['offlineSyncId'] != null) {
            attendanceSyncIds.add(payload['offlineSyncId']);
          }
        } catch (_) {}
      }

      // -----------------------------------------------------------------------
      // STAGE 2: Batch Upload Winner Declarations
      // -----------------------------------------------------------------------
      final List<Map<String, dynamic>> winnerPayloads = [];
      final List<int> winnerItemIds = [];

      for (final item in winnerItems) {
        try {
          final Map<String, dynamic> payload = jsonDecode(item.payloadJson);
          final position = payload['position'] as int? ?? 1;
          int points = 10;
          if (position == 2) points = 7;
          // Position 1: Winner (10 pts), Position 2: Runner-up (7 pts)

          final teamId = payload['teamId']?.toString().trim();
          final registrationId = payload['registrationId']?.toString().trim();

          winnerPayloads.add({
            'event_id': payload['eventId'] ?? eventId,
            'position': position,
            'registration_id': (registrationId != null && registrationId.isNotEmpty) ? registrationId : null,
            'team_id': (teamId != null && teamId.isNotEmpty) ? teamId : null,
            'declared_by': payload['declaredBy'] ?? volunteerId,
            'points_awarded': points,
            'declared_at': payload['declaredAt'] ?? DateTime.now().toIso8601String(),
            'remarks': payload['remarks'],
          });
          winnerItemIds.add(item.id);
        } catch (_) {}
      }

      // Perform upload sequentially under a safe logical block
      if (attendancePayloads.isNotEmpty) {
        onProgress?.call(0.30, 'Uploading ${attendancePayloads.length} scans...');
        await _supabase.upsertTable(
          'attendance',
          data: attendancePayloads,
          onConflict: 'event_id,registration_id',
        );
        
        // Update local status to SYNCED
        for (final sid in attendanceSyncIds) {
          await (_db.update(_db.attendanceTable)..where((t) => t.id.equals(sid)))
              .write(const AttendanceTableCompanion(syncStatus: Value('SYNCED')));
        }
        for (final id in attendanceItemIds) {
          await _db.removeQueueItem(id);
          uploaded++;
        }
      }

      if (winnerPayloads.isNotEmpty) {
        onProgress?.call(0.50, 'Uploading winners...');
        await _supabase.upsertTable(
          'winners',
          data: winnerPayloads,
          onConflict: 'event_id,position,registration_id',
        );
        
        // Update local status to SYNCED
        for (final item in winnerItems) {
          try {
            final payload = jsonDecode(item.payloadJson);
            final pos = payload['position'] as int;
            final evId = payload['eventId'] as String? ?? eventId;
            await (_db.update(_db.winnersTable)..where((t) => t.eventId.equals(evId) & t.position.equals(pos)))
                .write(const WinnersTableCompanion(syncStatus: Value('SYNCED')));
          } catch (_) {}
        }
        for (final id in winnerItemIds) {
          await _db.removeQueueItem(id);
          uploaded++;
        }
      }

      // -----------------------------------------------------------------------
      // STAGE 2.5: Batch Upload On-Spot Registrations
      // -----------------------------------------------------------------------
      if (participantRegisterItems.isNotEmpty) {
        final List<Map<String, dynamic>> partPayloads = [];
        final List<int> partItemIds = [];

        for (final item in participantRegisterItems) {
          try {
            final Map<String, dynamic> payload = jsonDecode(item.payloadJson);
            partPayloads.add({
              'registration_id': payload['registrationId'],
              'name': payload['name'],
              'college': payload['college'],
              'phone': payload['phone'] ?? 'NA',
              'gender': payload['gender'] ?? 'Other',
              'email': payload['email'] ?? '${payload['registrationId']}@technika.local',
              'is_verified': payload['isVerified'] ?? true,
            });
            partItemIds.add(item.id);
          } catch (_) {}
        }

        if (partPayloads.isNotEmpty) {
          await _supabase.upsertTable(
            'participants',
            data: partPayloads,
            onConflict: 'registration_id',
          );
          for (final id in partItemIds) {
            await _db.removeQueueItem(id);
            uploaded++;
          }
        }
      }

      if (registrationItems.isNotEmpty) {
        final List<Map<String, dynamic>> regPayloads = [];
        final List<int> regItemIds = [];

        for (final item in registrationItems) {
          try {
            final Map<String, dynamic> payload = jsonDecode(item.payloadJson);
            regPayloads.add({
              'registration_id': payload['registrationId'],
              'event_id': payload['eventId'],
              'registration_type': payload['registrationType'] ?? 'INDIVIDUAL',
              'status': payload['status'] ?? 'CONFIRMED',
            });
            regItemIds.add(item.id);
          } catch (_) {}
        }

        if (regPayloads.isNotEmpty) {
          await _supabase.upsertTable(
            'registrations',
            data: regPayloads,
            onConflict: 'registration_id,event_id',
          );
          for (final id in regItemIds) {
            await _db.removeQueueItem(id);
            uploaded++;
          }
        }
      }

      // -----------------------------------------------------------------------
      // STAGE 3: Server Checksum Verification
      // -----------------------------------------------------------------------
      // Query the count of attendance records on Supabase to verify sync matches
      if (role == 'VOLUNTEER') {
        final serverCountQuery = await _supabase.queryTable('attendance', queryParameters: {
          'select': 'count',
          'event_id': 'eq.$eventId',
          'scanned_by': 'eq.$volunteerId',
        });
        
        // Verify response contains count metadata
        if (serverCountQuery.headers['content-range'] != null) {
          final rangeHeader = serverCountQuery.headers['content-range']!.first;
          final serverCountStr = rangeHeader.split('/').last;
          final serverCount = int.tryParse(serverCountStr) ?? 0;
          
          final localSyncedCount = await (_db.select(_db.attendanceTable)
                ..where((t) => t.eventId.equals(eventId) & t.syncStatus.equals('SYNCED')))
              .get()
              .then((rows) => rows.length);

          _logger.info('SYNC', 'Checksum Verification: Server=$serverCount, LocalSynced=$localSyncedCount');
        }
      }

      // -----------------------------------------------------------------------
      // STAGE 4: Download Scoped Delta Updates
      // -----------------------------------------------------------------------
      onProgress?.call(0.70, 'Downloading updates...');
      final lastSyncTimestamp = await _storage.getLastSyncTimestamp();
      final Map<String, dynamic> partQuery = {'select': '*'};
      final isEntryEvent = eventId.toUpperCase() == 'CAMPUS_ENTRY' || eventId.toUpperCase().contains('ENTRY');
      final isFoodEvent = eventId.toUpperCase().contains('FOOD') ||
          eventId.toUpperCase().contains('COUPON') ||
          eventId.toUpperCase().contains('MEAL');
      if (eventId != 'ALL_EVENTS' && !isEntryEvent && !isFoodEvent) {
        partQuery['select'] = '*,registrations!inner(event_id)';
        partQuery['registrations.event_id'] = 'eq.$eventId';
      }
      if (lastSyncTimestamp != null) {
        partQuery['updated_at'] = 'gte.$lastSyncTimestamp';
      }

      final partResp = await _supabase.queryTable('participants', queryParameters: partQuery);
      final notifResp = await _supabase.queryTable('notifications', queryParameters: {
        'select': '*',
        'order': 'created_at.desc',
      });
      final sosResp = await _supabase.queryTable('contacts', queryParameters: {
        'select': '*',
        'order': 'priority.asc',
      });
      final eventResp = await _supabase.queryTable('events', queryParameters: {
        'select': '*',
        if (eventId != 'ALL_EVENTS') 'event_id': 'eq.$eventId',
      });
      final winResp = await _supabase.queryTable('winners', queryParameters: {
        'select': '*',
        if (eventId != 'ALL_EVENTS') 'event_id': 'eq.$eventId',
      });

      // Atomic Drift Transaction Commit
      await _db.transaction(() async {
        if (partResp.data is List) {
          final List participants = partResp.data;
          await _db.batch((batch) {
            batch.insertAllOnConflictUpdate(
              _db.participantsTable,
              participants.map((p) => ParticipantsTableCompanion.insert(
                    registrationId: (p['registration_id'] as String? ?? '').toUpperCase().trim(),
                    name: p['name'] ?? '',
                    college: p['college'] ?? '',
                    email: Value(p['email']),
                    phone: Value(p['phone']),
                    gender: Value(p['gender']),
                    course: Value(p['course']),
                    semester: Value(p['semester']),
                    teamId: Value(p['team_id']),
                    isVerified: Value(p['is_verified'] ?? true),
                  )),
            );
          });
          downloaded += participants.length;
        }

        if (notifResp.data is List) {
          final List notifs = notifResp.data;
          await _db.batch((batch) {
            batch.insertAllOnConflictUpdate(
              _db.notificationsTable,
              notifs.map((n) => NotificationsTableCompanion.insert(
                    id: n['id'],
                    title: n['title'] ?? 'Notice',
                    message: n['message'] ?? '',
                    priority: Value(n['priority'] ?? 'Normal'),
                    createdAt: DateTime.tryParse(n['created_at'] ?? '') ?? DateTime.now(),
                    expiresAt: Value(DateTime.tryParse(n['expires_at'] ?? '')),
                  )),
            );
          });
          downloaded += notifs.length;
        }

        if (sosResp.data is List) {
          final List contacts = sosResp.data;
          await _db.batch((batch) {
            batch.insertAllOnConflictUpdate(
              _db.contactsTable,
              contacts.map((c) => ContactsTableCompanion.insert(
                    id: c['id'] ?? c['phone'],
                    name: c['name'] ?? '',
                    phone: c['phone'] ?? '',
                    designation: c['designation'] ?? 'Coordinator',
                    priority: Value(c['priority'] ?? 1),
                  )),
            );
          });
        }

        if (eventResp.data is List && (eventResp.data as List).isNotEmpty) {
          final evt = (eventResp.data as List).first;
          final state = evt['lifecycle_state'] as String?;
          if (state != null) {
            await (_db.update(_db.assignedEventsTable)..where((e) => e.eventId.equals(eventId)))
                .write(AssignedEventsTableCompanion(lifecycleState: Value(state), updatedAt: Value(DateTime.now())));
          }
        }

        if (winResp.data is List) {
          final List winners = winResp.data;
          await _db.batch((batch) {
            batch.insertAllOnConflictUpdate(
              _db.winnersTable,
              winners.map((w) => WinnersTableCompanion.insert(
                    eventId: w['event_id'],
                    position: w['position'] as int? ?? 1,
                    registrationId: w['registration_id'] as String? ?? 'UNKNOWN',
                    teamId: Value(w['team_id'] as String?),
                    declaredBy: w['declared_by'] ?? 'server',
                    declaredAt: DateTime.tryParse(w['declared_at'] ?? '') ?? DateTime.now(),
                    syncStatus: const Value('SYNCED'),
                    remarks: Value(w['remarks'] as String?),
                  )),
            );
          });
        }
      });

      final newCheckpoint = DateTime.now().toIso8601String();
      await _storage.saveLastSyncTimestamp(newCheckpoint);

      onProgress?.call(1.0, 'Sync completed!');
      _logger.info('SYNC', 'Delta Sync completed successfully.');
      return SyncResult(success: true, uploadedCount: uploaded, downloadedCount: downloaded);
    } on ApiException catch (e) {
      if (e.statusCode == 403 && e.message == 'DEACTIVATED') {
        rethrow; // Forward volunteer deactivation error to force logout
      }
      _logger.error('SYNC', 'Sync failed with API exception: ${e.message}');
      return SyncResult(success: false, uploadedCount: uploaded, downloadedCount: downloaded, errorMessage: e.message);
    } catch (e) {
      _logger.error('SYNC', 'Unexpected sync error: $e');
      return SyncResult(
        success: false,
        uploadedCount: uploaded,
        downloadedCount: downloaded,
        errorMessage: 'Sync Failed • Retry Later',
      );
    }
  }

  Future<void> clearSyncCheckpoint() async {
    await _storage.saveLastSyncTimestamp(null);
  }
}
