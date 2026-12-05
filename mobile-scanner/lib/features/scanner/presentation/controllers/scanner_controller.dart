import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:technika_volunteer_app/features/attendance/data/attendance_repository.dart';
import 'package:technika_volunteer_app/core/database/app_database.dart';

class ScannerState {
  final bool isContinuousMode;
  final bool isProcessing;
  final double zoomScale;
  final bool isFrontCamera;
  final AttendanceScanResult? lastScanResult;

  ScannerState({
    this.isContinuousMode = true,
    this.isProcessing = false,
    this.zoomScale = 0.0,
    this.isFrontCamera = false,
    this.lastScanResult,
  });

  ScannerState copyWith({
    bool? isContinuousMode,
    bool? isProcessing,
    double? zoomScale,
    bool? isFrontCamera,
    AttendanceScanResult? lastScanResult,
  }) {
    return ScannerState(
      isContinuousMode: isContinuousMode ?? this.isContinuousMode,
      isProcessing: isProcessing ?? this.isProcessing,
      zoomScale: zoomScale ?? this.zoomScale,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
      lastScanResult: lastScanResult,
    );
  }
}

class ScannerController extends StateNotifier<ScannerState> {
  final AttendanceRepository _repo;
  String? _lastScannedCode;
  DateTime? _lastScannedTime;

  ScannerController(this._repo) : super(ScannerState());

  void toggleContinuousMode(bool enabled) {
    state = state.copyWith(isContinuousMode: enabled);
  }

  void setZoom(double scale) {
    state = state.copyWith(zoomScale: scale);
  }

  void setCameraDirection(bool isFront) {
    state = state.copyWith(isFrontCamera: isFront);
  }

  Future<AttendanceScanResult?> handleQrDetected(String rawCode) async {
    if (state.isProcessing) return null;

    final now = DateTime.now();
    final cleanCode = rawCode.trim().toUpperCase();

    // 1.5-Second Duplicate Cooldown Filter
    if (_lastScannedCode == cleanCode && _lastScannedTime != null) {
      if (now.difference(_lastScannedTime!).inMilliseconds < 1500) {
        return null; // Ignore identical QR code within 1.5s
      }
    }

    _lastScannedCode = cleanCode;
    _lastScannedTime = now;
    state = state.copyWith(isProcessing: true);

    try {
      final result = await _repo.processQrScan(rawCode);
      state = state.copyWith(lastScanResult: result);
      return result;
    } finally {
      state = state.copyWith(isProcessing: false);
    }
  }

  void resetLastScan() {
    _lastScannedCode = null;
    _lastScannedTime = null;
    state = state.copyWith(lastScanResult: null, isProcessing: false);
  }
}

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(db: ref.watch(databaseProvider));
});

final scannerControllerProvider = StateNotifierProvider<ScannerController, ScannerState>((ref) {
  return ScannerController(ref.watch(attendanceRepositoryProvider));
});

final activeTabProvider = StateProvider<int>((ref) => 0);

