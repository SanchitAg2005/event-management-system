import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

void main() {
  group('Collision-Resistant Offline Walk-In Registration ID Tests', () {
    String generateSpotId({required String deviceId}) {
      final cleanDev = deviceId.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
      final devPrefix = cleanDev.length >= 4 ? cleanDev.substring(0, 4) : cleanDev.padRight(4, 'X');
      final uniqueUuid = const Uuid().v4().replaceAll('-', '').substring(0, 12).toUpperCase();
      return 'SPOT-$devPrefix-$uniqueUuid';
    }

    test('Generates IDs with SPOT prefix and expected structure', () {
      final id = generateSpotId(deviceId: 'android-uuid-1234');
      expect(id.startsWith('SPOT-'), isTrue);
      final parts = id.split('-');
      expect(parts.length, 3);
      expect(parts[0], 'SPOT');
      expect(parts[1].length, 4);
      expect(parts[2].length, 12);
    });

    test('Zero collisions across 10,000 rapid iterations on same device', () {
      const iterations = 10000;
      final Set<String> generatedIds = {};

      for (int i = 0; i < iterations; i++) {
        final id = generateSpotId(deviceId: 'dev-counter-alpha');
        expect(generatedIds.contains(id), isFalse, reason: 'Collision detected on iteration $i: $id');
        generatedIds.add(id);
      }

      expect(generatedIds.length, iterations);
    });

    test('Zero collisions across 5 different simulated devices generating 2,000 IDs each', () {
      final simulatedDevices = ['DEV_GATE_A', 'DEV_GATE_B', 'DEV_COUNTER_1', 'DEV_COUNTER_2', 'DEV_ADMIN_HOTSPOT'];
      final Set<String> allIds = {};
      int totalGenerated = 0;

      for (final dev in simulatedDevices) {
        for (int i = 0; i < 2000; i++) {
          final id = generateSpotId(deviceId: dev);
          expect(allIds.contains(id), isFalse, reason: 'Cross-device collision for device $dev: $id');
          allIds.add(id);
          totalGenerated++;
        }
      }

      expect(allIds.length, totalGenerated);
      expect(totalGenerated, 10000);
    });

    test('Sanitizes non-alphanumeric device IDs cleanly without crashing', () {
      final idSpecial = generateSpotId(deviceId: '!!@@##\$\$');
      expect(idSpecial.startsWith('SPOT-XXXX-'), isTrue);

      final idShort = generateSpotId(deviceId: 'A1');
      expect(idShort.startsWith('SPOT-A1XX-'), isTrue);
    });
  });
}

