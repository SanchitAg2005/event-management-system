import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart' as p;

class LogEntry {
  final DateTime timestamp;
  final Level level;
  final String message;
  final dynamic error;
  final StackTrace? stackTrace;

  LogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    this.error,
    this.stackTrace,
  });

  String get formattedTime => DateFormat('HH:mm:ss').format(timestamp);
}

class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 80,
      colors: true,
      printEmojis: true,
    ),
  );

  static final List<LogEntry> _inMemoryLogs = [];
  static final StreamController<List<LogEntry>> _logStreamController =
      StreamController<List<LogEntry>>.broadcast();

  static List<LogEntry> get logs => List.unmodifiable(_inMemoryLogs);
  static Stream<List<LogEntry>> get logStream => _logStreamController.stream;

  static IOSink? _fileSink;

  static Future<void> initialize() async {
    try {
      final logsDir = Directory(p.join(Directory.current.path, 'logs'));
      if (!logsDir.existsSync()) {
        logsDir.createSync(recursive: true);
      }
      final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final logFile = File(p.join(logsDir.path, 'technika_qr_$dateStr.log'));
      _fileSink = logFile.openWrite(mode: FileMode.append);
      info('Logging initialized. Log file: ${logFile.path}');
    } catch (e) {
      if (kDebugMode) print('Failed to open log file: $e');
    }
  }

  static void debug(String message) => _log(Level.debug, message);
  static void info(String message) => _log(Level.info, message);
  static void warning(String message) => _log(Level.warning, message);
  static void warn(String message) => warning(message);
  static void error(String message, [dynamic err, StackTrace? st]) =>
      _log(Level.error, message, err, st);

  static void _log(Level level, String message, [dynamic err, StackTrace? st]) {
    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      message: message,
      error: err,
      stackTrace: st,
    );

    _inMemoryLogs.add(entry);
    if (_inMemoryLogs.length > 1000) {
      _inMemoryLogs.removeAt(0); // keep memory bounded
    }
    _logStreamController.add(List.unmodifiable(_inMemoryLogs));

    // Console output
    if (level == Level.error) {
      _logger.e(message, error: err, stackTrace: st);
    } else if (level == Level.warning) {
      _logger.w(message);
    } else if (level == Level.debug) {
      _logger.d(message);
    } else {
      _logger.i(message);
    }

    // Write to file
    if (_fileSink != null) {
      final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(entry.timestamp);
      final levelName = level.name.toUpperCase().padRight(7);
      _fileSink?.writeln('[$timestamp] [$levelName] $message');
      if (err != null) _fileSink?.writeln('  ERROR: $err');
      if (st != null) _fileSink?.writeln('  STACKTRACE:\n$st');
    }
  }

  static void clearLogs() {
    _inMemoryLogs.clear();
    _logStreamController.add([]);
  }
}
