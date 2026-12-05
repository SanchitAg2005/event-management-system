import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_test/flutter_test.dart';
import 'package:technika_volunteer_app/core/utils/qr_decoder.dart';

void main() {
  const secretKeyBase64 = 'k8vE9Y0aP3Z1xL5mQ8uR4tW7yB2cN6jK1vX0zP9qM3w=';

  String generateQrGenToken(String id, String name) {
    final jsonStr = jsonEncode({'id': id, 'name': name});
    final keyBytes = base64Decode(secretKeyBase64);
    final key = enc.Key(keyBytes);

    final random = Random(42);
    final ivBytes = Uint8List(12);
    for (int i = 0; i < 12; i++) {
      ivBytes[i] = random.nextInt(256);
    }
    final iv = enc.IV(ivBytes);

    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
    final encrypted = encrypter.encrypt(jsonStr, iv: iv);

    final combined = Uint8List(iv.bytes.length + encrypted.bytes.length);
    combined.setRange(0, iv.bytes.length, iv.bytes);
    combined.setRange(iv.bytes.length, combined.length, encrypted.bytes);

    final encoded = base64UrlEncode(combined).replaceAll('=', '');
    return 'TQ1.$encoded';
  }

  group('QR Decoder Strict Pipeline Tests', () {
    test('Stage 1: AES-256-GCM TQ1 QR from qr gen decrypts correctly', () {
      final token = generateQrGenToken('TECH26-99999', 'Sanchit Agarwal');
      final result = QrDecoder.parseRawQr(token, secretKey: secretKeyBase64);

      expect(result.isValid, true);
      expect(result.isDecrypted, true);
      expect(result.registrationId, 'TECH26-99999');
      expect(result.name, 'Sanchit Agarwal');
    });

    test('Stage 3: Plain legacy registration ID', () {
      final result = QrDecoder.parseRawQr('TECH26-00001');
      expect(result.registrationId, 'TECH26-00001');
      expect(result.isDecrypted, false);
      expect(result.isValid, true);
    });

    test('Stage 2: JSON payload', () {
      const jsonStr = '{"registrationId":"TECH26-00123","eventId":"EVT-CODING","teamId":"TEAM-01"}';
      final result = QrDecoder.parseRawQr(jsonStr);
      expect(result.registrationId, 'TECH26-00123');
      expect(result.eventId, 'EVT-CODING');
      expect(result.teamId, 'TEAM-01');
      expect(result.isValid, true);
    });

    test('Stage 4: Invalid empty or garbage QR', () {
      final result = QrDecoder.parseRawQr('   ');
      expect(result.isValid, false);
    });

    test('Trims whitespace and converts to uppercase', () {
      final result = QrDecoder.parseRawQr('   tech26-00042   ');
      expect(result.registrationId, 'TECH26-00042');
      expect(result.isValid, true);
    });
  });
}
