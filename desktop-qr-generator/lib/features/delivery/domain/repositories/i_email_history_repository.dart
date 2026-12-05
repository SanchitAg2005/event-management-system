import 'package:qr_management_software/features/delivery/domain/entities/email_history_record.dart';
import 'package:qr_management_software/features/delivery/domain/entities/email_batch_record.dart';

abstract class IEmailHistoryRepository {
  Future<int> saveRecord(EmailHistoryRecord record);
  Future<void> saveRecords(List<EmailHistoryRecord> records);
  Future<List<EmailHistoryRecord>> getAllRecords();
  Future<List<EmailHistoryRecord>> getRecordsByStatus(EmailDeliveryStatus status);
  Future<List<EmailHistoryRecord>> getInterruptedSessionRecords();
  Future<void> markInterruptedAsDiscarded();
  Future<List<EmailBatchRecord>> getBatchHistory();
  Future<Map<String, dynamic>> getStatistics();
  Future<void> clearHistory();
}
