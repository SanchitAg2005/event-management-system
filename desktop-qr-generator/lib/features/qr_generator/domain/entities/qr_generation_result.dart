import 'package:equatable/equatable.dart';

class QrProgressUpdate extends Equatable {
  final int completedCount;
  final int totalCount;
  final double percentage;
  final String currentParticipantName;
  final String currentRegistrationId;
  final int generatedCount;
  final int skippedCount;
  final int failedCount;
  final Duration? estimatedTimeRemaining;

  const QrProgressUpdate({
    required this.completedCount,
    required this.totalCount,
    required this.percentage,
    required this.currentParticipantName,
    required this.currentRegistrationId,
    required this.generatedCount,
    required this.skippedCount,
    required this.failedCount,
    this.estimatedTimeRemaining,
  });

  @override
  List<Object?> get props => [
        completedCount,
        totalCount,
        percentage,
        currentParticipantName,
        currentRegistrationId,
        generatedCount,
        skippedCount,
        failedCount,
        estimatedTimeRemaining,
      ];
}

class QrFailureDetail extends Equatable {
  final String registrationId;
  final String name;
  final String reason;

  const QrFailureDetail({
    required this.registrationId,
    required this.name,
    required this.reason,
  });

  @override
  List<Object?> get props => [registrationId, name, reason];
}

class QrBatchSummary extends Equatable {
  final int generatedCount;
  final int skippedCount;
  final int failedCount;
  final Duration timeTaken;
  final String outputFolder;
  final List<QrFailureDetail> failures;

  const QrBatchSummary({
    required this.generatedCount,
    required this.skippedCount,
    required this.failedCount,
    required this.timeTaken,
    required this.outputFolder,
    this.failures = const [],
  });

  @override
  List<Object?> get props => [generatedCount, skippedCount, failedCount, timeTaken, outputFolder, failures];
}
