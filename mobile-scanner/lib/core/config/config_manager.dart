import 'dart:convert';
import 'package:flutter/services.dart';
import 'app_config_models.dart';

class ConfigManager {
  static final ConfigManager _instance = ConfigManager._internal();
  factory ConfigManager() => _instance;
  ConfigManager._internal();

  AppSettings _app = const AppSettings();
  ApiSettings _api = const ApiSettings();
  SecuritySettings _security = const SecuritySettings();
  SyncSettings _sync = const SyncSettings();
  UiSettings _ui = const UiSettings();

  bool _isLoaded = false;
  String? _lastReloadError;
  DateTime? _lastLoadedTime;

  // Build-time defaults as fallback
  static const String _dartDefineQrSecret = String.fromEnvironment('QR_SECRET_KEY', defaultValue: 'k8vE9Y0aP3Z1xL5mQ8uR4tW7yB2cN6jK1vX0zP9qM3w=');
  static const String _dartDefineSupabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://YOUR_PROJECT_ID.supabase.co');
  static const String _dartDefineSupabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  AppSettings get app => _app;
  ApiSettings get api => _api;
  SecuritySettings get security => _security;
  SyncSettings get sync => _sync;
  UiSettings get ui => _ui;

  bool get isLoaded => _isLoaded;
  String? get lastReloadError => _lastReloadError;
  DateTime? get lastLoadedTime => _lastLoadedTime;

  // Keys & Secrets loaded directly from JSON with build-time fallback
  String get qrSecretKey => _security.qrSecretKey.isNotEmpty ? _security.qrSecretKey : _dartDefineQrSecret;
  String get supabaseUrl => _api.supabaseUrl.isNotEmpty ? _api.supabaseUrl : _dartDefineSupabaseUrl;
  String get supabaseAnonKey => _api.supabaseAnonKey.isNotEmpty ? _api.supabaseAnonKey : _dartDefineSupabaseAnonKey;

  /// Loads all 5 JSON configuration files from assets
  Future<bool> initialize() async {
    try {
      final appJson = await _loadJsonAsset('assets/config/app_config.json');
      final apiJson = await _loadJsonAsset('assets/config/api_config.json');
      final secJson = await _loadJsonAsset('assets/config/security_config.json');
      final syncJson = await _loadJsonAsset('assets/config/sync_config.json');
      final uiJson = await _loadJsonAsset('assets/config/ui_config.json');

      _app = AppSettings.fromJson(appJson);
      _api = ApiSettings.fromJson(apiJson);
      _security = SecuritySettings.fromJson(secJson);
      _sync = SyncSettings.fromJson(syncJson);
      _ui = UiSettings.fromJson(uiJson);

      _isLoaded = true;
      _lastReloadError = null;
      _lastLoadedTime = DateTime.now();
      return true;
    } catch (e) {
      _lastReloadError = e.toString();
      _isLoaded = true; // Fallback to safe defaults
      return false;
    }
  }

  /// Reload configuration dynamically at runtime (used from Settings)
  Future<bool> reloadConfiguration() async {
    return await initialize();
  }

  Future<Map<String, dynamic>> _loadJsonAsset(String path) async {
    try {
      final jsonString = await rootBundle.loadString(path);
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  /// Export configuration payload with sensitive data masked
  Map<String, dynamic> exportMaskedConfig() {
    return {
      'app': _app.toJson(),
      'api': {
        ..._api.toJson(),
        'supabaseAnonKey': '[REDACTED_SECRET]',
      },
      'security': {
        ..._security.toJson(),
        'qrSecretKey': '[REDACTED_SECRET]',
      },
      'sync': _sync.toJson(),
      'ui': _ui.toJson(),
      'loadedAt': _lastLoadedTime?.toIso8601String(),
    };
  }
}

// Global accessor alias
class Config {
  static ConfigManager get instance => ConfigManager();
  static AppSettings get app => ConfigManager().app;
  static ApiSettings get api => ConfigManager().api;
  static SecuritySettings get security => ConfigManager().security;
  static SyncSettings get sync => ConfigManager().sync;
  static UiSettings get ui => ConfigManager().ui;
  static String get qrSecretKey => ConfigManager().qrSecretKey;
  static String get supabaseUrl => ConfigManager().supabaseUrl;
  static String get supabaseAnonKey => ConfigManager().supabaseAnonKey;
}
