import 'dart:io';
import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:path_provider/path_provider.dart';
import '../config/config_manager.dart';
import '../database/app_database.dart';
import 'device_info_service.dart';
import 'secure_storage_service.dart';

class DiagnosticsPackageService {
  final AppDatabase _db;
  final DeviceInfoService _deviceInfo;
  final SecureStorageService _storage;

  DiagnosticsPackageService({
    AppDatabase? db,
    DeviceInfoService? deviceInfo,
    SecureStorageService? storage,
  })  : _db = db ?? AppDatabase(),
        _deviceInfo = deviceInfo ?? DeviceInfoService(),
        _storage = storage ?? SecureStorageService();

  /// Generates diagnostics.zip containing logs, config, device info, db stats, and sync history
  Future<File> generateDiagnosticsZip() async {
    final archive = Archive();
    final telemetry = await _deviceInfo.getDeviceTelemetry();
    final lastSyncStr = await _storage.getLastSyncTimestamp();
    final volunteerId = await _storage.getVolunteerId();
    final assignedEvent = await _storage.getAssignedEventId();

    // 1. app_info.json
    final appInfo = {
      'appName': Config.app.appName,
      'appVersion': Config.app.appVersion,
      'environment': Config.app.environment,
      'apiVersion': Config.app.apiVersion,
      'databaseVersion': Config.app.databaseVersion,
      'exportedAt': DateTime.now().toIso8601String(),
    };
    archive.addFile(ArchiveFile('app_info.json', utf8.encode(jsonEncode(appInfo)).length, utf8.encode(jsonEncode(appInfo))));

    // 2. device.json
    final devInfo = {
      'deviceId': telemetry.deviceId,
      'deviceModel': telemetry.deviceModel,
      'platform': telemetry.platform,
      'appVersion': telemetry.appVersion,
      'volunteerId': volunteerId ?? 'Unknown',
      'assignedEvent': assignedEvent ?? 'Unassigned',
      'lastSyncAt': lastSyncStr ?? 'Never',
    };
    archive.addFile(ArchiveFile('device.json', utf8.encode(jsonEncode(devInfo)).length, utf8.encode(jsonEncode(devInfo))));

    // 3. config/config_export.json (Masked secrets)
    final maskedConfig = ConfigManager().exportMaskedConfig();
    archive.addFile(ArchiveFile('config/config_export.json', utf8.encode(jsonEncode(maskedConfig)).length, utf8.encode(jsonEncode(maskedConfig))));

    // 4. logs/diagnostic_logs.json
    final logs = await _db.getRecentLogs(limit: 500);
    final logEntries = logs.map((l) => {
      'timestamp': l.timestamp.toIso8601String(),
      'level': l.level,
      'category': l.category,
      'message': l.message,
      'details': l.details,
    }).toList();
    archive.addFile(ArchiveFile('logs/diagnostic_logs.json', utf8.encode(jsonEncode(logEntries)).length, utf8.encode(jsonEncode(logEntries))));

    // 5. database_info.json
    final totalParts = await _db.getTotalParticipantsCount();
    final totalPresent = await _db.getPresentAttendanceCount();
    final pendingOutbox = await _db.getPendingSyncCount();
    final scannerStats = await _db.getScannerPerformanceStats();

    final dbInfo = {
      'totalParticipants': totalParts,
      'totalPresent': totalPresent,
      'pendingOutboxCount': pendingOutbox,
      'scannerPerformance': scannerStats,
    };
    archive.addFile(ArchiveFile('database_info.json', utf8.encode(jsonEncode(dbInfo)).length, utf8.encode(jsonEncode(dbInfo))));

    // Encode Zip Archive
    final zipEncoder = ZipEncoder();
    final encodedZip = zipEncoder.encode(archive);

    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final zipFile = File('${tempDir.path}/diagnostics_$timestamp.zip');
    await zipFile.writeAsBytes(encodedZip!);

    return zipFile;
  }
}
