import 'package:flutter_test/flutter_test.dart';
import 'package:technika_volunteer_app/core/config/app_config_models.dart';
import 'package:technika_volunteer_app/core/config/config_manager.dart';

void main() {
  group('Configuration Models Validation Tests', () {
    test('ApiSettings validates valid and invalid URLs', () {
      final valid = ApiSettings.fromJson({
        'supabaseUrl': 'https://api.technika.in',
        'connectTimeoutMs': 8000,
        'receiveTimeoutMs': 12000,
        'retryCount': 3,
      });
      expect(valid.supabaseUrl, 'https://api.technika.in');
      expect(valid.connectTimeoutMs, 8000);

      expect(
        () => ApiSettings.fromJson({'supabaseUrl': 'invalid-url'}),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => ApiSettings.fromJson({'supabaseUrl': 'http://localhost:4000', 'connectTimeoutMs': -1}),
        throwsA(isA<FormatException>()),
      );
    });

    test('UiSettings validates non-negative cooldowns', () {
      final ui = UiSettings.fromJson({
        'scannerCooldownMs': 1500,
        'snackbarDurationMs': 1000,
      });
      expect(ui.scannerCooldownMs, 1500);

      expect(
        () => UiSettings.fromJson({'scannerCooldownMs': -100}),
        throwsA(isA<FormatException>()),
      );
    });

    test('ConfigManager exports masked secrets', () {
      final masked = ConfigManager().exportMaskedConfig();
      expect(masked['security']['qrSecretKey'], '[REDACTED_SECRET]');
      expect(masked['api']['supabaseAnonKey'], '[REDACTED_SECRET]');
    });
  });
}
