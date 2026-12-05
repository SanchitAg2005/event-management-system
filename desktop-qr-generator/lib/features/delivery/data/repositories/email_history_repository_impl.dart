import 'package:qr_management_software/features/delivery/data/datasources/sqlite_email_history_datasource.dart';
import 'package:qr_management_software/features/delivery/domain/entities/email_history_record.dart';
import 'package:qr_management_software/features/delivery/domain/entities/email_batch_record.dart';
import 'package:qr_management_software/features/delivery/domain/repositories/i_email_history_repository.dart';

class EmailHistoryRepositoryImpl implements IEmailHistoryRepository {
  final SqliteEmailHistoryDatasource _datasource;

  EmailHistoryRepositoryImpl({SqliteEmailHistoryDatasource? datasource})
      : _datasource = datasource ?? SqliteEmailHistoryDatasource();

  @override
  Future<int> saveRecord(EmailHistoryRecord record) => _datasource.upsertRecord(record);

  @override
  Future<void> saveRecords(List<EmailHistoryRecord> records) => _datasource.batchUpsert(records);

  @override
  Future<List<EmailHistoryRecord>> getAllRecords() => _datasource.getAllRecords();

  @override
  Future<List<EmailHistoryRecord>> getRecordsByStatus(EmailDeliveryStatus status) =>
      _datasource.getRecordsByStatus(status);

  @override
  Future<List<EmailHistoryRecord>> getInterruptedSessionRecords() =>
      _datasource.getInterruptedSessionRecords();

  @override
  Future<void> markInterruptedAsDiscarded() => _datasource.markInterruptedAsDiscarded();

  @override
  Future<List<EmailBatchRecord>> getBatchHistory() => _datasource.getAllBatches();

  @override
  Future<Map<String, dynamic>> getStatistics() => _datasource.getStatistics();

  @override
  Future<void> clearHistory() => _datasource.clearHistory();
}
