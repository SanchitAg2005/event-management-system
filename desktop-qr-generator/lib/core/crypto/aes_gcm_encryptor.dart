import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import '../config/config_manager.dart';
import '../logging/app_logger.dart';

/// Minimal QR Payload Model
class QrPayload {
  final String id;
  final String name;

  const QrPayload({
    required this.id,
    required this.name,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };

  factory QrPayload.fromJson(Map<String, dynamic> json) {
    return QrPayload(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory QrPayload.fromJsonString(String jsonStr) {
    return QrPayload.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
  }
}

/// AES-256-GCM Encryptor & Decryptor
class AesGcmEncryptor {
  final ConfigManager _configManager;

  AesGcmEncryptor({ConfigManager? configManager})
      : _configManager = configManager ?? ConfigManager();

  /// Encrypts QR Payload into Base64 URL-safe ciphertext (Format: TQ1.<Base64(IV + CipherText + Tag)>)
  String encryptPayload(QrPayload payload) {
    try {
      final jsonStr = payload.toJsonString();
      final keyBase64 = _configManager.encryptionConfig.secretKeyBase64;
      
      // Ensure 32-byte key
      Uint8List keyBytes;
      try {
        keyBytes = base64Decode(keyBase64);
        if (keyBytes.length != 32) {
          // Derive SHA-256 32-byte key if raw length is not 32
          keyBytes = Uint8List.fromList(sha256.convert(keyBytes).bytes);
        }
      } catch (_) {
        keyBytes = Uint8List.fromList(sha256.convert(utf8.encode(keyBase64)).bytes);
      }

      final key = enc.Key(keyBytes);

      // Generate 12-byte secure random IV
      final random = Random.secure();
      final ivBytes = Uint8List(12);
      for (int i = 0; i < 12; i++) {
        ivBytes[i] = random.nextInt(256);
      }
      final iv = enc.IV(ivBytes);

      final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
      final encrypted = encrypter.encrypt(jsonStr, iv: iv);

      // Combine IV (12 bytes) + CipherText (includes 16-byte auth tag)
      final combined = Uint8List(iv.bytes.length + encrypted.bytes.length);
      combined.setRange(0, iv.bytes.length, iv.bytes);
      combined.setRange(iv.bytes.length, combined.length, encrypted.bytes);

      final encoded = base64UrlEncode(combined).replaceAll('=', '');
      return 'TQ1.$encoded';
    } catch (e, stack) {
      AppLogger.error('Encryption failed for ID: ${payload.id}', e, stack);
      rethrow;
    }
  }

  /// Decrypts QR Ciphertext back to QrPayload
  QrPayload decryptPayload(String token) {
    try {
      var rawToken = token.trim();
      if (rawToken.startsWith('TQ1.')) {
        rawToken = rawToken.substring(4);
      }

      // Add back Base64 padding if needed
      while (rawToken.length % 4 != 0) {
        rawToken += '=';
      }

      final combined = base64Url.decode(rawToken);
      if (combined.length < 12) {
        throw const FormatException('Invalid token: payload too short for IV extraction');
      }

      final ivBytes = combined.sublist(0, 12);
      final cipherBytes = combined.sublist(12);

      final keyBase64 = _configManager.encryptionConfig.secretKeyBase64;
      Uint8List keyBytes;
      try {
        keyBytes = base64Decode(keyBase64);
        if (keyBytes.length != 32) {
          keyBytes = Uint8List.fromList(sha256.convert(keyBytes).bytes);
        }
      } catch (_) {
        keyBytes = Uint8List.fromList(sha256.convert(utf8.encode(keyBase64)).bytes);
      }

      final key = enc.Key(keyBytes);
      final iv = enc.IV(ivBytes);

      final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
      final decryptedStr = encrypter.decrypt(enc.Encrypted(cipherBytes), iv: iv);

      return QrPayload.fromJsonString(decryptedStr);
    } catch (e, stack) {
      AppLogger.error('Decryption failed for token', e, stack);
      rethrow;
    }
  }
}
