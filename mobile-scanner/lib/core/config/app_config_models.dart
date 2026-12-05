class AppSettings {
  final String appName;
  final String appVersion;
  final String environment;
  final String apiVersion;
  final int databaseVersion;

  const AppSettings({
    this.appName = 'Technika Volunteer Scanner',
    this.appVersion = '1.0.0',
    this.environment = 'production',
    this.apiVersion = '1.0',
    this.databaseVersion = 1,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final appName = json['appName'] as String? ?? 'Technika Volunteer Scanner';
    final appVersion = json['appVersion'] as String? ?? '1.0.0';
    final environment = json['environment'] as String? ?? 'production';
    final apiVersion = json['apiVersion'] as String? ?? '1.0';
    final databaseVersion = json['databaseVersion'] as int? ?? 1;

    if (apiVersion.trim().isEmpty) {
      throw const FormatException('apiVersion cannot be empty');
    }

    return AppSettings(
      appName: appName,
      appVersion: appVersion,
      environment: environment,
      apiVersion: apiVersion,
      databaseVersion: databaseVersion,
    );
  }

  Map<String, dynamic> toJson() => {
        'appName': appName,
        'appVersion': appVersion,
        'environment': environment,
        'apiVersion': apiVersion,
        'databaseVersion': databaseVersion,
      };
}

class ApiSettings {
  final String supabaseUrl;
  final String supabaseAnonKey;
  final int connectTimeoutMs;
  final int receiveTimeoutMs;
  final int retryCount;
  final int retryDelayMs;

  const ApiSettings({
    this.supabaseUrl = 'https://YOUR_PROJECT_ID.supabase.co',
    this.supabaseAnonKey = '',
    this.connectTimeoutMs = 10000,
    this.receiveTimeoutMs = 15000,
    this.retryCount = 3,
    this.retryDelayMs = 500,
  });

  factory ApiSettings.fromJson(Map<String, dynamic> json) {
    final supabase = json['supabaseUrl'] as String? ?? 'https://YOUR_PROJECT_ID.supabase.co';
    final supabaseAnonKey = json['supabaseAnonKey'] as String? ?? '';
    final connectTimeout = json['connectTimeoutMs'] as int? ?? 10000;
    final receiveTimeout = json['receiveTimeoutMs'] as int? ?? 15000;
    final retry = json['retryCount'] as int? ?? 3;
    final retryDelay = json['retryDelayMs'] as int? ?? 500;

    if (!supabase.startsWith('http://') && !supabase.startsWith('https://')) {
      throw FormatException('Invalid supabaseUrl: $supabase');
    }
    if (connectTimeout <= 0 || receiveTimeout <= 0) {
      throw const FormatException('Timeout values must be greater than zero');
    }
    if (retry < 0 || retry > 10) {
      throw const FormatException('retryCount must be between 0 and 10');
    }

    return ApiSettings(
      supabaseUrl: supabase,
      supabaseAnonKey: supabaseAnonKey,
      connectTimeoutMs: connectTimeout,
      receiveTimeoutMs: receiveTimeout,
      retryCount: retry,
      retryDelayMs: retryDelay,
    );
  }

  Map<String, dynamic> toJson() => {
        'supabaseUrl': supabaseUrl,
        'supabaseAnonKey': supabaseAnonKey,
        'connectTimeoutMs': connectTimeoutMs,
        'receiveTimeoutMs': receiveTimeoutMs,
        'retryCount': retryCount,
        'retryDelayMs': retryDelayMs,
      };
}

class SecuritySettings {
  final int jwtRefreshMinutes;
  final String qrEncryptionVersion;
  final String qrSecretKey;
  final bool deviceBinding;
  final int sessionTimeoutMinutes;

  const SecuritySettings({
    this.jwtRefreshMinutes = 30,
    this.qrEncryptionVersion = 'AES256',
    this.qrSecretKey = 'technika_2026_aes_secret_key_prod',
    this.deviceBinding = true,
    this.sessionTimeoutMinutes = 1440,
  });

  factory SecuritySettings.fromJson(Map<String, dynamic> json) {
    final jwtRefresh = json['jwtRefreshMinutes'] as int? ?? 30;
    final qrVer = json['qrEncryptionVersion'] as String? ?? 'AES256';
    final qrKey = json['qrSecretKey'] as String? ?? 'technika_2026_aes_secret_key_prod';
    final deviceBinding = json['deviceBinding'] as bool? ?? true;
    final sessionTimeout = json['sessionTimeoutMinutes'] as int? ?? 1440;

    if (jwtRefresh <= 0) {
      throw const FormatException('jwtRefreshMinutes must be greater than zero');
    }

    return SecuritySettings(
      jwtRefreshMinutes: jwtRefresh,
      qrEncryptionVersion: qrVer,
      qrSecretKey: qrKey,
      deviceBinding: deviceBinding,
      sessionTimeoutMinutes: sessionTimeout,
    );
  }

  Map<String, dynamic> toJson() => {
        'jwtRefreshMinutes': jwtRefreshMinutes,
        'qrEncryptionVersion': qrEncryptionVersion,
        'qrSecretKey': qrSecretKey,
        'deviceBinding': deviceBinding,
        'sessionTimeoutMinutes': sessionTimeoutMinutes,
      };
}

class SyncSettings {
  final bool autoSyncOnLogin;
  final bool autoSyncOnResume;
  final bool autoSyncOnReconnect;
  final int batchUploadSize;
  final int maxRetryCount;
  final bool enableDiagnostics;

  const SyncSettings({
    this.autoSyncOnLogin = true,
    this.autoSyncOnResume = true,
    this.autoSyncOnReconnect = true,
    this.batchUploadSize = 100,
    this.maxRetryCount = 5,
    this.enableDiagnostics = true,
  });

  factory SyncSettings.fromJson(Map<String, dynamic> json) {
    final batchSize = json['batchUploadSize'] as int? ?? 100;
    final maxRetry = json['maxRetryCount'] as int? ?? 5;

    if (batchSize <= 0) {
      throw const FormatException('batchUploadSize must be greater than zero');
    }
    if (maxRetry < 0) {
      throw const FormatException('maxRetryCount cannot be negative');
    }

    return SyncSettings(
      autoSyncOnLogin: json['autoSyncOnLogin'] as bool? ?? true,
      autoSyncOnResume: json['autoSyncOnResume'] as bool? ?? true,
      autoSyncOnReconnect: json['autoSyncOnReconnect'] as bool? ?? true,
      batchUploadSize: batchSize,
      maxRetryCount: maxRetry,
      enableDiagnostics: json['enableDiagnostics'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'autoSyncOnLogin': autoSyncOnLogin,
        'autoSyncOnResume': autoSyncOnResume,
        'autoSyncOnReconnect': autoSyncOnReconnect,
        'batchUploadSize': batchUploadSize,
        'maxRetryCount': maxRetryCount,
        'enableDiagnostics': enableDiagnostics,
      };
}

class UiSettings {
  final int scannerCooldownMs;
  final int snackbarDurationMs;
  final bool continuousScan;
  final bool defaultFlash;
  final double defaultZoom;
  final String themeMode;

  const UiSettings({
    this.scannerCooldownMs = 1200,
    this.snackbarDurationMs = 1200,
    this.continuousScan = true,
    this.defaultFlash = false,
    this.defaultZoom = 1.0,
    this.themeMode = 'dark',
  });

  factory UiSettings.fromJson(Map<String, dynamic> json) {
    final cooldown = json['scannerCooldownMs'] as int? ?? 1200;
    final snackbar = json['snackbarDurationMs'] as int? ?? 1200;
    final zoom = (json['defaultZoom'] as num?)?.toDouble() ?? 1.0;

    if (cooldown < 0) {
      throw const FormatException('scannerCooldownMs cannot be negative');
    }
    if (snackbar < 0) {
      throw const FormatException('snackbarDurationMs cannot be negative');
    }

    return UiSettings(
      scannerCooldownMs: cooldown,
      snackbarDurationMs: snackbar,
      continuousScan: json['continuousScan'] as bool? ?? true,
      defaultFlash: json['defaultFlash'] as bool? ?? false,
      defaultZoom: zoom,
      themeMode: json['themeMode'] as String? ?? 'dark',
    );
  }

  Map<String, dynamic> toJson() => {
        'scannerCooldownMs': scannerCooldownMs,
        'snackbarDurationMs': snackbarDurationMs,
        'continuousScan': continuousScan,
        'defaultFlash': defaultFlash,
        'defaultZoom': defaultZoom,
        'themeMode': themeMode,
      };
}
