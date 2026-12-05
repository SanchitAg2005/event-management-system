import 'dart:io';
import 'package:csv/csv.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_management_software/core/logging/app_logger.dart';
import 'package:qr_management_software/features/participants/domain/entities/participant.dart';
import 'package:qr_management_software/features/delivery/domain/entities/email_history_record.dart';
import 'package:qr_management_software/features/delivery/domain/entities/email_batch_record.dart';
import 'package:qr_management_software/features/delivery/domain/repositories/i_email_history_repository.dart';
import 'package:qr_management_software/features/delivery/infrastructure/smtp_mailer.dart';
import 'package:qr_management_software/features/delivery/infrastructure/badge_printer.dart';

// EVENTS
abstract class DeliveryEvent extends Equatable {
  const DeliveryEvent();
  @override
  List<Object?> get props => [];
}

class InitDeliveryEngineEvent extends DeliveryEvent {}

class ResumePreviousSessionEvent extends DeliveryEvent {}

class DiscardPreviousSessionEvent extends DeliveryEvent {}

class SendSingleEmailEvent extends DeliveryEvent {
  final Participant participant;
  const SendSingleEmailEvent(this.participant);
  @override
  List<Object?> get props => [participant];
}

class SendBulkEmailEvent extends DeliveryEvent {
  final List<Participant> participants;
  const SendBulkEmailEvent(this.participants);
  @override
  List<Object?> get props => [participants];
}

class RetrySelectedEmailsEvent extends DeliveryEvent {
  final List<EmailHistoryRecord> records;
  const RetrySelectedEmailsEvent(this.records);
  @override
  List<Object?> get props => [records];
}

class RetryFailedEmailsEvent extends DeliveryEvent {}

class RetryBatchEvent extends DeliveryEvent {
  final String batchId;
  const RetryBatchEvent(this.batchId);
  @override
  List<Object?> get props => [batchId];
}

class LoadEmailHistoryEvent extends DeliveryEvent {}

class ExportEmailHistoryCsvEvent extends DeliveryEvent {
  final String targetFilePath;
  const ExportEmailHistoryCsvEvent(this.targetFilePath);
  @override
  List<Object?> get props => [targetFilePath];
}

class PrintBadgesEvent extends DeliveryEvent {
  final List<Participant> participants;
  const PrintBadgesEvent(this.participants);
  @override
  List<Object?> get props => [participants];
}

// STATES
enum DeliveryOpStatus { idle, running, success, error }

class DeliveryState extends Equatable {
  final DeliveryOpStatus status;
  final int totalEmails;
  final int sentEmails;
  final int failedEmails;
  final int pendingEmails;
  final double successRate;
  final String? lastBatchId;
  final int lastBatchTotal;
  final int lastBatchSent;
  final int lastBatchFailed;
  final bool hasInterruptedSession;
  final int interruptedCount;
  final String? currentAction;
  final String? errorMessage;
  final List<EmailHistoryRecord> historyRecords;
  final List<EmailBatchRecord> batchHistory;

  const DeliveryState({
    this.status = DeliveryOpStatus.idle,
    this.totalEmails = 0,
    this.sentEmails = 0,
    this.failedEmails = 0,
    this.pendingEmails = 0,
    this.successRate = 0.0,
    this.lastBatchId,
    this.lastBatchTotal = 0,
    this.lastBatchSent = 0,
    this.lastBatchFailed = 0,
    this.hasInterruptedSession = false,
    this.interruptedCount = 0,
    this.currentAction,
    this.errorMessage,
    this.historyRecords = const [],
    this.batchHistory = const [],
  });

