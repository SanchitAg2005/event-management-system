import 'package:equatable/equatable.dart';

enum EmailDeliveryStatus {
  pending,
  sending,
  sent,
  failed;

  static EmailDeliveryStatus fromString(String val) {
    switch (val.toLowerCase()) {
      case 'sending':
        return EmailDeliveryStatus.sending;
      case 'sent':
        return EmailDeliveryStatus.sent;
      case 'failed':
        return EmailDeliveryStatus.failed;
      case 'pending':
      default:
        return EmailDeliveryStatus.pending;
    }
  }
}

class EmailHistoryRecord extends Equatable {
  final int? id;
  final String registrationId;
  final String participantName;
  final String email;
  final bool qrGenerated;
  final EmailDeliveryStatus emailStatus;
  final DateTime? generatedAt;
  final DateTime? sentAt;
  final DateTime? lastAttemptAt;
  final int retryCount;
  final String? failureReason;
  final String? smtpResponse;
  final int smtpDuration; // milliseconds
  final String? batchId;

  const EmailHistoryRecord({
    this.id,
    required this.registrationId,
    required this.participantName,
    required this.email,
    this.qrGenerated = true,
    this.emailStatus = EmailDeliveryStatus.pending,
    this.generatedAt,
    this.sentAt,
    this.lastAttemptAt,
    this.retryCount = 0,
    this.failureReason,
    this.smtpResponse,
    this.smtpDuration = 0,
    this.batchId,
  });

  EmailHistoryRecord copyWith({
    int? id,
    String? registrationId,
    String? participantName,
    String? email,
    bool? qrGenerated,
    EmailDeliveryStatus? emailStatus,
    DateTime? generatedAt,
    DateTime? sentAt,
    DateTime? lastAttemptAt,
    int? retryCount,
    String? failureReason,
    String? smtpResponse,
    int? smtpDuration,
    String? batchId,
  }) {
    return EmailHistoryRecord(
      id: id ?? this.id,
      registrationId: registrationId ?? this.registrationId,
      participantName: participantName ?? this.participantName,
      email: email ?? this.email,
      qrGenerated: qrGenerated ?? this.qrGenerated,
      emailStatus: emailStatus ?? this.emailStatus,
      generatedAt: generatedAt ?? this.generatedAt,
      sentAt: sentAt ?? this.sentAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      retryCount: retryCount ?? this.retryCount,
      failureReason: failureReason ?? this.failureReason,
      smtpResponse: smtpResponse ?? this.smtpResponse,
      smtpDuration: smtpDuration ?? this.smtpDuration,
      batchId: batchId ?? this.batchId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'registrationId': registrationId,
      'participantName': participantName,
      'email': email,
      'qrGenerated': qrGenerated ? 1 : 0,
      'emailStatus': emailStatus.name,
      'generatedAt': generatedAt?.toIso8601String(),
      'sentAt': sentAt?.toIso8601String(),
      'lastAttemptAt': lastAttemptAt?.toIso8601String(),
      'retryCount': retryCount,
      'failureReason': failureReason,
      'smtpResponse': smtpResponse,
      'smtpDuration': smtpDuration,
      'batchId': batchId,
    };
  }

  factory EmailHistoryRecord.fromMap(Map<String, dynamic> map) {
    return EmailHistoryRecord(
      id: map['id'] as int?,
      registrationId: map['registrationId'] as String? ?? '',
      participantName: map['participantName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      qrGenerated: (map['qrGenerated'] as int? ?? 1) == 1,
      emailStatus: EmailDeliveryStatus.fromString(map['emailStatus'] as String? ?? 'pending'),
      generatedAt: map['generatedAt'] != null ? DateTime.tryParse(map['generatedAt'] as String) : null,
      sentAt: map['sentAt'] != null ? DateTime.tryParse(map['sentAt'] as String) : null,
      lastAttemptAt: map['lastAttemptAt'] != null ? DateTime.tryParse(map['lastAttemptAt'] as String) : null,
      retryCount: (map['retryCount'] as num?)?.toInt() ?? 0,
      failureReason: map['failureReason'] as String?,
      smtpResponse: map['smtpResponse'] as String?,
      smtpDuration: (map['smtpDuration'] as num?)?.toInt() ?? 0,
      batchId: map['batchId'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        registrationId,
        participantName,
        email,
        qrGenerated,
        emailStatus,
        generatedAt,
        sentAt,
        lastAttemptAt,
        retryCount,
        failureReason,
        smtpResponse,
        smtpDuration,
        batchId,
      ];
}
