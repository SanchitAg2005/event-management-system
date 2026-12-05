import 'dart:convert';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:crypto/crypto.dart';
import '../config/config_manager.dart';

class DecodedQrPayload {
  final String registrationId;
  final String? eventId;
  final String? teamId;
  final String? name;
  final bool isDecrypted;
  final bool isValid;

  DecodedQrPayload({
    required this.registrationId,
    this.eventId,
    this.teamId,
    this.name,
    this.isDecrypted = false,
    this.isValid = true,
  });

  factory DecodedQrPayload.invalid() => DecodedQrPayload(
        registrationId: '',
        isValid: false,
      );
}

class QrDecoder {
  /// Strict decode pipeline order:
  /// 1. TQ1. Encrypted AES-256-GCM QR (from qr gen)
  /// 2. Generic AES-256 Base64 Encrypted QR
  /// 3. Plain JSON QR (e.g. {"id": "TECH26-0001", "name": "..."})
  /// 4. Plain Registration ID (e.g. TECH26-00001)
  /// 5. Invalid
  static DecodedQrPayload parseRawQr(String rawData, {String? secretKey}) {
    final trimmed = rawData.trim();
    if (trimmed.isEmpty) return DecodedQrPayload.invalid();

    final keyToUse = secretKey ?? Config.qrSecretKey;

    // 1. Pipeline Stage 1: AES-256-GCM (TQ1. format matching qr gen)
    if (trimmed.startsWith('TQ1.') || (keyToUse.isNotEmpty && trimmed.length > 24 && !trimmed.startsWith('{') && !trimmed.contains(' '))) {
      try {
        var token = trimmed;
        if (token.startsWith('TQ1.')) {
          token = token.substring(4);
        }

        // Add back Base64 padding if needed
        while (token.length % 4 != 0) {
          token += '=';
        }

        final combined = base64Url.decode(token);
        if (combined.length >= 12) {
          final ivBytes = combined.sublist(0, 12);
          final cipherBytes = combined.sublist(12);

          // Derive 32-byte key from Base64 or string
          Uint8List keyBytes;
          try {
            keyBytes = base64Decode(keyToUse);
            if (keyBytes.length != 32) {
              keyBytes = Uint8List.fromList(sha256.convert(keyBytes).bytes);
            }
          } catch (_) {
            keyBytes = Uint8List.fromList(sha256.convert(utf8.encode(keyToUse)).bytes);
          }

          final key = enc.Key(keyBytes);
          final iv = enc.IV(ivBytes);
          final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
          final decryptedStr = encrypter.decrypt(enc.Encrypted(cipherBytes), iv: iv);

          if (decryptedStr.startsWith('{') && decryptedStr.endsWith('}')) {
            final Map<String, dynamic> json = jsonDecode(decryptedStr);
            final regId = json['id'] ?? json['registrationId'] ?? json['regId'] ?? '';
            if (regId.toString().isNotEmpty) {
              return DecodedQrPayload(
                registrationId: regId.toString().toUpperCase().trim(),
                eventId: json['eventId']?.toString(),
                teamId: json['teamId']?.toString(),
                name: json['name']?.toString(),
                isDecrypted: true,
              );
            }
          } else if (decryptedStr.trim().isNotEmpty) {
            return DecodedQrPayload(
              registrationId: decryptedStr.trim().toUpperCase(),
              isDecrypted: true,
            );
          }
        }
      } catch (_) {
        // Fallback to generic CBC if GCM fails
        try {
          final keySha256 = sha256.convert(utf8.encode(keyToUse)).bytes;
          final key = enc.Key(Uint8List.fromList(keySha256));
          final iv = enc.IV(Uint8List(16));
          final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
          final decrypted = encrypter.decrypt64(trimmed, iv: iv);

          if (decrypted.startsWith('{') && decrypted.endsWith('}')) {
            final Map<String, dynamic> json = jsonDecode(decrypted);
            final regId = json['id'] ?? json['registrationId'] ?? json['regId'] ?? '';
            if (regId.toString().isNotEmpty) {
              return DecodedQrPayload(
                registrationId: regId.toString().toUpperCase().trim(),
                eventId: json['eventId']?.toString(),
                teamId: json['teamId']?.toString(),
                name: json['name']?.toString(),
                isDecrypted: true,
              );
            }
          }
        } catch (_) {}
      }
    }

    // 2. Pipeline Stage 2: JSON QR
    if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
      try {
        final Map<String, dynamic> json = jsonDecode(trimmed);
        final regId = json['id'] ?? json['registrationId'] ?? json['regId'] ?? '';
        if (regId.toString().isNotEmpty) {
          return DecodedQrPayload(
            registrationId: regId.toString().toUpperCase().trim(),
            eventId: json['eventId']?.toString(),
            teamId: json['teamId']?.toString(),
            name: json['name']?.toString(),
          );
        }
      } catch (_) {}
    }

    // 3. Pipeline Stage 3: Legacy Plain Text QR (e.g. TECH26-00001, REG-102)
    if (RegExp(r'^[A-Za-z0-9_-]{3,24}$').hasMatch(trimmed)) {
      return DecodedQrPayload(
        registrationId: trimmed.toUpperCase().trim(),
      );
    }

    // 4. Pipeline Stage 4: Invalid
    return DecodedQrPayload.invalid();
  }
}
