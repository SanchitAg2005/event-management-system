import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/sync_repository.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/api/api_exception.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

enum SyncStage {
  idle,
  checkingServer,
  uploadingAttendance,
  uploadingWinners,
  downloadingUpdates,
  completed,
  failed,
}

class SyncState {
  final bool isSyncing;
  final SyncStage stage;
  final String statusText;
  final double progress;
  final DateTime? lastSyncTime;
  final int pendingCount;
  final String? lastResultSummary;
  final String? errorMessage;
  final bool isAutoSyncEnabled;

  SyncState({
    this.isSyncing = false,
    this.stage = SyncStage.idle,
    this.statusText = 'Ready',
    this.progress = 0.0,
    this.lastSyncTime,
    this.pendingCount = 0,
    this.lastResultSummary,
    this.errorMessage,
    this.isAutoSyncEnabled = false, // Disabled by default for maximum speed & offline safety
  });

  SyncState copyWith({
    bool? isSyncing,
    SyncStage? stage,
    String? statusText,
    double? progress,
    DateTime? lastSyncTime,
    int? pendingCount,
    String? lastResultSummary,
    String? errorMessage,
    bool? isAutoSyncEnabled,
  }) {
    return SyncState(
      isSyncing: isSyncing ?? this.isSyncing,
      stage: stage ?? this.stage,
      statusText: statusText ?? this.statusText,
      progress: progress ?? this.progress,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      pendingCount: pendingCount ?? this.pendingCount,
      lastResultSummary: lastResultSummary ?? this.lastResultSummary,
      errorMessage: errorMessage,
      isAutoSyncEnabled: isAutoSyncEnabled ?? this.isAutoSyncEnabled,
    );
  }
}

class SyncController extends StateNotifier<SyncState> {
  final SyncRepository _repo;
  final AppDatabase _db;
  final Ref _ref;
  Timer? _autoSyncTimer;

