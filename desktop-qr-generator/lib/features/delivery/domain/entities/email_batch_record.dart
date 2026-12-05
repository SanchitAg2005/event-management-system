import 'package:equatable/equatable.dart';

class EmailBatchRecord extends Equatable {
  final String batchId;
  final DateTime? date;
  final int total;
  final int sent;
  final int failed;
  final int pending;
  final int totalDurationMs;

  const EmailBatchRecord({
    required this.batchId,
    this.date,
    this.total = 0,
    this.sent = 0,
    this.failed = 0,
    this.pending = 0,
    this.totalDurationMs = 0,
  });

  String get formattedDuration {
    if (totalDurationMs <= 0) return '< 1s';
    final duration = Duration(milliseconds: totalDurationMs);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    }
    return '${seconds}s';
  }

  factory EmailBatchRecord.fromMap(Map<String, dynamic> map) {
    final dateStr = map['latestDate'] as String? ?? map['earliestDate'] as String?;
    return EmailBatchRecord(
      batchId: map['batchId'] as String? ?? 'Unknown',
      date: dateStr != null ? DateTime.tryParse(dateStr) : null,
      total: (map['total'] as num?)?.toInt() ?? 0,
      sent: (map['sent'] as num?)?.toInt() ?? 0,
      failed: (map['failed'] as num?)?.toInt() ?? 0,
      pending: (map['pending'] as num?)?.toInt() ?? 0,
      totalDurationMs: (map['totalDuration'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        batchId,
        date,
        total,
        sent,
        failed,
        pending,
        totalDurationMs,
      ];
}
