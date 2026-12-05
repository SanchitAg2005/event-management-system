import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:qr_management_software/features/delivery/data/datasources/sqlite_email_history_datasource.dart';
import 'package:qr_management_software/features/delivery/data/repositories/email_history_repository_impl.dart';
import 'package:qr_management_software/features/delivery/domain/entities/email_history_record.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('SQLite Email History & Queue Tests', () {
    test('Persists and aggregates email history correctly', () async {
      final datasource = SqliteEmailHistoryDatasource();
      final repo = EmailHistoryRepositoryImpl(datasource: datasource);

      await repo.clearHistory();

      // 1. Batch Insert
      final records = [
        const EmailHistoryRecord(
          registrationId: 'TECH26-00001',
          participantName: 'Event Organizer',
          email: 'organizer@technika.in',
          qrGenerated: true,
          emailStatus: EmailDeliveryStatus.sent,
          batchId: 'BATCH-100',
        ),
        const EmailHistoryRecord(
          registrationId: 'TECH26-00002',
          participantName: 'Anjali Sharma',
          email: 'organizer@example.com',
          qrGenerated: true,
          emailStatus: EmailDeliveryStatus.failed,
          failureReason: 'Mailbox Full',
          batchId: 'BATCH-100',
        ),
        const EmailHistoryRecord(
          registrationId: 'TECH26-00003',
          participantName: 'Rahul Verma',
          email: 'rahul@technika.in',
          qrGenerated: true,
          emailStatus: EmailDeliveryStatus.pending,
          batchId: 'BATCH-101',
        ),
      ];

      await repo.saveRecords(records);

      // 2. Query All
      final fetched = await repo.getAllRecords();
      expect(fetched.length, equals(3));

      // 3. Stats Aggregation
      final stats = await repo.getStatistics();
      expect(stats['total'], equals(3));
      expect(stats['sent'], equals(1));
      expect(stats['failed'], equals(1));
      expect(stats['pending'], equals(1));
      expect(stats['successRate'], equals(50.0));

      // 4. Interrupted tasks detection
      final interrupted = await repo.getInterruptedSessionRecords();
      expect(interrupted.length, equals(1));
      expect(interrupted.first.registrationId, equals('TECH26-00003'));

      // 5. Discard interrupted
      await repo.markInterruptedAsDiscarded();
      final interruptedAfter = await repo.getInterruptedSessionRecords();
      expect(interruptedAfter.isEmpty, isTrue);

      final updatedStats = await repo.getStatistics();
      expect(updatedStats['failed'], equals(2));
    });
  });
}
