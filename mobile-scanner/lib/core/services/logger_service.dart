import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../config/config_manager.dart';

enum LogLevel { debug, info, warning, error }

class LoggerService {
  final AppDatabase? _db;

  LoggerService([this._db]);

  Future<void> log({
    required LogLevel level,
    required String category,
    required String message,
    String? details,
  }) async {
    // In release mode, skip debug logs automatically
    if (kReleaseMode && level == LogLevel.debug) return;

    final levelStr = level.name.toUpperCase();
    final maskedMessage = _maskSensitiveData(message);
    final maskedDetails = details != null ? _maskSensitiveData(details) : null;

    debugPrint('[$levelStr][$category] $maskedMessage ${maskedDetails != null ? "($maskedDetails)" : ""}');

    if (_db != null) {
      try {
        await _db.insertDiagnosticLog(
          level: levelStr,
          category: category,
          message: maskedMessage,
          details: maskedDetails,
        );
      } catch (_) {}
    }
  }

  void debug(String category, String message, [String? details]) =>
      log(level: LogLevel.debug, category: category, message: message, details: details);

  void info(String category, String message, [String? details]) =>
      log(level: LogLevel.info, category: category, message: message, details: details);

  void warning(String category, String message, [String? details]) =>
      log(level: LogLevel.warning, category: category, message: message, details: details);

  void error(String category, String message, [String? details]) =>
      log(level: LogLevel.error, category: category, message: message, details: details);

  /// Automatically purge logs older than 7 days
  Future<void> purgeOldLogs() async {
    if (_db != null) {
      final threshold = DateTime.now().subtract(const Duration(days: 7));
      await _db.purgeLogsOlderThan(threshold);
    }
  }

  /// Automatically masks JWTs, AES keys, and Supabase keys
  static String _maskSensitiveData(String input) {
    var sanitized = input;
    // Mask Bearer tokens
    sanitized = sanitized.replaceAll(RegExp(r'Bearer\s+[A-Za-z0-9\-_=]+\.[A-Za-z0-9\-_=]+\.?[A-Za-z0-9\-_.+/=]*'), 'Bearer [REDACTED_JWT]');
    // Mask JWT tokens
    sanitized = sanitized.replaceAll(RegExp(r'eyJ[A-Za-z0-9\-_=]+\.[A-Za-z0-9\-_=]+\.?[A-Za-z0-9\-_.+/=]*'), '[REDACTED_JWT]');
    // Mask passwords
    sanitized = sanitized.replaceAll(RegExp(r'"password"\s*:\s*"[^"]+"'), '"password":"[REDACTED]"');
    // Mask QR secrets if matching
    final secret = Config.qrSecretKey;
    if (secret.isNotEmpty && sanitized.contains(secret)) {
      sanitized = sanitized.replaceAll(secret, '[REDACTED_SECRET]');
    }
    return sanitized;
  }
}

final loggerServiceProvider = Provider<LoggerService>((ref) {
  return LoggerService(ref.watch(databaseProvider));
});
