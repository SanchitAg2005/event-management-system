import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/auth_repository.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/database/app_database.dart';

enum AuthStateStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStateStatus status;
  final String? volunteerId;
  final String? volunteerName;
  final String? assignedEventId;
  final String role;
  final String? errorMessage;
  // Progress feedback during login data download
  final double loadingProgress;
  final String loadingMessage;

  AuthState({
    required this.status,
    this.volunteerId,
    this.volunteerName,
    this.assignedEventId,
    this.role = 'VOLUNTEER',
    this.errorMessage,
    this.loadingProgress = 0.0,
    this.loadingMessage = '',
  });

  factory AuthState.initial() => AuthState(status: AuthStateStatus.initial);

  bool get isAdmin => role == 'ADMIN';

  AuthState copyWith({
    AuthStateStatus? status,
    String? volunteerId,
    String? volunteerName,
    String? assignedEventId,
    String? role,
    String? errorMessage,
    double? loadingProgress,
    String? loadingMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      volunteerId: volunteerId ?? this.volunteerId,
      volunteerName: volunteerName ?? this.volunteerName,
      assignedEventId: assignedEventId ?? this.assignedEventId,
      role: role ?? this.role,
      errorMessage: errorMessage,
      loadingProgress: loadingProgress ?? this.loadingProgress,
      loadingMessage: loadingMessage ?? this.loadingMessage,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repo;
  final SecureStorageService _storage;
  final AppDatabase _db;

  AuthController(this._repo, this._storage, this._db) : super(AuthState.initial()) {
    checkExistingSession();
  }

  Future<void> checkExistingSession() async {
    final hasSession = await _storage.hasValidSession();
    if (hasSession) {
      final volId = await _storage.getVolunteerId();
      final volName = await _storage.getVolunteerName();
      final eventId = await _storage.getAssignedEventId();
      final role = await _storage.getUserRole();
      state = state.copyWith(
        status: AuthStateStatus.authenticated,
        loadingProgress: 1.0,
        loadingMessage: 'Ready!',
        volunteerId: volId,
        volunteerName: volName,
        assignedEventId: eventId,
        role: role,
      );
    } else {
      state = state.copyWith(status: AuthStateStatus.unauthenticated);
    }
  }

  Future<bool> login(String volunteerId, String password) async {
    state = state.copyWith(
      status: AuthStateStatus.loading,
      errorMessage: null,
      loadingProgress: 0.05,
      loadingMessage: 'Verifying credentials…',
    );
    try {
      final data = await _repo.login(
        volunteerId: volunteerId,
        password: password,
        onProgress: (double p, String msg) {
          state = state.copyWith(loadingProgress: p, loadingMessage: msg);
        },
      );
      final vol = data['volunteer'] as Map<String, dynamic>;
      final role = vol['role'] as String? ?? 'VOLUNTEER';
      final cleanId = vol['volunteerId'] as String;
      final name = vol['name'] as String;
      final assignedEventId = vol['assignedEventId'] as String;

      await _storage.saveSession(
        token: data['token'] ?? '',
        volunteerId: cleanId,
        name: name,
        assignedEventId: assignedEventId,
        role: role,
      );

      state = state.copyWith(
        status: AuthStateStatus.authenticated,
        loadingProgress: 1.0,
        loadingMessage: 'Ready!',
        volunteerId: cleanId,
        volunteerName: name,
        assignedEventId: assignedEventId,
        role: role,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStateStatus.error,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> logout() async {
    // Check if there are pending sync records locally
    final pendingCount = await _db.getPendingSyncCount();
    if (pendingCount > 0) {
      state = state.copyWith(
        status: AuthStateStatus.authenticated,
        loadingProgress: 1.0,
        loadingMessage: 'Ready!',
        errorMessage: 'Cannot logout: $pendingCount pending offline records remain. Sync data first.',
      );
      return false;
    }

    await _repo.logout();
    state = AuthState.initial().copyWith(status: AuthStateStatus.unauthenticated);
    return true;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(db: ref.watch(databaseProvider));
});

final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    ref.watch(authRepositoryProvider),
    ref.watch(secureStorageServiceProvider),
    ref.watch(databaseProvider),
  );
});
