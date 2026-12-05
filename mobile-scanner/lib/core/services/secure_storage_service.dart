import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  static const String _keyToken = 'auth_jwt_token';
  static const String _keyVolunteerId = 'auth_volunteer_id';
  static const String _keyVolunteerName = 'auth_volunteer_name';
  static const String _keyAssignedEventId = 'auth_assigned_event_id';
  static const String _keyUserRole = 'auth_user_role';
  static const String _keyServerUrl = 'custom_server_url';
  static const String _keyPermanentDeviceUuid = 'device_permanent_uuid';
  static const String _keyLastSyncTimestamp = 'delta_last_sync_timestamp';
  static const String _keyLastSessionValidation = 'auth_last_session_validation';
  static const String _keyLastApiSuccess = 'api_last_successful_call';
  static const String _keyFoodMasterHubHost = 'food_master_hub_host';
  static const String _keyFoodClusterSecret = 'food_cluster_shared_secret';

  Future<void> saveSession({
    required String token,
    required String volunteerId,
    required String name,
    required String assignedEventId,
    String role = 'VOLUNTEER',
  }) async {
    await _storage.write(key: _keyToken, value: token);
    await _storage.write(key: _keyVolunteerId, value: volunteerId);
    await _storage.write(key: _keyVolunteerName, value: name);
    await _storage.write(key: _keyAssignedEventId, value: assignedEventId);
    await _storage.write(key: _keyUserRole, value: role);
    await _storage.write(key: _keyLastSessionValidation, value: DateTime.now().toIso8601String());
  }

  Future<String?> getToken() => _storage.read(key: _keyToken);
  Future<String?> getVolunteerId() => _storage.read(key: _keyVolunteerId);
  Future<String?> getVolunteerName() => _storage.read(key: _keyVolunteerName);
  Future<String?> getAssignedEventId() => _storage.read(key: _keyAssignedEventId);
  Future<String> getUserRole() async => await _storage.read(key: _keyUserRole) ?? 'VOLUNTEER';

  Future<void> saveServerUrl(String url) => _storage.write(key: _keyServerUrl, value: url);
  Future<String?> getServerUrl() => _storage.read(key: _keyServerUrl);

  // Local Food Counter Master Hub Configuration
  Future<void> saveFoodMasterHubHost(String host) => _storage.write(key: _keyFoodMasterHubHost, value: host);
  Future<String?> getFoodMasterHubHost() => _storage.read(key: _keyFoodMasterHubHost);

  Future<void> saveFoodClusterSecret(String secret) => _storage.write(key: _keyFoodClusterSecret, value: secret);
  Future<String?> getFoodClusterSecret() => _storage.read(key: _keyFoodClusterSecret);

  // Permanent Device UUID (created once, hardware keychain backed)
  Future<String> getOrCreateDeviceUuid() async {
    var uuid = await _storage.read(key: _keyPermanentDeviceUuid);
    if (uuid == null || uuid.isEmpty) {
      uuid = const Uuid().v4();
      await _storage.write(key: _keyPermanentDeviceUuid, value: uuid);
    }
    return uuid;
  }

  // Delta Sync Timestamp
  Future<void> saveLastSyncTimestamp(String? isoTimestamp) =>
      isoTimestamp == null
          ? _storage.delete(key: _keyLastSyncTimestamp)
          : _storage.write(key: _keyLastSyncTimestamp, value: isoTimestamp);

  Future<String?> getLastSyncTimestamp() => _storage.read(key: _keyLastSyncTimestamp);

  // API Health Metrics
  Future<void> recordApiSuccess() =>
      _storage.write(key: _keyLastApiSuccess, value: DateTime.now().toIso8601String());

  Future<String?> getLastApiSuccess() => _storage.read(key: _keyLastApiSuccess);

  // Session Validation
  Future<void> updateSessionValidationTime() =>
      _storage.write(key: _keyLastSessionValidation, value: DateTime.now().toIso8601String());

  Future<DateTime?> getLastSessionValidationTime() async {
    final str = await _storage.read(key: _keyLastSessionValidation);
    if (str == null) return null;
    return DateTime.tryParse(str);
  }

  Future<bool> hasValidSession() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearAll() async {
    final deviceUuid = await _storage.read(key: _keyPermanentDeviceUuid);
    await _storage.deleteAll();
    if (deviceUuid != null) {
      // Preserve permanent device UUID even on logout
      await _storage.write(key: _keyPermanentDeviceUuid, value: deviceUuid);
    }
  }
}
