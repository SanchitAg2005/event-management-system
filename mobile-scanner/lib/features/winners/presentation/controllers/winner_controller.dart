import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/winner_repository.dart';
import '../../../../core/database/app_database.dart';

class WinnerState {
  final bool isLoading;
  final List<ParticipantsTableData> presentParticipants;
  final List<WinnersTableData> existingWinners;
  final String? errorMessage;
  final String? successMessage;
  final bool isTechnicalEvent;

  WinnerState({
    this.isLoading = false,
    this.presentParticipants = const [],
    this.existingWinners = const [],
    this.errorMessage,
    this.successMessage,
    this.isTechnicalEvent = true,
  });

  WinnerState copyWith({
    bool? isLoading,
    List<ParticipantsTableData>? presentParticipants,
    List<WinnersTableData>? existingWinners,
    String? errorMessage,
    String? successMessage,
    bool? isTechnicalEvent,
  }) {
    return WinnerState(
      isLoading: isLoading ?? this.isLoading,
      presentParticipants: presentParticipants ?? this.presentParticipants,
      existingWinners: existingWinners ?? this.existingWinners,
      errorMessage: errorMessage,
      successMessage: successMessage,
      isTechnicalEvent: isTechnicalEvent ?? this.isTechnicalEvent,
    );
  }
}

class WinnerController extends StateNotifier<WinnerState> {
  final WinnerRepository _repo;
  final AppDatabase _db;

  WinnerController(this._repo, this._db) : super(WinnerState()) {
    loadWinnersAndParticipants();
  }

  Future<void> loadWinnersAndParticipants({String query = ''}) async {
    state = state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      // Determine if current assigned event is Technical
      final assignedEventId = await _repo.getAssignedEventId();
      bool isTechnical = true;
      if (assignedEventId.isNotEmpty && assignedEventId != 'ALL_EVENTS') {
        final ev = await (_db.select(_db.assignedEventsTable)
              ..where((t) => t.eventId.equals(assignedEventId)))
            .getSingleOrNull();
        if (ev != null) {
          isTechnical = ev.category.trim().toLowerCase() == 'technical';
        }
      }

      // Non-technical events have scanning disabled, so attendance is not required.
      // Participants are assumed present and can be declared winners directly.
      final participants = await _db.searchPresentParticipants(
        query,
        requireAttendance: isTechnical,
      );
      final winners = await _repo.getLocalWinners();
      state = state.copyWith(
        isLoading: false,
        presentParticipants: participants,
        existingWinners: winners,
        isTechnicalEvent: isTechnical,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<bool> assignWinner({
    required int position,
    required String registrationId,
    String? teamId,
    String? remarks,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      await _repo.assignWinner(
        position: position,
        registrationId: registrationId,
        teamId: teamId,
        remarks: remarks,
      );

      final winners = await _repo.getLocalWinners();
      state = state.copyWith(
        isLoading: false,
        existingWinners: winners,
        successMessage: 'Position $position winner assigned successfully!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> removeWinner({
    required String eventId,
    required int position,
    required String registrationId,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      await _repo.removeWinner(
        eventId: eventId,
        position: position,
        registrationId: registrationId,
      );

      final winners = await _repo.getLocalWinners();
      state = state.copyWith(
        isLoading: false,
        existingWinners: winners,
        successMessage: 'Winner removed successfully!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> clearPosition({
    required String eventId,
    required int position,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      await _repo.clearPositionWinners(
        eventId: eventId,
        position: position,
      );

      final winners = await _repo.getLocalWinners();
      state = state.copyWith(
        isLoading: false,
        existingWinners: winners,
        successMessage: 'Position $position cleared successfully!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }
}

final winnerRepositoryProvider = Provider<WinnerRepository>((ref) {
  return WinnerRepository(db: ref.watch(databaseProvider));
});

final winnerControllerProvider = StateNotifierProvider<WinnerController, WinnerState>((ref) {
  return WinnerController(
    ref.watch(winnerRepositoryProvider),
    ref.watch(databaseProvider),
  );
});