  SyncController(this._repo, this._db, this._ref) : super(SyncState()) {
    refreshPendingCount();
    
    // Listen to authentication status changes to manage auto-sync lifecycle
    _ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next.status == AuthStateStatus.authenticated && state.isAutoSyncEnabled) {
        _startAutoSyncTimer();
      } else {
        _stopAutoSyncTimer();
      }
    }, fireImmediately: true);
  }

  void toggleAutoSync(bool enabled) {
    state = state.copyWith(isAutoSyncEnabled: enabled);
    if (enabled) {
      _startAutoSyncTimer();
    } else {
      _stopAutoSyncTimer();
    }
  }

  void _startAutoSyncTimer() {
    _autoSyncTimer?.cancel();
    // Non-intrusive 60-second polling only when explicitly enabled
    _autoSyncTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (state.isAutoSyncEnabled && !state.isSyncing) {
        triggerSilentSync();
      }
    });
  }

  void _stopAutoSyncTimer() {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = null;
  }

  @override
  void dispose() {
    _stopAutoSyncTimer();
    super.dispose();
  }

  Future<void> refreshPendingCount() async {
    final count = await _db.getPendingSyncCount();
    state = state.copyWith(pendingCount: count);
  }

  Future<SyncResult> triggerSync() async {
    if (state.isSyncing) {
      return SyncResult(success: false, uploadedCount: 0, downloadedCount: 0, errorMessage: 'Sync in progress');
    }

    state = state.copyWith(
      isSyncing: true,
      stage: SyncStage.checkingServer,
      statusText: 'Connecting to Supabase...',
      progress: 0.10,
      errorMessage: null,
    );

    SyncResult result;
    try {
      result = await _repo.performFullSync(
        onProgress: (p, msg) {
          state = state.copyWith(progress: p, statusText: msg);
        },
      );
    } catch (e) {
      if (e is ApiException && e.message == 'DEACTIVATED') {
        state = state.copyWith(
          isSyncing: false,
          stage: SyncStage.failed,
          statusText: 'Account Deactivated',
          errorMessage: 'Your volunteer account has been deactivated.',
        );

        // Perform forced session logout but keep local database (Deferred logout principle)
        await _ref.read(authControllerProvider.notifier).logout();

        return SyncResult(
          success: false,
          uploadedCount: 0,
          downloadedCount: 0,
          errorMessage: 'DEACTIVATED',
        );
      }

      result = SyncResult(
        success: false,
        uploadedCount: 0,
        downloadedCount: 0,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }

    final now = DateTime.now();
    final remainingPending = await _db.getPendingSyncCount();

    if (result.success) {
      state = state.copyWith(
        isSyncing: false,
        stage: SyncStage.completed,
        statusText: 'Sync Successful',
        progress: 1.0,
        lastSyncTime: now,
        pendingCount: remainingPending,
        lastResultSummary: 'Uploaded ${result.uploadedCount}, Downloaded ${result.downloadedCount}',
      );
    } else {
      state = state.copyWith(
        isSyncing: false,
        stage: SyncStage.failed,
        statusText: 'Sync Failed',
        progress: 0.0,
        lastSyncTime: state.lastSyncTime,
        pendingCount: remainingPending,
        errorMessage: result.errorMessage ?? 'Sync Failed • Retry Later',
      );
    }

    return result;
  }

  Future<SyncResult> triggerForceFetch() async {
    if (state.isSyncing) {
      return SyncResult(success: false, uploadedCount: 0, downloadedCount: 0, errorMessage: 'Sync in progress');
    }

    state = state.copyWith(
      isSyncing: true,
      stage: SyncStage.checkingServer,
      statusText: 'Force Fetching Database...',
      errorMessage: null,
    );

    await Future.delayed(const Duration(milliseconds: 150));
    state = state.copyWith(stage: SyncStage.downloadingUpdates, statusText: 'Downloading all data...');

    SyncResult result;
    try {
      await _repo.clearSyncCheckpoint();
      result = await _repo.performFullSync();
    } catch (e) {
      result = SyncResult(
        success: false,
        uploadedCount: 0,
        downloadedCount: 0,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }

    final now = DateTime.now();
    final remainingPending = await _db.getPendingSyncCount();

    if (result.success) {
      state = state.copyWith(
        isSyncing: false,
        stage: SyncStage.completed,
        statusText: 'Full Fetch Successful',
        lastSyncTime: now,
        pendingCount: remainingPending,
        lastResultSummary: 'Downloaded ${result.downloadedCount} records',
      );
    } else {
      state = state.copyWith(
        isSyncing: false,
        stage: SyncStage.failed,
        statusText: 'Fetch Failed',
        lastSyncTime: state.lastSyncTime,
        pendingCount: remainingPending,
        errorMessage: result.errorMessage ?? 'Fetch Failed • Retry Later',
      );
    }

    return result;
  }

  Future<void> triggerSilentSync() async {
    if (state.isSyncing) return;

    state = state.copyWith(
      isSyncing: true,
      stage: SyncStage.checkingServer,
      statusText: 'Auto-syncing...',
      errorMessage: null,
    );

    try {
      final result = await _repo.performFullSync();
      final remainingPending = await _db.getPendingSyncCount();

      if (result.success) {
        state = state.copyWith(
          isSyncing: false,
          stage: SyncStage.completed,
          statusText: 'Sync Successful',
          lastSyncTime: DateTime.now(),
          pendingCount: remainingPending,
          lastResultSummary: 'Auto: Uploaded ${result.uploadedCount}, Downloaded ${result.downloadedCount}',
        );
      } else {
        state = state.copyWith(
          isSyncing: false,
          stage: SyncStage.failed,
          statusText: 'Auto-sync Failed',
          pendingCount: remainingPending,
        );
      }
    } catch (_) {
      final remainingPending = await _db.getPendingSyncCount();
      state = state.copyWith(
        isSyncing: false,
        stage: SyncStage.failed,
        statusText: 'Auto-sync Failed',
        pendingCount: remainingPending,
      );
    }
  }
}

final syncRepositoryProvider = Provider<SyncRepository>((ref) {
  return SyncRepository(db: ref.watch(databaseProvider));
});

final syncControllerProvider = StateNotifierProvider<SyncController, SyncState>((ref) {
  return SyncController(
    ref.watch(syncRepositoryProvider),
    ref.watch(databaseProvider),
    ref,
  );
});
