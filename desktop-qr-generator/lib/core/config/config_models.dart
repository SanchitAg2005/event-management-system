class AppConfig {
  final String mongoUri;
  final String databaseName;
  final String outputDirectory;
  final int batchSize;
  final int workerThreads;
  final int connectionTimeoutSeconds;

  AppConfig({
    required this.mongoUri,
    required this.databaseName,
    required this.outputDirectory,
    required this.batchSize,
    required this.workerThreads,
    required this.connectionTimeoutSeconds,
  });

  factory AppConfig.defaultConfig() => AppConfig(
        mongoUri: 'mongodb://localhost:27017/technika',
        databaseName: 'technika',
        outputDirectory: r'D:\Technika QR Output',
        batchSize: 150,
        workerThreads: 4,
        connectionTimeoutSeconds: 10,
      );

  factory AppConfig.fromJson(Map<String, dynamic> json) => AppConfig(
        mongoUri: json['mongo_uri'] as String? ?? 'mongodb://localhost:27017/technika',
        databaseName: json['database_name'] as String? ?? 'technika',
        outputDirectory: json['output_directory'] as String? ?? r'D:\Technika QR Output',
        batchSize: (json['batch_size'] as num?)?.toInt() ?? 150,
        workerThreads: (json['worker_threads'] as num?)?.toInt() ?? 4,
        connectionTimeoutSeconds: (json['connection_timeout_seconds'] as num?)?.toInt() ?? 10,
      );

  Map<String, dynamic> toJson() => {
        'mongo_uri': mongoUri,
        'database_name': databaseName,
        'output_directory': outputDirectory,
        'batch_size': batchSize,
        'worker_threads': workerThreads,
        'connection_timeout_seconds': connectionTimeoutSeconds,
      };

  AppConfig copyWith({
    String? mongoUri,
    String? databaseName,
    String? outputDirectory,
    int? batchSize,
    int? workerThreads,
    int? connectionTimeoutSeconds,
  }) =>
      AppConfig(
        mongoUri: mongoUri ?? this.mongoUri,
        databaseName: databaseName ?? this.databaseName,
        outputDirectory: outputDirectory ?? this.outputDirectory,
        batchSize: batchSize ?? this.batchSize,
        workerThreads: workerThreads ?? this.workerThreads,
        connectionTimeoutSeconds: connectionTimeoutSeconds ?? this.connectionTimeoutSeconds,
      );
}

class BrandingConfig {
  final String eventName;
  final String primaryColorHex;
  final String secondaryColorHex;
  final String qrForegroundColorHex;
  final String qrBackgroundColorHex;
  final bool transparentBackground;
  final String qrModuleShape; // 'rounded', 'circle', 'square'
  final String finderPatternStyle; // 'rounded', 'circle', 'square'
  final String centerLogoPath;
  final double centerLogoScale; // 0.15 - 0.25
  final String errorCorrectionLevel; // 'H', 'Q', 'M', 'L'
  final int qrResolution;

  BrandingConfig({
    required this.eventName,
    required this.primaryColorHex,
    required this.secondaryColorHex,
    required this.qrForegroundColorHex,
    required this.qrBackgroundColorHex,
    required this.transparentBackground,
    required this.qrModuleShape,
    required this.finderPatternStyle,
    required this.centerLogoPath,
    required this.centerLogoScale,
    required this.errorCorrectionLevel,
    required this.qrResolution,
  });

  factory BrandingConfig.defaultConfig() => BrandingConfig(
        eventName: 'Technika 2026',
        primaryColorHex: '#4F46E5',
        secondaryColorHex: '#06B6D4',
        qrForegroundColorHex: '#0F172A',
        qrBackgroundColorHex: '#FFFFFF',
        transparentBackground: false,
        qrModuleShape: 'rounded',
        finderPatternStyle: 'rounded',
        centerLogoPath: 'assets/brand/event_logo.png',
        centerLogoScale: 0.20,
        errorCorrectionLevel: 'H',
        qrResolution: 512,
      );

  factory BrandingConfig.fromJson(Map<String, dynamic> json) => BrandingConfig(
        eventName: json['event_name'] as String? ?? 'Technika 2026',
        primaryColorHex: json['primary_color'] as String? ?? '#4F46E5',
        secondaryColorHex: json['secondary_color'] as String? ?? '#06B6D4',
        qrForegroundColorHex: json['qr_foreground_color'] as String? ?? '#0F172A',
        qrBackgroundColorHex: json['qr_background_color'] as String? ?? '#FFFFFF',
        transparentBackground: json['transparent_background'] as bool? ?? false,
        qrModuleShape: json['qr_module_shape'] as String? ?? 'rounded',
        finderPatternStyle: json['finder_pattern_style'] as String? ?? 'rounded',
        centerLogoPath: json['center_logo_path'] as String? ?? 'assets/brand/event_logo.png',
        centerLogoScale: (json['center_logo_scale'] as num?)?.toDouble() ?? 0.20,
        errorCorrectionLevel: json['error_correction_level'] as String? ?? 'H',
        qrResolution: (json['qr_resolution'] as num?)?.toInt() ?? 512,
      );

