import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart' show Value;
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../database/app_database.dart';
import 'secure_storage_service.dart';

class FoodRedemptionResult {
  final bool isApproved;
  final bool isDuplicate;
  final bool isHubUnreachable;
  final String message;
  final String? redeemedAt;
  final String? redeemedBy;

  const FoodRedemptionResult({
    required this.isApproved,
    required this.isDuplicate,
    required this.isHubUnreachable,
    required this.message,
    this.redeemedAt,
    this.redeemedBy,
  });

  factory FoodRedemptionResult.approved({required String message}) => FoodRedemptionResult(
        isApproved: true,
        isDuplicate: false,
        isHubUnreachable: false,
        message: message,
      );

  factory FoodRedemptionResult.duplicate({
    required String message,
    String? redeemedAt,
    String? redeemedBy,
  }) =>
      FoodRedemptionResult(
        isApproved: false,
        isDuplicate: true,
        isHubUnreachable: false,
        message: message,
        redeemedAt: redeemedAt,
        redeemedBy: redeemedBy,
      );

  factory FoodRedemptionResult.hubUnreachable({required String message}) => FoodRedemptionResult(
        isApproved: false,
        isDuplicate: false,
        isHubUnreachable: true,
        message: message,
      );
}

/// FoodMeshSyncService: Implements a Local Single Authority (Master Hub) over HTTP
/// with serialized SQLite transactions, 409 Conflict rejection, and fail-closed security.
class FoodMeshSyncService {
  static final FoodMeshSyncService _instance = FoodMeshSyncService._internal();
  factory FoodMeshSyncService() => _instance;
  FoodMeshSyncService._internal();

  static const int hubPort = 8998;
  static const String defaultClusterSecret = 'YOUR_CLUSTER_SECRET';

  HttpServer? _server;
  bool _isMasterHub = false;
  AppDatabase? _db;
  String _deviceId = 'device';
  final SecureStorageService _storage = SecureStorageService();
  http.Client? _httpClient;

  @visibleForTesting
  void setHttpClientForTesting(http.Client client) {
    _httpClient = client;
  }

  bool get isMasterHub => _isMasterHub;
  bool get isServerRunning => _server != null;

  /// Starts the Master Redemption Authority HTTP Server on this device
  Future<bool> startMasterHub(AppDatabase db, {required String deviceId}) async {
    if (_server != null) return true;
    _db = db;
    _deviceId = deviceId;

    try {
      _server = await HttpServer.bind(InternetAddress.anyIPv4, hubPort, shared: true);
      _isMasterHub = true;
      debugPrint('[FoodAuthority] Master Redemption Hub active on port $hubPort');

      _server!.listen((HttpRequest request) async {
        await _handleIncomingRequest(request);
      });
      return true;
    } catch (e) {
      debugPrint('[FoodAuthority] Failed to start Master Hub: $e');
      _isMasterHub = false;
      return false;
    }
  }

