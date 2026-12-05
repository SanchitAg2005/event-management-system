import 'package:flutter_test/flutter_test.dart';
import 'package:qr_management_software/core/config/config_manager.dart';
import 'package:qr_management_software/core/crypto/aes_gcm_encryptor.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AES-256-GCM Crypto Tests', () {
    test('Encrypt and decrypt round-trip minimal payload', () {
      final configManager = ConfigManager();
      final encryptor = AesGcmEncryptor(configManager: configManager);

      const samplePayload = QrPayload(
        id: 'TECH26-00001',
        name: 'Event Organizer',
      );

      final encryptedToken = encryptor.encryptPayload(samplePayload);
      expect(encryptedToken.startsWith('TQ1.'), isTrue);

      final decryptedPayload = encryptor.decryptPayload(encryptedToken);
      expect(decryptedPayload.id, equals('TECH26-00001'));
      expect(decryptedPayload.name, equals('Event Organizer'));
    });
  });
}
