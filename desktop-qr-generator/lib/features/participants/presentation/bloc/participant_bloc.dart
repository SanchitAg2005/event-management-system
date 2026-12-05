import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/participant.dart';
import '../../domain/repositories/i_participant_repository.dart';
import '../../../../core/logging/app_logger.dart';

// EVENTS
abstract class ParticipantEvent extends Equatable {
  const ParticipantEvent();
  @override
  List<Object?> get props => [];
}

class LoadParticipantsEvent extends ParticipantEvent {
  final String? query;
  const LoadParticipantsEvent({this.query});
  @override
  List<Object?> get props => [query];
}

class SearchParticipantsEvent extends ParticipantEvent {
  final String query;
  const SearchParticipantsEvent(this.query);
  @override
  List<Object?> get props => [query];
}

class ToggleSelectParticipantEvent extends ParticipantEvent {
  final String registrationId;
  const ToggleSelectParticipantEvent(this.registrationId);
  @override
  List<Object?> get props => [registrationId];
}

class SelectAllParticipantsEvent extends ParticipantEvent {
  final bool selectAll;
  const SelectAllParticipantsEvent(this.selectAll);
  @override
  List<Object?> get props => [selectAll];
}

class SelectParticipantDetailEvent extends ParticipantEvent {
  final Participant? participant;
  const SelectParticipantDetailEvent(this.participant);
  @override
  List<Object?> get props => [participant];
}

// STATES
enum ParticipantStatus { initial, loading, loaded, error }

class ParticipantState extends Equatable {
  final ParticipantStatus status;
  final List<Participant> allParticipants;
  final List<Participant> filteredParticipants;
  final Set<String> selectedRegistrationIds;
  final Participant? selectedDetailParticipant;
  final String? errorMessage;
  final String searchQuery;

  const ParticipantState({
    this.status = ParticipantStatus.initial,
    this.allParticipants = const [],
    this.filteredParticipants = const [],
    this.selectedRegistrationIds = const {},
    this.selectedDetailParticipant,
    this.errorMessage,
    this.searchQuery = '',
  });

  int get totalCount => allParticipants.length;
  int get generatedCount => allParticipants.where((p) => p.isQrGenerated).length;
  int get pendingCount => allParticipants.where((p) => !p.isQrGenerated).length;
  int get selectedCount => selectedRegistrationIds.length;

  List<Participant> get selectedParticipants =>
      allParticipants.where((p) => selectedRegistrationIds.contains(p.registrationId)).toList();

  List<Participant> get pendingParticipants =>
      allParticipants.where((p) => !p.isQrGenerated).toList();

  ParticipantState copyWith({
    ParticipantStatus? status,
    List<Participant>? allParticipants,
    List<Participant>? filteredParticipants,
    Set<String>? selectedRegistrationIds,
    Participant? selectedDetailParticipant,
    bool clearDetail = false,
    String? errorMessage,
    String? searchQuery,
  }) {
    return ParticipantState(
      status: status ?? this.status,
      allParticipants: allParticipants ?? this.allParticipants,
      filteredParticipants: filteredParticipants ?? this.filteredParticipants,
      selectedRegistrationIds: selectedRegistrationIds ?? this.selectedRegistrationIds,
      selectedDetailParticipant: clearDetail ? null : (selectedDetailParticipant ?? this.selectedDetailParticipant),
      errorMessage: errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allParticipants,
        filteredParticipants,
        selectedRegistrationIds,
        selectedDetailParticipant,
        errorMessage,
        searchQuery,
      ];
}

// BLOC
class ParticipantBloc extends Bloc<ParticipantEvent, ParticipantState> {
  final IParticipantRepository _repository;

  ParticipantBloc({required IParticipantRepository repository})
      : _repository = repository,
        super(const ParticipantState()) {
    on<LoadParticipantsEvent>(_onLoadParticipants);
    on<SearchParticipantsEvent>(_onSearchParticipants);
    on<ToggleSelectParticipantEvent>(_onToggleSelect);
    on<SelectAllParticipantsEvent>(_onSelectAll);
    on<SelectParticipantDetailEvent>(_onSelectDetail);
  }

  Future<void> _onLoadParticipants(
    LoadParticipantsEvent event,
    Emitter<ParticipantState> emit,
  ) async {
    emit(state.copyWith(status: ParticipantStatus.loading));
    try {
      final list = await _repository.fetchParticipants(searchQuery: event.query);
      emit(state.copyWith(
        status: ParticipantStatus.loaded,
        allParticipants: list,
        filteredParticipants: list,
        searchQuery: event.query ?? '',
      ));
    } catch (e, stack) {
      AppLogger.error('Failed to load participants', e, stack);
      emit(state.copyWith(
        status: ParticipantStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onSearchParticipants(
    SearchParticipantsEvent event,
    Emitter<ParticipantState> emit,
  ) {
    final query = event.query.toLowerCase().trim();
    if (query.isEmpty) {
      emit(state.copyWith(
        filteredParticipants: state.allParticipants,
        searchQuery: '',
      ));
      return;
    }

    final filtered = state.allParticipants.where((p) {
      return p.name.toLowerCase().contains(query) ||
          p.registrationId.toLowerCase().contains(query) ||
          p.email.toLowerCase().contains(query) ||
          p.whatsapp.toLowerCase().contains(query) ||
          p.institution.toLowerCase().contains(query);
    }).toList();

    emit(state.copyWith(
      filteredParticipants: filtered,
      searchQuery: event.query,
    ));
  }

  void _onToggleSelect(
    ToggleSelectParticipantEvent event,
    Emitter<ParticipantState> emit,
  ) {
    final updated = Set<String>.from(state.selectedRegistrationIds);
    if (updated.contains(event.registrationId)) {
      updated.remove(event.registrationId);
    } else {
      updated.add(event.registrationId);
    }
    emit(state.copyWith(selectedRegistrationIds: updated));
  }

  void _onSelectAll(
    SelectAllParticipantsEvent event,
    Emitter<ParticipantState> emit,
  ) {
    if (event.selectAll) {
      final allIds = state.filteredParticipants.map((p) => p.registrationId).toSet();
      emit(state.copyWith(selectedRegistrationIds: allIds));
    } else {
      emit(state.copyWith(selectedRegistrationIds: const {}));
    }
  }

  void _onSelectDetail(
    SelectParticipantDetailEvent event,
    Emitter<ParticipantState> emit,
  ) {
    emit(state.copyWith(
      selectedDetailParticipant: event.participant,
      clearDetail: event.participant == null,
    ));
  }
}