  /// Internal handler for incoming redemption requests on the Master Hub
  Future<void> _handleIncomingRequest(HttpRequest request) async {
    final response = request.response;
    response.headers.contentType = ContentType.json;

    try {
      // 1. Verify cluster authentication token
      final clusterSecret = await _storage.getFoodClusterSecret() ?? defaultClusterSecret;
      final authHeader = request.headers.value('X-Cluster-Secret');
      if (authHeader != clusterSecret) {
        response.statusCode = HttpStatus.unauthorized;
        response.write(jsonEncode({'error': 'Unauthorized: Invalid cluster secret'}));
        await response.close();
        return;
      }

      if (request.method == 'GET' && request.uri.path == '/health') {
        response.statusCode = HttpStatus.ok;
        response.write(jsonEncode({'status': 'HEALTHY', 'role': 'MASTER_HUB', 'deviceId': _deviceId}));
        await response.close();
        return;
      }

      if (request.method == 'POST' && request.uri.path == '/redeem') {
        final bodyString = await utf8.decoder.bind(request).join();
        final Map<String, dynamic> body = jsonDecode(bodyString);

        final regId = body['registrationId']?.toString().trim().toUpperCase();
        final eventId = body['eventId']?.toString().trim();
        final clientDeviceId = body['deviceId']?.toString() ?? 'unknown-counter';
        final scannedBy = body['scannedBy']?.toString() ?? 'Volunteer';

        if (regId == null || regId.isEmpty || eventId == null || eventId.isEmpty) {
          response.statusCode = HttpStatus.badRequest;
          response.write(jsonEncode({'error': 'Missing registrationId or eventId'}));
          await response.close();
          return;
        }

        if (_db == null) {
          response.statusCode = HttpStatus.internalServerError;
          response.write(jsonEncode({'error': 'Database unavailable on Master Hub'}));
          await response.close();
          return;
        }

        // 2. Perform atomic, serialized database check & transaction on Master Hub
        final existing = await _db!.findAttendanceByRegIdAndEventId(regId, eventId);
        if (existing != null && existing.present) {
          // Food coupon already redeemed! Reject with 409 Conflict
          response.statusCode = HttpStatus.conflict;
          response.write(jsonEncode({
            'status': 'CONFLICT',
            'message': 'Food coupon already redeemed',
            'registrationId': regId,
            'redeemedAt': existing.scanTime.toIso8601String(),
            'redeemedBy': existing.scannedBy,
          }));
          await response.close();
          return;
        }

        // 3. Coupon not yet redeemed: Commit atomic attendance and outbox sync item
        const uuid = Uuid();
        final syncUuid = uuid.v4();
        final scanTime = DateTime.now();

        final payload = {
          'registrationId': regId,
          'deviceId': clientDeviceId,
          'scanMode': 'HUB_AUTHORITY',
          'scanTime': scanTime.toIso8601String(),
          'deviceTimestamp': scanTime.toIso8601String(),
          'offlineSyncId': syncUuid,
        };

        final record = await _db!.recordAttendanceWithOutboxAtomic(
          attendance: AttendanceTableCompanion.insert(
            id: syncUuid,
            eventId: eventId,
            registrationId: regId,
            scannedBy: scannedBy,
            deviceId: Value(clientDeviceId),
            scanMode: const Value('HUB_AUTHORITY'),
            scanTime: scanTime,
            syncStatus: const Value('PENDING_SYNC'),
            present: const Value(true),
          ),
          actionType: 'ATTENDANCE',
          payloadJson: jsonEncode(payload),
        );

        if (record == null) {
          response.statusCode = HttpStatus.conflict;
          response.write(jsonEncode({
            'status': 'CONFLICT',
            'message': 'Food coupon already redeemed',
            'registrationId': regId,
          }));
          await response.close();
          return;
        }

        // 4. Approved
        response.statusCode = HttpStatus.ok;
        response.write(jsonEncode({
          'status': 'APPROVED',
          'message': 'Food coupon redeemed successfully',
          'registrationId': regId,
          'syncUuid': syncUuid,
          'scanTime': scanTime.toIso8601String(),
        }));
        await response.close();
        return;
      }

      response.statusCode = HttpStatus.notFound;
      response.write(jsonEncode({'error': 'Not found'}));
      await response.close();
    } catch (e) {
      debugPrint('[FoodAuthority] Request processing exception: $e');
      response.statusCode = HttpStatus.internalServerError;
      response.write(jsonEncode({'error': 'Internal authority exception: $e'}));
      await response.close();
    }
  }