  DeliveryState copyWith({
    DeliveryOpStatus? status,
    int? totalEmails,
    int? sentEmails,
    int? failedEmails,
    int? pendingEmails,
    double? successRate,
    String? lastBatchId,
    int? lastBatchTotal,
    int? lastBatchSent,
    int? lastBatchFailed,
    bool? hasInterruptedSession,
    int? interruptedCount,
    String? currentAction,
    String? errorMessage,
    List<EmailHistoryRecord>? historyRecords,
    List<EmailBatchRecord>? batchHistory,
  }) {
    return DeliveryState(
      status: status ?? this.status,
      totalEmails: totalEmails ?? this.totalEmails,
      sentEmails: sentEmails ?? this.sentEmails,
      failedEmails: failedEmails ?? this.failedEmails,
      pendingEmails: pendingEmails ?? this.pendingEmails,
      successRate: successRate ?? this.successRate,
      lastBatchId: lastBatchId ?? this.lastBatchId,
      lastBatchTotal: lastBatchTotal ?? this.lastBatchTotal,
      lastBatchSent: lastBatchSent ?? this.lastBatchSent,
      lastBatchFailed: lastBatchFailed ?? this.lastBatchFailed,
      hasInterruptedSession: hasInterruptedSession ?? this.hasInterruptedSession,
      interruptedCount: interruptedCount ?? this.interruptedCount,
      currentAction: currentAction ?? this.currentAction,
      errorMessage: errorMessage,
      historyRecords: historyRecords ?? this.historyRecords,
      batchHistory: batchHistory ?? this.batchHistory,
    );
  }

  @override
  List<Object?> get props => [
        status,
        totalEmails,
        sentEmails,
        failedEmails,
        pendingEmails,
        successRate,
        lastBatchId,
        lastBatchTotal,
        lastBatchSent,
        lastBatchFailed,
        hasInterruptedSession,
        interruptedCount,
        currentAction,
        errorMessage,
        historyRecords,
        batchHistory,
      ];
}

// BLOC
class DeliveryBloc extends Bloc<DeliveryEvent, DeliveryState> {
  final SmtpMailer _mailer;
  final BadgePrinter _printer;
  final IEmailHistoryRepository _historyRepo;

  DeliveryBloc({
    SmtpMailer? mailer,
    BadgePrinter? printer,
    required IEmailHistoryRepository historyRepo,
  })  : _mailer = mailer ?? SmtpMailer(),
        _printer = printer ?? BadgePrinter(),
        _historyRepo = historyRepo,
        super(const DeliveryState()) {
    on<InitDeliveryEngineEvent>(_onInitDeliveryEngine);
    on<ResumePreviousSessionEvent>(_onResumePreviousSession);
    on<DiscardPreviousSessionEvent>(_onDiscardPreviousSession);
    on<SendSingleEmailEvent>(_onSendSingleEmail);
    on<SendBulkEmailEvent>(_onSendBulkEmail);
    on<RetrySelectedEmailsEvent>(_onRetrySelectedEmails);
    on<RetryFailedEmailsEvent>(_onRetryFailedEmails);
    on<RetryBatchEvent>(_onRetryBatch);
    on<LoadEmailHistoryEvent>(_onLoadEmailHistory);
    on<ExportEmailHistoryCsvEvent>(_onExportEmailHistoryCsv);
    on<PrintBadgesEvent>(_onPrintBadges);
  }

  Future<void> _refreshStats(Emitter<DeliveryState> emit) async {
    final stats = await _historyRepo.getStatistics();
    final records = await _historyRepo.getAllRecords();
    final batches = await _historyRepo.getBatchHistory();

    emit(state.copyWith(
      totalEmails: stats['total'] as int,
      sentEmails: stats['sent'] as int,
      failedEmails: stats['failed'] as int,
      pendingEmails: stats['pending'] as int,
      successRate: stats['successRate'] as double,
      lastBatchId: stats['lastBatchId'] as String?,
      lastBatchTotal: stats['lastBatchTotal'] as int,
      lastBatchSent: stats['lastBatchSent'] as int,
      lastBatchFailed: stats['lastBatchFailed'] as int,
      historyRecords: records,
      batchHistory: batches,
    ));
  }

  Future<void> _onInitDeliveryEngine(
    InitDeliveryEngineEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    final interrupted = await _historyRepo.getInterruptedSessionRecords();
    final hasInterrupted = interrupted.isNotEmpty;

    await _refreshStats(emit);

    emit(state.copyWith(
      hasInterruptedSession: hasInterrupted,
      interruptedCount: interrupted.length,
    ));
  }

