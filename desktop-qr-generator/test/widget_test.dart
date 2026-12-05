import 'package:flutter_test/flutter_test.dart';
import 'package:qr_management_software/core/config/config_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Config Manager initial values verification', () {
    final configManager = ConfigManager();
    expect(configManager.brandingConfig.eventName, isNotEmpty);
    expect(configManager.encryptionConfig.cipherAlgorithm, equals('AES-256-GCM'));
  });
}
