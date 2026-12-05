import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:qr_management_software/core/logging/app_logger.dart';
import 'package:qr_management_software/features/delivery/domain/entities/email_history_record.dart';
import 'package:qr_management_software/features/delivery/domain/entities/email_batch_record.dart';

class SqliteEmailHistoryDatasource {
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    // Initialize FFI for Windows desktop
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final dataDir = Directory(p.join(Directory.current.path, 'data'));
    if (!dataDir.existsSync()) {
      dataDir.createSync(recursive: true);
    }

    final dbPath = p.join(dataDir.path, 'technika_email_history.db');
    AppLogger.info('Initializing SQLite Email History DB at: $dbPath');

    return await databaseFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE EmailHistory (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              registrationId TEXT NOT NULL,
              participantName TEXT NOT NULL,
              email TEXT NOT NULL,
              qrGenerated INTEGER DEFAULT 1,
              emailStatus TEXT NOT NULL,
              generatedAt TEXT,
              sentAt TEXT,
              lastAttemptAt TEXT,
              retryCount INTEGER DEFAULT 0,
              failureReason TEXT,
              smtpResponse TEXT,
              smtpDuration INTEGER DEFAULT 0,
              batchId TEXT
            )
          ''');

          await db.execute('CREATE INDEX idx_email_reg_id ON EmailHistory(registrationId)');
          await db.execute('CREATE INDEX idx_email_status ON EmailHistory(emailStatus)');
          await db.execute('CREATE INDEX idx_email_batch_id ON EmailHistory(batchId)');
        },
      ),
    );
  }

  /// Inserts or updates an email history record
  Future<int> upsertRecord(EmailHistoryRecord record) async {
    final db = await database;
    if (record.id != null) {
      await db.update(
        'EmailHistory',
        record.toMap(),
        where: 'id = ?',
        whereArgs: [record.id],
      );
      return record.id!;
    } else {
      // Check if registrationId already exists in DB
      final existing = await db.query(
        'EmailHistory',
        where: 'registrationId = ?',
        whereArgs: [record.registrationId],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        final existingId = existing.first['id'] as int;
        await db.update(
          'EmailHistory',
          record.toMap(),
          where: 'id = ?',
          whereArgs: [existingId],
        );
        return existingId;
      } else {
        return await db.insert('EmailHistory', record.toMap());
      }
    }
  }

  /// Batch upsert for atomic bulk queue operations
  Future<void> batchUpsert(List<EmailHistoryRecord> records) async {
    final db = await database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final record in records) {
        final existing = await txn.query(
          'EmailHistory',
          where: 'registrationId = ?',
          whereArgs: [record.registrationId],
          limit: 1,
        );

        if (existing.isNotEmpty) {
          final existingId = existing.first['id'] as int;
          batch.update(
            'EmailHistory',
            record.toMap(),
            where: 'id = ?',
            whereArgs: [existingId],
          );
        } else {
          batch.insert('EmailHistory', record.toMap());
        }
      }
      await batch.commit(noResult: true);
    });
  }

  /// Fetches all email records ordered by last attempt or ID desc
  Future<List<EmailHistoryRecord>> getAllRecords() async {
    final db = await database;
    final maps = await db.query('EmailHistory', orderBy: 'id DESC');
    return maps.map((m) => EmailHistoryRecord.fromMap(m)).toList();
  }

  /// Fetches records filtered by status
  Future<List<EmailHistoryRecord>> getRecordsByStatus(EmailDeliveryStatus status) async {
    final db = await database;
    final maps = await db.query(
      'EmailHistory',
      where: 'emailStatus = ?',
      whereArgs: [status.name],
      orderBy: 'id DESC',
    );
    return maps.map((m) => EmailHistoryRecord.fromMap(m)).toList();
  }

  /// Fetches any pending/sending tasks that were interrupted across app crashes/restarts
  Future<List<EmailHistoryRecord>> getInterruptedSessionRecords() async {
    final db = await database;
    final maps = await db.query(
      'EmailHistory',
      where: 'emailStatus IN (?, ?)',
      whereArgs: [EmailDeliveryStatus.pending.name, EmailDeliveryStatus.sending.name],
      orderBy: 'id ASC',
    );
    return maps.map((m) => EmailHistoryRecord.fromMap(m)).toList();
  }

  /// Discards interrupted tasks by marking them as failed with reason
  Future<void> markInterruptedAsDiscarded() async {
    final db = await database;
    await db.update(
      'EmailHistory',
      {
        'emailStatus': EmailDeliveryStatus.failed.name,
        'failureReason': 'Session discarded by operator on restart',
        'lastAttemptAt': DateTime.now().toIso8601String(),
      },
      where: 'emailStatus IN (?, ?)',
      whereArgs: [EmailDeliveryStatus.pending.name, EmailDeliveryStatus.sending.name],
    );
  }

  /// Fetches all historical batch summaries
  Future<List<EmailBatchRecord>> getAllBatches() async {
    final db = await database;
    final results = await db.rawQuery('''
      SELECT 
        batchId,
        COUNT(*) as total,
        SUM(CASE WHEN emailStatus = 'sent' THEN 1 ELSE 0 END) as sent,
        SUM(CASE WHEN emailStatus = 'failed' THEN 1 ELSE 0 END) as failed,
        SUM(CASE WHEN emailStatus IN ('pending', 'sending') THEN 1 ELSE 0 END) as pending,
        MAX(lastAttemptAt) as latestDate,
        MIN(lastAttemptAt) as earliestDate,
        SUM(smtpDuration) as totalDuration
      FROM EmailHistory
      WHERE batchId IS NOT NULL AND batchId != ''
      GROUP BY batchId
      ORDER BY MAX(id) DESC
    ''');

    return results.map((m) => EmailBatchRecord.fromMap(m)).toList();
  }

  /// Calculates cumulative statistics from SQLite
  Future<Map<String, dynamic>> getStatistics() async {
    final db = await database;
    final totalResult = await db.rawQuery('SELECT COUNT(*) as count FROM EmailHistory');
    final sentResult = await db.rawQuery('SELECT COUNT(*) as count FROM EmailHistory WHERE emailStatus = ?', [EmailDeliveryStatus.sent.name]);
    final failedResult = await db.rawQuery('SELECT COUNT(*) as count FROM EmailHistory WHERE emailStatus = ?', [EmailDeliveryStatus.failed.name]);
    final pendingResult = await db.rawQuery('SELECT COUNT(*) as count FROM EmailHistory WHERE emailStatus IN (?, ?)', [EmailDeliveryStatus.pending.name, EmailDeliveryStatus.sending.name]);

    final total = totalResult.isNotEmpty ? (totalResult.first['count'] as num?)?.toInt() ?? 0 : 0;
    final sent = sentResult.isNotEmpty ? (sentResult.first['count'] as num?)?.toInt() ?? 0 : 0;
    final failed = failedResult.isNotEmpty ? (failedResult.first['count'] as num?)?.toInt() ?? 0 : 0;
    final pending = pendingResult.isNotEmpty ? (pendingResult.first['count'] as num?)?.toInt() ?? 0 : 0;

    final successRate = (sent + failed) > 0 ? (sent / (sent + failed) * 100) : 0.0;

    // Get last batch details
    final lastBatchResult = await db.rawQuery('''
      SELECT batchId, COUNT(*) as batchCount, 
             SUM(CASE WHEN emailStatus = 'sent' THEN 1 ELSE 0 END) as batchSent,
             SUM(CASE WHEN emailStatus = 'failed' THEN 1 ELSE 0 END) as batchFailed
      FROM EmailHistory 
      WHERE batchId IS NOT NULL AND batchId != ''
      GROUP BY batchId 
      ORDER BY MAX(id) DESC 
      LIMIT 1
    ''');

    String? lastBatchId;
    int lastBatchTotal = 0;
    int lastBatchSent = 0;
    int lastBatchFailed = 0;

    if (lastBatchResult.isNotEmpty) {
      final row = lastBatchResult.first;
      lastBatchId = row['batchId'] as String?;
      lastBatchTotal = (row['batchCount'] as num?)?.toInt() ?? 0;
      lastBatchSent = (row['batchSent'] as num?)?.toInt() ?? 0;
      lastBatchFailed = (row['batchFailed'] as num?)?.toInt() ?? 0;
    }

    return {
      'total': total,
      'sent': sent,
      'failed': failed,
      'pending': pending,
      'successRate': successRate,
      'lastBatchId': lastBatchId,
      'lastBatchTotal': lastBatchTotal,
      'lastBatchSent': lastBatchSent,
      'lastBatchFailed': lastBatchFailed,
    };
  }

  /// Clears all email history (maintenance only)
  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('EmailHistory');
  }
}