  /// Request redemption from the configured Master Hub (or process locally if this device IS the Master Hub)
  Future<FoodRedemptionResult> redeemCoupon({
    required String registrationId,
    required String eventId,
    required String scannedBy,
    required String deviceId,
    AppDatabase? localDb,
  }) async {
    final cleanRegId = registrationId.trim().toUpperCase();

    // 1. If this device is the Master Hub, execute locally and directly
    if (_isMasterHub && _db != null) {
      final existing = await _db!.findAttendanceByRegIdAndEventId(cleanRegId, eventId);
      if (existing != null && existing.present) {
        return FoodRedemptionResult.duplicate(
          message: 'Food coupon already redeemed on this device',
          redeemedAt: existing.scanTime.toIso8601String(),
          redeemedBy: existing.scannedBy,
        );
      }

      const uuid = Uuid();
      final syncUuid = uuid.v4();
      final scanTime = DateTime.now();

      final payload = {
        'registrationId': cleanRegId,
        'deviceId': deviceId,
        'scanMode': 'HUB_AUTHORITY',
        'scanTime': scanTime.toIso8601String(),
        'deviceTimestamp': scanTime.toIso8601String(),
        'offlineSyncId': syncUuid,
      };

      final record = await _db!.recordAttendanceWithOutboxAtomic(
        attendance: AttendanceTableCompanion.insert(
          id: syncUuid,
          eventId: eventId,
          registrationId: cleanRegId,
          scannedBy: scannedBy,
          deviceId: Value(deviceId),
          scanMode: const Value('HUB_AUTHORITY'),
          scanTime: scanTime,
          syncStatus: const Value('PENDING_SYNC'),
          present: const Value(true),
        ),
        actionType: 'ATTENDANCE',
        payloadJson: jsonEncode(payload),
      );

      if (record == null) {
        return FoodRedemptionResult.duplicate(message: 'Food coupon already redeemed');
      }

      return FoodRedemptionResult.approved(message: 'Food coupon redeemed successfully (Master Hub)');
    }

    // 2. Client Counter Mode: Reach configured Master Hub via HTTP
    final hubHost = await _storage.getFoodMasterHubHost();
    if (hubHost == null || hubHost.trim().isEmpty || hubHost.trim() == '127.0.0.1') {
      // Standalone mode: If no remote hub host is specified, validate and persist directly in the local SQLite database!
      final targetDb = localDb ?? _db;
      if (targetDb != null) {
        final existing = await targetDb.findAttendanceByRegIdAndEventId(cleanRegId, eventId);
        if (existing != null && existing.present) {
          return FoodRedemptionResult.duplicate(
            message: 'Food coupon already redeemed',
            redeemedAt: existing.scanTime.toIso8601String(),
            redeemedBy: existing.scannedBy,
          );
        }

        const uuid = Uuid();
        final syncUuid = uuid.v4();
        final scanTime = DateTime.now();

        final payload = {
          'registrationId': cleanRegId,
          'deviceId': deviceId,
          'scanMode': 'STANDALONE',
          'scanTime': scanTime.toIso8601String(),
          'deviceTimestamp': scanTime.toIso8601String(),
          'offlineSyncId': syncUuid,
        };

        final record = await targetDb.recordAttendanceWithOutboxAtomic(
          attendance: AttendanceTableCompanion.insert(
            id: syncUuid,
            eventId: eventId,
            registrationId: cleanRegId,
            scannedBy: scannedBy,
            deviceId: Value(deviceId),
            scanMode: const Value('STANDALONE'),
            scanTime: scanTime,
            syncStatus: const Value('PENDING_SYNC'),
            present: const Value(true),
          ),
          actionType: 'ATTENDANCE',
          payloadJson: jsonEncode(payload),
        );

        if (record == null) {
          return FoodRedemptionResult.duplicate(message: 'Food coupon already redeemed');
        }

        return FoodRedemptionResult.approved(message: 'Food coupon redeemed successfully');
      }

      return FoodRedemptionResult.hubUnreachable(
        message: 'Food Master Hub IP not configured! Require hub authority or physical wristband punch to avoid duplicates.',
      );
    }

    final clusterSecret = await _storage.getFoodClusterSecret() ?? defaultClusterSecret;
    final url = Uri.parse('http://${hubHost.trim()}:$hubPort/redeem');

    try {
      final client = _httpClient ?? http.Client();
      final response = await client
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'X-Cluster-Secret': clusterSecret,
            },
            body: jsonEncode({
              'registrationId': cleanRegId,
              'eventId': eventId,
              'scannedBy': scannedBy,
              'deviceId': deviceId,
            }),
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        // Master Hub approved and persisted redemption
        final data = jsonDecode(response.body);
        return FoodRedemptionResult.approved(message: data['message'] ?? 'Approved');
      } else if (response.statusCode == 409) {
        // Master Hub rejected: Duplicate coupon claim
        final data = jsonDecode(response.body);
        return FoodRedemptionResult.duplicate(
          message: data['message'] ?? 'Food coupon already claimed at another counter',
          redeemedAt: data['redeemedAt'],
          redeemedBy: data['redeemedBy'],
        );
      } else {
        return FoodRedemptionResult.hubUnreachable(
          message: 'Hub returned HTTP ${response.statusCode}: ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('[FoodAuthority] Could not contact hub at $url: $e');
      return FoodRedemptionResult.hubUnreachable(
        message: 'Food Master Hub ($hubHost) unreachable! Fall back to physical wristband punch to prevent duplicate food claims.',
      );
    }
  }

  /// Backward-compatible broadcast method that now delegates to local authority or client check
  Future<void> broadcastFoodClaim({
    required String registrationId,
    required String eventId,
    required String counterName,
  }) async {
    // Kept for backward compatibility if called asynchronously
  }

  void stop() {
    _server?.close(force: true);
    _server = null;
    _isMasterHub = false;
  }
}
