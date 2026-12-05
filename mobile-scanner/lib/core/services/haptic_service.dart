import 'package:flutter/services.dart';

class HapticService {
  /// Battery-efficient 25ms light pulse for successful scans
  static Future<void> lightPulse() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  /// No vibration for invalid/already scanned items to save battery
  static Future<void> noOp() async {}
}
