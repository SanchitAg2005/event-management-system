import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/secure_storage_service.dart';

class DashboardMetrics {
  final String volunteerName;
  final String eventId;
  final String eventName;
  final String eventCategory;
  final String eventType;
  final String lifecycleState;
  final int totalRegistered;
  final int presentCount;
  final int remainingCount;
  final int pendingSyncCount;
  final bool isCompetition;

  DashboardMetrics({
    required this.volunteerName,
    required this.eventId,
    required this.eventName,
    required this.eventCategory,
    required this.eventType,
    required this.lifecycleState,
    required this.totalRegistered,
    required this.presentCount,
    required this.remainingCount,
    required this.pendingSyncCount,
    required this.isCompetition,
  });

  factory DashboardMetrics.empty() => DashboardMetrics(
        volunteerName: '',
        eventId: '',
        eventName: 'Loading...',
        eventCategory: '',
        eventType: 'COMPETITION',
        lifecycleState: 'SCANNING_OPEN',
        totalRegistered: 0,
        presentCount: 0,
        remainingCount: 0,
        pendingSyncCount: 0,
        isCompetition: true,
      );
}

final dashboardMetricsStreamProvider = StreamProvider.autoDispose<DashboardMetrics>((ref) async* {
  final db = ref.watch(databaseProvider);
  final storage = SecureStorageService();

  final volunteerName = await storage.getVolunteerName() ?? 'Volunteer';
  final eventId = await storage.getAssignedEventId() ?? '';

  // Stream updates whenever participants, attendance, or event changes
  await for (final _ in db.select(db.attendanceTable).watch()) {
    final event = await (db.select(db.assignedEventsTable)..where((t) => t.eventId.equals(eventId))).getSingleOrNull();
    final total = await db.getTotalParticipantsCount();
    final present = await db.getPresentAttendanceCount();
    final pending = await db.getPendingSyncCount();

    final isComp = (event?.eventType ?? 'COMPETITION') == 'COMPETITION';
    final remaining = (total - present) < 0 ? 0 : (total - present);

    yield DashboardMetrics(
      volunteerName: volunteerName,
      eventId: eventId,
      eventName: event?.name ?? eventId,
      eventCategory: event?.category ?? 'General',
      eventType: event?.eventType ?? 'COMPETITION',
      lifecycleState: event?.lifecycleState ?? 'SCANNING_OPEN',
      totalRegistered: total,
      presentCount: present,
      remainingCount: remaining,
      pendingSyncCount: pending,
      isCompetition: isComp,
    );
  }
});
