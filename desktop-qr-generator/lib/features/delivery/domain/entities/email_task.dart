import 'package:equatable/equatable.dart';

enum DeliveryStatus {
  pending,
  sending,
  sent,
  failed,
}

class EmailTask extends Equatable {
  final String registrationId;
  final String email;
  final DeliveryStatus status;
  final DateTime? sentAt;
  final String? errorMessage;

  const EmailTask({
    required this.registrationId,
    required this.email,
    this.status = DeliveryStatus.pending,
    this.sentAt,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [registrationId, email, status, sentAt, errorMessage];
}
