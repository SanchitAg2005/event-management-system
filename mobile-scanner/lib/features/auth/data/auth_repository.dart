import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dbcrypt/dbcrypt.dart';
import '../../../../core/api/supabase_rest_client.dart';
import '../../../../core/api/api_exception.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/services/device_info_service.dart';
import '../../../../core/services/logger_service.dart';

class AuthRepository {
  final SupabaseRestClient _supabase;
  final AppDatabase _db;
  final SecureStorageService _storage;
  final DeviceInfoService _deviceInfo;
  final LoggerService _logger;

  AuthRepository({
    SupabaseRestClient? supabase,
    AppDatabase? db,
    SecureStorageService? storage,
    DeviceInfoService? deviceInfo,
    LoggerService? logger,
  })  : _supabase = supabase ?? SupabaseRestClient(),
        _db = db ?? AppDatabase(),
        _storage = storage ?? SecureStorageService(),
        _deviceInfo = deviceInfo ?? DeviceInfoService(),
        _logger = logger ?? LoggerService();

  Future<Map<String, dynamic>> login({
    required String volunteerId,
    required String password,
    void Function(double progress, String message)? onProgress,
  }) async {
    final telemetry = await _deviceInfo.getDeviceTelemetry();
    final cleanId = volunteerId.trim();

    try {
      _logger.info('AUTH', 'Authenticating $cleanId (Supabase Role-based Detection)');

      String token = '';
      String name = 'Volunteer';
      String assignedEventId = 'ALL_EVENTS';
      Map<String, dynamic> eventData = {};
      bool isAdmin = false;

      // =======================================================================
      // 1. ADMIN AUTHENTICATION (Supabase GoTrue Auth)
      // =======================================================================
      if (cleanId.contains('@')) {
        // Authenticate with email against Supabase Auth users
        final authResp = await _supabase.authRequest('token?grant_type=password', data: {
          'email': cleanId.toLowerCase(),
          'password': password,
        });

        if (authResp.data != null && authResp.data['access_token'] != null) {
          token = authResp.data['access_token'];
          
          // Determine role from user metadata
          final user = authResp.data['user'] as Map<String, dynamic>?;
          final appMetadata = user?['app_metadata'] as Map<String, dynamic>?;
          final userMetadata = user?['user_metadata'] as Map<String, dynamic>?;
          final role = (appMetadata?['role'] ?? userMetadata?['role'] ?? user?['role'] ?? '').toString().toUpperCase();

          if (role != 'ADMIN') {
            throw ApiException(message: 'Access Denied: You do not have administrator privileges.');
          }

          isAdmin = true;
          name = userMetadata?['name'] as String? ?? 'Administrator';
          assignedEventId = 'ALL_EVENTS';
          eventData = {
            'event_id': 'ALL_EVENTS',
            'name': 'Master Event Control (All Events)',
            'category': 'Administration',
            'event_type': 'SYSTEM',
            'lifecycle_state': 'SCANNING_OPEN',
            'max_active_devices': 999,
          };
        } else {
          throw ApiException(message: 'Invalid Admin credentials');
        }
      } else {
        // =======================================================================
        // 2. VOLUNTEER AUTHENTICATION (Supabase DB + BCrypt Verification)
        // =======================================================================
        final volIdUpper = cleanId.toUpperCase();
        final volQuery = await _supabase.queryTable('volunteers', queryParameters: {
          'select': 'volunteer_id, name, password_hash, assigned_event_id, active_device_id, is_active',
          'volunteer_id': 'eq.$volIdUpper',
          'limit': '1',
        });

        if (volQuery.data == null || (volQuery.data is List && (volQuery.data as List).isEmpty)) {
          throw ApiException(message: 'Volunteer ID "$volIdUpper" not found. Request access from the administrator.');
        }

        final volRecord = (volQuery.data as List).first as Map<String, dynamic>;

        final isActive = volRecord['is_active'] as bool? ?? true;
        if (!isActive) {
          throw ApiException(message: 'Your volunteer account has been deactivated.');
        }

        // Secure password verification
        final storedPassword = volRecord['password_hash'] as String? ?? '';
        bool isPasswordValid = false;

        if (storedPassword.startsWith(RegExp(r'^\$2[ayb]\$'))) {
          try {
            isPasswordValid = DBCrypt().checkpw(password, storedPassword);
          } catch (_) {
            isPasswordValid = false;
          }
        } else {
          // Retro-compatibility for prototype plain text entries
          isPasswordValid = storedPassword == password;
        }

        if (!isPasswordValid) {
          throw ApiException(message: 'Invalid password for volunteer ID $volIdUpper');
        }

        name = volRecord['name'] as String? ?? 'Volunteer';
        assignedEventId = volRecord['assigned_event_id'] as String? ?? '';

        if (assignedEventId.isEmpty || assignedEventId == 'UNASSIGNED') {
          throw ApiException(message: 'You have not been assigned to any event yet.');
        }

        // Fetch assigned event details from Supabase
        try {
          final eventQuery = await _supabase.queryTable('events', queryParameters: {
            'select': '*',
            'event_id': 'eq.$assignedEventId',
            'limit': '1',
          });
          if (eventQuery.data is List && (eventQuery.data as List).isNotEmpty) {
            eventData = Map<String, dynamic>.from((eventQuery.data as List).first);
          }
        } catch (_) {}

        if (eventData.isEmpty) {
          eventData = {
            'event_id': assignedEventId,
            'name': assignedEventId == 'CAMPUS_ENTRY' ? 'Campus Entry Gate' : assignedEventId,
            'category': 'Festival Gate',
            'event_type': 'SYSTEM',
            'lifecycle_state': 'SCANNING_OPEN',
            'max_active_devices': 2,
          };
        }

        // Bind active hardware device ID
        try {
          await _supabase.updateTable(
            'volunteers',
            data: {
              'active_device_id': telemetry.deviceId,
              'last_login_at': DateTime.now().toIso8601String(),
            },
            queryParameters: {
              'volunteer_id': 'eq.$volIdUpper',
            },
          );
        } catch (_) {}

        token = 'vol-token-$volIdUpper-${DateTime.now().millisecondsSinceEpoch}';
      }

      // =======================================================================
      // 3. SAFE CLEANUP: Only clear reference caches, preserve pending queue
      // =======================================================================
      final pendingCount = await _db.getPendingSyncCount();
      if (pendingCount > 0) {
        _logger.warning('AUTH', 'Preserving $pendingCount unsynced items during login refresh');
        // Clear reference tables but protect outbox queue & attendance
        await _db.delete(_db.participantsTable).go();
        await _db.delete(_db.notificationsTable).go();
        await _db.delete(_db.contactsTable).go();
        await _db.delete(_db.assignedEventsTable).go();
      } else {
        await _db.clearAllData();
      }

      // 4. Persist Session & Role details
      final userRole = isAdmin ? 'ADMIN' : 'VOLUNTEER';
      await _storage.saveSession(
        token: token,
        volunteerId: cleanId.toUpperCase(),
        name: name,
        assignedEventId: assignedEventId,
        role: userRole,
      );

      // 5. Store Volunteer details locally
      await _db.into(_db.volunteersTable).insertOnConflictUpdate(
            VolunteersTableCompanion.insert(
              volunteerId: cleanId.toUpperCase(),
              name: name,
              assignedEventId: assignedEventId,
              activeDeviceId: Value(telemetry.deviceId),
              token: Value(token),
            ),
          );

      // 6. Store Assigned Event details locally
      await _db.into(_db.assignedEventsTable).insertOnConflictUpdate(
            AssignedEventsTableCompanion.insert(
              eventId: assignedEventId,
              name: eventData['name'] ?? assignedEventId,
              category: eventData['category'] ?? 'General',
              eventType: Value(eventData['event_type'] ?? 'COMPETITION'),
              lifecycleState: Value(eventData['lifecycle_state'] ?? 'SCANNING_OPEN'),
              maxActiveDevices: Value(eventData['max_active_devices'] ?? 1),
              venue: Value(eventData['venue']),
              day: Value(eventData['day']),
              startTime: Value(eventData['start_time']),
              endTime: Value(eventData['end_time']),
              updatedAt: Value(DateTime.now()),
            ),
          );

      // 7. Download Assigned Event Data DIRECTLY from Supabase PostgREST
      onProgress?.call(0.40, 'Downloading participants…');
      await syncInitialEventDataFromSupabase(assignedEventId, onProgress: onProgress);

      // 8. Save initial Delta Sync timestamp
      await _storage.saveLastSyncTimestamp(DateTime.now().toIso8601String());

      _logger.info('AUTH', 'Direct Supabase bootstrap completed for $cleanId');
      return {
        'token': token,
        'volunteer': {
          'volunteerId': cleanId.toUpperCase(),
          'name': name,
          'assignedEventId': assignedEventId,
          'role': userRole,
        },
        'assignedEvent': eventData,
      };
    } on ApiException catch (e) {
      if (e.statusCode == 0) {
        throw ApiException(
          message: 'Internet connection required for login.',
          statusCode: 0,
        );
      }
      _logger.error('AUTH', 'Login failed: ${e.message}');
      rethrow;
    } catch (e) {
      _logger.error('AUTH', 'Unexpected login error: $e');
      throw ApiException(message: 'Login failed: $e');
    }
  }

