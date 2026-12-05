import 'package:equatable/equatable.dart';

class EnrolledEvent extends Equatable {
  final String eventId;
  final String eventName;
  final String category;
  final String registrationType; // 'INDIVIDUAL' or 'TEAM'
  final String? teamId;
  final String status; // 'CONFIRMED', 'PENDING'

  const EnrolledEvent({
    required this.eventId,
    required this.eventName,
    required this.category,
    required this.registrationType,
    this.teamId,
    required this.status,
  });

  @override
  List<Object?> get props => [eventId, eventName, category, registrationType, teamId, status];
}

class TeamMemberInfo extends Equatable {
  final String userId;
  final String name;
  final String role; // 'Leader' or 'Member'

  const TeamMemberInfo({
    required this.userId,
    required this.name,
    required this.role,
  });

  @override
  List<Object?> get props => [userId, name, role];
}

class TeamInfo extends Equatable {
  final String teamId;
  final String eventId;
  final String eventName;
  final String leaderId;
  final String leaderName;
  final String status;
  final int memberCount;
  final List<TeamMemberInfo> members;

  const TeamInfo({
    required this.teamId,
    required this.eventId,
    required this.eventName,
    required this.leaderId,
    required this.leaderName,
    required this.status,
    required this.memberCount,
    required this.members,
  });

  @override
  List<Object?> get props => [teamId, eventId, eventName, leaderId, leaderName, status, memberCount, members];
}

class Participant extends Equatable {
  final String registrationId;
  final String name;
  final int age;
  final String gender;
  final String email;
  final String whatsapp;
  final String institution;
  final String course;
  final String semester;
  final String paymentUTR;
  final String paymentScreenshotUrl;
  final DateTime registeredAt;
  final List<EnrolledEvent> enrolledEvents;
  final List<TeamInfo> teams;
  final bool isQrGenerated; // Evaluated dynamically based on local disk existence

  const Participant({
    required this.registrationId,
    required this.name,
    required this.age,
    required this.gender,
    required this.email,
    required this.whatsapp,
    required this.institution,
    required this.course,
    required this.semester,
    required this.paymentUTR,
    required this.paymentScreenshotUrl,
    required this.registeredAt,
    this.enrolledEvents = const [],
    this.teams = const [],
    this.isQrGenerated = false,
  });

  factory Participant.fromMinimal({
    required String registrationId,
    required String name,
    required String email,
    bool isQrGenerated = true,
  }) {
    return Participant(
      registrationId: registrationId,
      name: name,
      email: email,
      age: 0,
      gender: '',
      whatsapp: '',
      institution: '',
      course: '',
      semester: '',
      paymentUTR: '',
      paymentScreenshotUrl: '',
      registeredAt: DateTime.now(),
      isQrGenerated: isQrGenerated,
    );
  }

  Participant copyWith({
    String? registrationId,
    String? name,
    int? age,
    String? gender,
    String? email,
    String? whatsapp,
    String? institution,
    String? course,
    String? semester,
    String? paymentUTR,
    String? paymentScreenshotUrl,
    DateTime? registeredAt,
    List<EnrolledEvent>? enrolledEvents,
    List<TeamInfo>? teams,
    bool? isQrGenerated,
  }) {
    return Participant(
      registrationId: registrationId ?? this.registrationId,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      email: email ?? this.email,
      whatsapp: whatsapp ?? this.whatsapp,
      institution: institution ?? this.institution,
      course: course ?? this.course,
      semester: semester ?? this.semester,
      paymentUTR: paymentUTR ?? this.paymentUTR,
      paymentScreenshotUrl: paymentScreenshotUrl ?? this.paymentScreenshotUrl,
      registeredAt: registeredAt ?? this.registeredAt,
      enrolledEvents: enrolledEvents ?? this.enrolledEvents,
      teams: teams ?? this.teams,
      isQrGenerated: isQrGenerated ?? this.isQrGenerated,
    );
  }

  @override
  List<Object?> get props => [
        registrationId,
        name,
        email,
        whatsapp,
        institution,
        paymentUTR,
        isQrGenerated,
        enrolledEvents,
        teams,
      ];
}