  Map<String, dynamic> toJson() => {
        'event_name': eventName,
        'primary_color': primaryColorHex,
        'secondary_color': secondaryColorHex,
        'qr_foreground_color': qrForegroundColorHex,
        'qr_background_color': qrBackgroundColorHex,
        'transparent_background': transparentBackground,
        'qr_module_shape': qrModuleShape,
        'finder_pattern_style': finderPatternStyle,
        'center_logo_path': centerLogoPath,
        'center_logo_scale': centerLogoScale,
        'error_correction_level': errorCorrectionLevel,
        'qr_resolution': qrResolution,
      };

  BrandingConfig copyWith({
    String? eventName,
    String? primaryColorHex,
    String? secondaryColorHex,
    String? qrForegroundColorHex,
    String? qrBackgroundColorHex,
    bool? transparentBackground,
    String? qrModuleShape,
    String? finderPatternStyle,
    String? centerLogoPath,
    double? centerLogoScale,
    String? errorCorrectionLevel,
    int? qrResolution,
  }) =>
      BrandingConfig(
        eventName: eventName ?? this.eventName,
        primaryColorHex: primaryColorHex ?? this.primaryColorHex,
        secondaryColorHex: secondaryColorHex ?? this.secondaryColorHex,
        qrForegroundColorHex: qrForegroundColorHex ?? this.qrForegroundColorHex,
        qrBackgroundColorHex: qrBackgroundColorHex ?? this.qrBackgroundColorHex,
        transparentBackground: transparentBackground ?? this.transparentBackground,
        qrModuleShape: qrModuleShape ?? this.qrModuleShape,
        finderPatternStyle: finderPatternStyle ?? this.finderPatternStyle,
        centerLogoPath: centerLogoPath ?? this.centerLogoPath,
        centerLogoScale: centerLogoScale ?? this.centerLogoScale,
        errorCorrectionLevel: errorCorrectionLevel ?? this.errorCorrectionLevel,
        qrResolution: qrResolution ?? this.qrResolution,
      );
}

class EncryptionConfig {
  final String secretKeyBase64;
  final String cipherAlgorithm;

  String get masterKeyBase64 => secretKeyBase64;

  EncryptionConfig({
    required this.secretKeyBase64,
    required this.cipherAlgorithm,
  });

  factory EncryptionConfig.defaultConfig() => EncryptionConfig(
        secretKeyBase64: 'k8vE9Y0aP3Z1xL5mQ8uR4tW7yB2cN6jK1vX0zP9qM3w=',
        cipherAlgorithm: 'AES-256-GCM',
      );

  factory EncryptionConfig.fromJson(Map<String, dynamic> json) => EncryptionConfig(
        secretKeyBase64: (json['secret_key_base64'] ?? json['master_key_base64']) as String? ?? 'k8vE9Y0aP3Z1xL5mQ8uR4tW7yB2cN6jK1vX0zP9qM3w=',
        cipherAlgorithm: json['cipher_algorithm'] as String? ?? 'AES-256-GCM',
      );

  Map<String, dynamic> toJson() => {
        'secret_key_base64': secretKeyBase64,
        'cipher_algorithm': cipherAlgorithm,
      };
}

class SmtpConfig {
  final String host;
  final int port;
  final String username;
  final String password;
  final String fromName;
  final String fromEmail;
  final int rateLimitPerMinute;
  final int maxRetries;
  final bool useTls;

  SmtpConfig({
    required this.host,
    required this.port,
    required this.username,
    required this.password,
    required this.fromName,
    required this.fromEmail,
    this.rateLimitPerMinute = 60,
    this.maxRetries = 3,
    this.useTls = true,
  });

  factory SmtpConfig.defaultConfig() => SmtpConfig(
        host: 'smtp.gmail.com',
        port: 587,
        username: 'core@technika.in',
        password: '',
        fromName: 'Technika Core Committee',
        fromEmail: 'core@technika.in',
      );

  factory SmtpConfig.fromJson(Map<String, dynamic> json) => SmtpConfig(
        host: json['smtp_host'] as String? ?? 'smtp.gmail.com',
        port: (json['smtp_port'] as num?)?.toInt() ?? 587,
        username: json['smtp_username'] as String? ?? '',
        password: json['smtp_password'] as String? ?? '',
        fromName: json['from_name'] as String? ?? 'Technika Core Committee',
        fromEmail: json['from_email'] as String? ?? '',
        rateLimitPerMinute: (json['rate_limit_per_minute'] as num?)?.toInt() ?? 60,
        maxRetries: (json['max_retries'] as num?)?.toInt() ?? 3,
        useTls: json['use_tls'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'smtp_host': host,
        'smtp_port': port,
        'smtp_username': username,
        'smtp_password': password,
        'from_name': fromName,
        'from_email': fromEmail,
        'rate_limit_per_minute': rateLimitPerMinute,
        'max_retries': maxRetries,
        'use_tls': useTls,
      };
}

class SecurityConfig {
  final String pinHash;
  final bool requireAuthOnStartup;

  SecurityConfig({
    required this.pinHash,
    this.requireAuthOnStartup = true,
  });

  factory SecurityConfig.defaultConfig() => SecurityConfig(
        // SHA-256 for default PIN "1234"
        pinHash: '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4',
        requireAuthOnStartup: true,
      );

  factory SecurityConfig.fromJson(Map<String, dynamic> json) => SecurityConfig(
        pinHash: json['pin_hash'] as String? ?? '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4',
        requireAuthOnStartup: json['require_auth_on_startup'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'pin_hash': pinHash,
        'require_auth_on_startup': requireAuthOnStartup,
      };
}
