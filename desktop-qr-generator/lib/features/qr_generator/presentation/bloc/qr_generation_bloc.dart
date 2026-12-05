import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_management_software/features/participants/domain/entities/participant.dart';
import 'package:qr_management_software/features/qr_generator/domain/entities/qr_generation_result.dart';
import 'package:qr_management_software/features/qr_generator/infrastructure/isolate_qr_worker.dart';

// EVENTS
abstract class QrGenerationEvent {
  const QrGenerationEvent();
}

class StartBulkGenerationEvent extends QrGenerationEvent {
  final List<Participant> participants;
  final GenerationMode mode;

  const StartBulkGenerationEvent({
    required this.participants,
    required this.mode,
  });
}

class ProgressUpdatedEvent extends QrGenerationEvent {
  final QrProgressUpdate update;

  const ProgressUpdatedEvent(this.update);
}

class GenerationCompletedEvent extends QrGenerationEvent {
  final QrBatchSummary summary;

  const GenerationCompletedEvent(this.summary);
}

class CancelBulkGenerationEvent extends QrGenerationEvent {}

// STATES
enum QrGenerationStatus { initial, running, completed, cancelled, failure }

class QrGenerationState {
  final QrGenerationStatus status;
  final QrProgressUpdate? progress;
  final QrBatchSummary? summary;
  final String? errorMessage;

  const QrGenerationState({
    this.status = QrGenerationStatus.initial,
    this.progress,
    this.summary,
    this.errorMessage,
  });

  QrGenerationState copyWith({
    QrGenerationStatus? status,
    QrProgressUpdate? progress,
    QrBatchSummary? summary,
    String? errorMessage,
  }) {
    return QrGenerationState(
      status: status ?? this.status,
      progress: progress ?? this.progress,
      summary: summary ?? this.summary,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// BLOC
class QrGenerationBloc extends Bloc<QrGenerationEvent, QrGenerationState> {
  final IsolateQrWorker _worker;
  StreamSubscription<QrProgressUpdate>? _progressSubscription;

  QrGenerationBloc({IsolateQrWorker? worker})
      : _worker = worker ?? IsolateQrWorker(),
        super(const QrGenerationState()) {
    on<StartBulkGenerationEvent>(_onStartBulkGeneration);
    on<ProgressUpdatedEvent>(_onProgressUpdated);
    on<GenerationCompletedEvent>(_onGenerationCompleted);
    on<CancelBulkGenerationEvent>(_onCancelBulkGeneration);
  }

  Future<void> _onStartBulkGeneration(
    StartBulkGenerationEvent event,
    Emitter<QrGenerationState> emit,
  ) async {
    emit(state.copyWith(
      status: QrGenerationStatus.running,
      progress: QrProgressUpdate(
        completedCount: 0,
        totalCount: event.participants.length,
        percentage: 0.0,
        currentParticipantName: '',
        currentRegistrationId: '',
        generatedCount: 0,
        skippedCount: 0,
        failedCount: 0,
      ),
    ));

    await _progressSubscription?.cancel();
    _progressSubscription = _worker.progressStream.listen((update) {
      add(ProgressUpdatedEvent(update));
    });

    try {
      final summary = await _worker.generateBatch(
        participants: event.participants,
        mode: event.mode,
      );
      add(GenerationCompletedEvent(summary));
    } catch (e) {
      emit(state.copyWith(
        status: QrGenerationStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onProgressUpdated(
    ProgressUpdatedEvent event,
    Emitter<QrGenerationState> emit,
  ) {
    emit(state.copyWith(
      status: QrGenerationStatus.running,
      progress: event.update,
    ));
  }

  void _onGenerationCompleted(
    GenerationCompletedEvent event,
    Emitter<QrGenerationState> emit,
  ) {
    emit(state.copyWith(
      status: QrGenerationStatus.completed,
      summary: event.summary,
    ));
  }

  void _onCancelBulkGeneration(
    CancelBulkGenerationEvent event,
    Emitter<QrGenerationState> emit,
  ) {
    _worker.cancel();
    emit(state.copyWith(status: QrGenerationStatus.cancelled));
  }

  @override
  Future<void> close() {
    _progressSubscription?.cancel();
    return super.close();
  }
}