  Future<void> _onResumePreviousSession(
    ResumePreviousSessionEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    final interrupted = await _historyRepo.getInterruptedSessionRecords();
    emit(state.copyWith(hasInterruptedSession: false, interruptedCount: 0));

    if (interrupted.isEmpty) return;

    final participants = interrupted
        .map((r) => Participant.fromMinimal(
              registrationId: r.registrationId,
              name: r.participantName,
              email: r.email,
              isQrGenerated: r.qrGenerated,
            ))
        .toList();

    add(SendBulkEmailEvent(participants));
  }

  Future<void> _onDiscardPreviousSession(
    DiscardPreviousSessionEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    await _historyRepo.markInterruptedAsDiscarded();
    await _refreshStats(emit);
    emit(state.copyWith(hasInterruptedSession: false, interruptedCount: 0));
  }

  Future<void> _onLoadEmailHistory(
    LoadEmailHistoryEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    await _refreshStats(emit);
  }

  Future<void> _onSendSingleEmail(
    SendSingleEmailEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(
      status: DeliveryOpStatus.running,
      currentAction: 'Sending QR to ${event.participant.email}...',
    ));

    final initialRecord = EmailHistoryRecord(
      registrationId: event.participant.registrationId,
      participantName: event.participant.name,
      email: event.participant.email,
      qrGenerated: event.participant.isQrGenerated,
      emailStatus: EmailDeliveryStatus.sending,
      lastAttemptAt: DateTime.now(),
    );
    final recordId = await _historyRepo.saveRecord(initialRecord);

    final result = await _mailer.sendQrEmail(event.participant);

    final updatedRecord = initialRecord.copyWith(
      id: recordId,
      emailStatus: result.status,
      sentAt: result.success ? DateTime.now() : null,
      lastAttemptAt: DateTime.now(),
      failureReason: result.failureReason,
      smtpResponse: result.smtpResponse,
      smtpDuration: result.durationMs,
    );
    await _historyRepo.saveRecord(updatedRecord);

    await _refreshStats(emit);