  /// Downloads all event data directly from Supabase PostgREST tables
  Future<void> syncInitialEventDataFromSupabase(
    String eventId, {
    void Function(double progress, String message)? onProgress,
  }) async {
    try {
      // 1. Direct Supabase Query: Participants (join registrations to scope by event)
      onProgress?.call(0.45, 'Downloading participants…');
      final Map<String, dynamic> params = {'select': '*'};
      final isEntryEvent = eventId.toUpperCase() == 'CAMPUS_ENTRY' || eventId.toUpperCase().contains('ENTRY');
      final isFoodEvent = eventId.toUpperCase().contains('FOOD') ||
          eventId.toUpperCase().contains('COUPON') ||
          eventId.toUpperCase().contains('MEAL');
      if (eventId != 'ALL_EVENTS' && !isEntryEvent && !isFoodEvent) {
        params['select'] = '*,registrations!inner(event_id)';
        params['registrations.event_id'] = 'eq.$eventId';
      }

      final partResp = await _supabase.queryTable('participants', queryParameters: params);

      if (partResp.data is List) {
        final List participants = partResp.data;
        await _db.batch((batch) {
          batch.insertAllOnConflictUpdate(
            _db.participantsTable,
            participants.map((p) => ParticipantsTableCompanion.insert(
                  registrationId: p['registration_id'],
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
      }
    } catch (e) {
      _logger.warning('AUTH', 'Could not download scoped participants: $e');
    }

    try {
      // 2. Direct Supabase Query: Attendance
      onProgress?.call(0.65, 'Downloading attendance records…');
      final Map<String, dynamic> params = {'select': '*'};
      if (eventId != 'ALL_EVENTS') {
        params['event_id'] = 'eq.$eventId';
      }

      final attResp = await _supabase.queryTable('attendance', queryParameters: params);

      if (attResp.data is List) {
        final List attendance = attResp.data;
        await _db.batch((batch) {
          batch.insertAllOnConflictUpdate(
            _db.attendanceTable,
            attendance.map((a) => AttendanceTableCompanion.insert(
                  id: a['offline_sync_id'] ?? '${a['event_id']}-${a['registration_id']}',
                  eventId: a['event_id'],
                  registrationId: a['registration_id'],
                  teamId: Value(a['team_id']),
                  scannedBy: a['scanned_by'] ?? 'server',
                  deviceId: Value(a['device_id']),
                  scanMode: Value(a['scan_mode'] ?? 'ONLINE'),
                  scanTime: DateTime.tryParse(a['scan_time'] ?? '') ?? DateTime.now(),
                  syncStatus: const Value('SYNCED'),
                  present: Value(a['present'] ?? true),
                )),
          );
        });
      }
    } catch (e) {
      _logger.warning('AUTH', 'Could not download attendance: $e');
    }

    try {
      // 3. Direct Supabase Query: Broadcast Notifications
      onProgress?.call(0.82, 'Downloading notifications…');
      final notifResp = await _supabase.queryTable('notifications', queryParameters: {
        'select': '*',
        'order': 'created_at.desc',
      });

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
      }
    } catch (e) {
      _logger.warning('AUTH', 'Could not download notifications: $e');
    }

    try {
      // 4. Direct Supabase Query: SOS Contacts (strictly ordered by priority)
      onProgress?.call(0.93, 'Downloading emergency contacts…');
      final sosResp = await _supabase.queryTable('contacts', queryParameters: {
        'select': '*',
        'order': 'priority.asc',
      });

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
    } catch (e) {
      _logger.warning('AUTH', 'Could not download contacts: $e');
    }

    try {
      // 5. Direct Supabase Query: Existing Winners (to populate Leaderboard / Winner Declaration View)
      final winParams = <String, dynamic>{'select': '*'};
      if (eventId != 'ALL_EVENTS') {
        winParams['event_id'] = 'eq.$eventId';
      }
      final winResp = await _supabase.queryTable('winners', queryParameters: winParams);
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
    } catch (e) {
      _logger.warning('AUTH', 'Could not download winners: $e');
    }
  }

  Future<void> logout() async {
    _logger.info('AUTH', 'Logging out: Wiping secure storage session token');
    // Lock session as completed by clearing active token/role, but KEEP the SQLite database intact
    await _storage.clearAll();
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(db: ref.watch(databaseProvider));
});
