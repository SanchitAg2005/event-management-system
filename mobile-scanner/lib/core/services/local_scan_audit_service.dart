import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

class LocalScanAuditService {
  static final LocalScanAuditService _instance = LocalScanAuditService._internal();
  factory LocalScanAuditService() => _instance;
  LocalScanAuditService._internal();

  static const String _csvHeader = 'Timestamp,Registration_ID,Name,College,Event_ID,Scanned_By,Device_ID,Scan_Mode,Status,Message\n';

  /// Get the directory where scan CSV logs are persisted
  Future<Directory> _getStorageDirectory() async {
    // Primary: Application Documents Directory (always guaranteed writable and persisted)
    return await getApplicationDocumentsDirectory();
  }

  /// Get or create the CSV file for a given event ID
  Future<File> getCsvFile({String? eventId}) async {
    final dir = await _getStorageDirectory();
    final sanitizedEvent = (eventId != null && eventId.trim().isNotEmpty)
        ? eventId.trim().replaceAll(RegExp(r'[^\w\s\-]'), '_')
        : 'ALL_EVENTS';

    final nowStr = DateFormat('yyyy_MM_dd').format(DateTime.now());
    final fileName = 'technika_scans_${sanitizedEvent}_$nowStr.csv';
    final file = File('${dir.path}/$fileName');

    if (!await file.exists()) {
      await file.create(recursive: true);
      await file.writeAsString(_csvHeader);
    }
    return file;
  }

  /// Records an individual scan event directly to disk immediately
  Future<void> recordScan({
    required String registrationId,
    required String name,
    required String college,
    required String eventId,
    required String scannedBy,
    required String deviceId,
    required String scanMode,
    required String status,
    String? message,
  }) async {
    try {
      final file = await getCsvFile(eventId: eventId);
      final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

      final row = [
        _escapeCsv(timestamp),
        _escapeCsv(registrationId),
        _escapeCsv(name),
        _escapeCsv(college),
        _escapeCsv(eventId),
        _escapeCsv(scannedBy),
        _escapeCsv(deviceId),
        _escapeCsv(scanMode),
        _escapeCsv(status),
        _escapeCsv(message ?? ''),
      ].join(',') + '\n';

      await file.writeAsString(row, mode: FileMode.append, flush: true);
    } catch (e) {
      debugPrint('[LocalScanAuditService] Error writing scan to CSV: $e');
    }
  }

  /// Exports and shares the CSV file via native share sheet (WhatsApp, Email, Drive, etc.)
  /// Automatically saves a copy to the user-accessible Downloads directory on the device first.
  /// If [eventId] is null, finds and exports ALL scan CSV files on this device.
  Future<void> shareCsv(BuildContext context, {String? eventId}) async {
    try {
      if (eventId != null && eventId.isNotEmpty && eventId != 'ALL_EVENTS') {
        // Share the specific event CSV
        final file = await getCsvFile(eventId: eventId);
        if (!await file.exists() || (await file.length()) <= _csvHeader.length) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('No scans recorded yet for event: $eventId')),
            );
          }
          return;
        }

        // 1. Save backup copy to Downloads directory
        final savedCopy = await _copyToDownloads(file);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                savedCopy != null
                    ? 'CSV saved to Downloads: ${file.uri.pathSegments.last}'
                    : 'CSV saved locally',
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }

        // 2. Open Share Sheet
        await Share.shareXFiles(
          [XFile(file.path, mimeType: 'text/csv')],
          subject: 'Technika Scans Backup - $eventId',
          text: 'Technika Volunteer Scanner local audit log export.',
        );
      } else {
        // No specific event ID — share ALL csv files found on this device
        final allFiles = await listAllCsvFiles();
        final nonEmptyFiles = <File>[];
        for (final f in allFiles) {
          if (await f.exists() && (await f.length()) > _csvHeader.length) {
            nonEmptyFiles.add(f);
          }
        }

        if (nonEmptyFiles.isEmpty) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No scan records found on this device yet.')),
            );
          }
          return;
        }

        // Save backup copy of each file to Downloads
        int savedCount = 0;
        for (final f in nonEmptyFiles) {
          final res = await _copyToDownloads(f);
          if (res != null) savedCount++;
        }

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Saved $savedCount CSV backup file(s) to Downloads'),
              duration: const Duration(seconds: 2),
            ),
          );
        }

        // Open Share Sheet
        await Share.shareXFiles(
          nonEmptyFiles.map((f) => XFile(f.path, mimeType: 'text/csv')).toList(),
          subject: 'Technika Scans Backup — All Events',
          text: 'Technika Volunteer Scanner local audit log export (${nonEmptyFiles.length} file(s)).',
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share CSV: $e')),
        );
      }
    }
  }

  /// Copies a CSV file to the public Downloads folder on Android/Windows/iOS
  Future<File?> _copyToDownloads(File sourceFile) async {
    try {
      Directory? downloadsDir;
      if (Platform.isAndroid) {
        // Standard Android public Download directory
        final androidDownloadDir = Directory('/storage/emulated/0/Download');
        if (await androidDownloadDir.exists()) {
          downloadsDir = androidDownloadDir;
        } else {
          downloadsDir = await getExternalStorageDirectory();
        }
      } else {
        downloadsDir = await getDownloadsDirectory();
      }

      if (downloadsDir != null) {
        final fileName = sourceFile.uri.pathSegments.last;
        final targetPath = '${downloadsDir.path}/$fileName';
        return await sourceFile.copy(targetPath);
      }
    } catch (e) {
      debugPrint('[LocalScanAuditService] Could not copy to public downloads: $e');
    }
    return null;
  }

  /// Lists all CSV log files generated on this device
  Future<List<File>> listAllCsvFiles() async {
    try {
      final dir = await _getStorageDirectory();
      final entities = dir.listSync();
      return entities
          .whereType<File>()
          .where((f) => f.path.contains('technika_scans_') && f.path.endsWith('.csv'))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static String _escapeCsv(String field) {
    if (field.contains(',') || field.contains('"') || field.contains('\n') || field.contains('\r')) {
      return '"${field.replaceAll('"', '""')}"';
    }
    return field;
  }
}