    emit(state.copyWith(
      status: result.success ? DeliveryOpStatus.success : DeliveryOpStatus.error,
      currentAction: result.success
          ? 'Email delivered to ${event.participant.email}'
          : 'Failed: ${result.failureReason}',
      errorMessage: result.failureReason,
    ));
  }

  Future<void> _onSendBulkEmail(
    SendBulkEmailEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    final now = DateTime.now();
    final batchNumber = (await _historyRepo.getBatchHistory()).length + 1;
    final batchId = 'B${batchNumber.toString().padLeft(3, '0')}';

    final initialRecords = event.participants.map((p) => EmailHistoryRecord(
          registrationId: p.registrationId,
          participantName: p.name,
          email: p.email,
          qrGenerated: p.isQrGenerated,
          emailStatus: EmailDeliveryStatus.pending,
          batchId: batchId,
          generatedAt: now,
        )).toList();

    // 1. Atomic batch queue creation in SQLite
    await _historyRepo.saveRecords(initialRecords);
    await _refreshStats(emit);

    emit(state.copyWith(
      status: DeliveryOpStatus.running,
      currentAction: 'Starting email dispatch batch ($batchId)...',
    ));

    int sent = 0;
    int failed = 0;

    for (int i = 0; i < event.participants.length; i++) {
      final p = event.participants[i];

      // Mark sending
      var record = EmailHistoryRecord(
        registrationId: p.registrationId,
        participantName: p.name,
        email: p.email,
        qrGenerated: p.isQrGenerated,
        emailStatus: EmailDeliveryStatus.sending,
        lastAttemptAt: DateTime.now(),
        batchId: batchId,
      );
      final recId = await _historyRepo.saveRecord(record);

      emit(state.copyWith(
        currentAction: 'Sending ${i + 1}/${event.participants.length}: ${p.email}...',
      ));

      final result = await _mailer.sendQrEmail(p);

      record = record.copyWith(
        id: recId,
        emailStatus: result.status,
        sentAt: result.success ? DateTime.now() : null,
        lastAttemptAt: DateTime.now(),
        failureReason: result.failureReason,
        smtpResponse: result.smtpResponse,
        smtpDuration: result.durationMs,
      );
      await _historyRepo.saveRecord(record);

      if (result.success) {
        sent++;
      } else {
        failed++;
      }

      await _refreshStats(emit);

      // Throttling delay between dispatches (300ms)
      await Future.delayed(const Duration(milliseconds: 300));
    }

    emit(state.copyWith(
      status: DeliveryOpStatus.success,
      currentAction: 'Bulk email batch $batchId completed. $sent sent, $failed failed.',
    ));
  }

  Future<void> _onRetrySelectedEmails(
    RetrySelectedEmailsEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    final participants = event.records.map((r) => Participant.fromMinimal(
          registrationId: r.registrationId,
          name: r.participantName,
          email: r.email,
          isQrGenerated: r.qrGenerated,
        )).toList();

    add(SendBulkEmailEvent(participants));
  }

  Future<void> _onRetryFailedEmails(
    RetryFailedEmailsEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    final failedRecords = await _historyRepo.getRecordsByStatus(EmailDeliveryStatus.failed);
    if (failedRecords.isEmpty) {
      emit(state.copyWith(currentAction: 'No failed emails to retry.'));
      return;
    }

    add(RetrySelectedEmailsEvent(failedRecords));
  }

  Future<void> _onRetryBatch(
    RetryBatchEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    final allRecords = await _historyRepo.getAllRecords();
    final batchFailed = allRecords.where((r) => r.batchId == event.batchId && r.emailStatus == EmailDeliveryStatus.failed).toList();

    if (batchFailed.isEmpty) {
      emit(state.copyWith(currentAction: 'No failed emails found in batch ${event.batchId}.'));
      return;
    }

    add(RetrySelectedEmailsEvent(batchFailed));
  }

  Future<void> _onExportEmailHistoryCsv(
    ExportEmailHistoryCsvEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    try {
      final records = await _historyRepo.getAllRecords();
      List<List<dynamic>> rows = [
        [
          'Registration ID',
          'Participant Name',
          'Email',
          'QR Generated',
          'Email Status',
          'Sent Timestamp',
          'Last Attempt Timestamp',
          'Retry Count',
          'Failure Reason',
          'SMTP Response',
          'Duration (ms)',
          'Batch ID'
        ],
        ...records.map((r) => [
              r.registrationId,
              r.participantName,
              r.email,
              r.qrGenerated ? 'Yes' : 'No',
              r.emailStatus.name.toUpperCase(),
              r.sentAt?.toIso8601String() ?? '',
              r.lastAttemptAt?.toIso8601String() ?? '',
              r.retryCount,
              r.failureReason ?? '',
              r.smtpResponse ?? '',
              r.smtpDuration,
              r.batchId ?? ''
            ]),
      ];

      final csvData = const ListToCsvConverter().convert(rows);
      final file = File(event.targetFilePath);
      await file.writeAsString(csvData);

      emit(state.copyWith(
        currentAction: 'Email history successfully exported to ${event.targetFilePath}',
      ));
    } catch (e) {
      AppLogger.error('Failed to export CSV: $e');
      emit(state.copyWith(
        status: DeliveryOpStatus.error,
        errorMessage: 'CSV Export Failed: $e',
      ));
    }
  }

  Future<void> _onPrintBadges(
    PrintBadgesEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(
      status: DeliveryOpStatus.running,
      currentAction: 'Preparing ${event.participants.length} badges for printing...',
    ));

    try {
      await _printer.printBadges(event.participants);
      emit(state.copyWith(
        status: DeliveryOpStatus.success,
        currentAction: 'Sent ${event.participants.length} badges to Windows Printer.',
      ));
    } catch (e) {
      AppLogger.error('Badge print failed: $e');
      emit(state.copyWith(
        status: DeliveryOpStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
