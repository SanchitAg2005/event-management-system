import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

class DailyRollingSmtpLogger {
  static final DailyRollingSmtpLogger _instance = DailyRollingSmtpLogger._internal();
  factory DailyRollingSmtpLogger() => _instance;
  DailyRollingSmtpLogger._internal();

  final DateFormat _fileDateFormat = DateFormat('yyyy-MM-dd');
  final DateFormat _logDateFormat = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');

  File _getLogFile() {
    final logsDir = Directory(p.join(Directory.current.path, 'logs'));
    if (!logsDir.existsSync()) {
      logsDir.createSync(recursive: true);
    }
    final todayStr = _fileDateFormat.format(DateTime.now());
    return File(p.join(logsDir.path, 'smtp_$todayStr.log'));
  }

  Future<void> logAttempt({
    required String registrationId,
    required String participantName,
    required String recipientEmail,
    required String smtpHost,
    required int smtpPort,
    required String status,
    required int durationMs,
    String? smtpResponse,
    String? failureReason,
  }) async {
    try {
      final file = _getLogFile();
      final timestamp = _logDateFormat.format(DateTime.now());
      final buffer = StringBuffer();

      buffer.writeln('[$timestamp] [$registrationId] [$participantName] <$recipientEmail>');
      buffer.writeln('  Host: $smtpHost:$smtpPort | Status: $status | Duration: ${durationMs}ms');
      if (smtpResponse != null && smtpResponse.isNotEmpty) {
        buffer.writeln('  SMTP Response/Diagnostics: $smtpResponse');
      }
      if (failureReason != null && failureReason.isNotEmpty) {
        buffer.writeln('  Failure Reason: $failureReason');
      }
      buffer.writeln('--------------------------------------------------------------------------------');

      await file.writeAsString(buffer.toString(), mode: FileMode.append, flush: true);
    } catch (_) {
      // Avoid throwing on logging failures
    }
  }
}
