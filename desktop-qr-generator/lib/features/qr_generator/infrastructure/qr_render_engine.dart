import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:qr/qr.dart' as qr_lib;
import 'package:qr_management_software/core/config/config_manager.dart';
import 'package:qr_management_software/core/config/config_models.dart';
import 'package:qr_management_software/core/crypto/aes_gcm_encryptor.dart';

class QrRenderEngine {
  final ConfigManager _configManager;
  final AesGcmEncryptor _encryptor;

  QrRenderEngine({
    ConfigManager? configManager,
    AesGcmEncryptor? encryptor,
  })  : _configManager = configManager ?? ConfigManager(),
        _encryptor = encryptor ?? AesGcmEncryptor();

  /// Generates the minimal encrypted payload and renders a branded QR Code as a PNG Byte Array.
  Future<Uint8List> generateQrImageBytes({
    required String registrationId,
    required String participantName,
    BrandingConfig? customBranding,
  }) async {
    final branding = customBranding ?? _configManager.brandingConfig;

    // 1. Generate Encrypted Minimal Token
    final payload = QrPayload(id: registrationId, name: participantName);
    final encryptedToken = _encryptor.encryptPayload(payload);

    // 2. Generate QR Matrix with Error Correction Level H
    final qrCode = qr_lib.QrCode.fromData(
      data: encryptedToken,
      errorCorrectLevel: qr_lib.QrErrorCorrectLevel.H,
    );
    final qrImage = qr_lib.QrImage(qrCode);

    final moduleCount = qrImage.moduleCount;
    const canvasSize = 512;
    const padding = 32;
    const activeSize = canvasSize - (padding * 2);
    final moduleSize = activeSize / moduleCount;

    // Colors
    final fgColor = _hexToImgColor(branding.qrForegroundColorHex);
    final bgColor = branding.transparentBackground
        ? img.ColorRgba8(0, 0, 0, 0)
        : _hexToImgColor(branding.qrBackgroundColorHex);

    // 3. Create canvas
    final canvas = img.Image(width: canvasSize, height: canvasSize, numChannels: 4);
    if (!branding.transparentBackground) {
      canvas.clear(bgColor);
    }

    // Logo Safe Zone bounds (Center 20% area)
    const centerCutoutRadius = canvasSize * 0.13;
    const centerPoint = canvasSize / 2;

    // 4. Render Data Modules & Finder Patterns
    for (int r = 0; r < moduleCount; r++) {
      for (int c = 0; c < moduleCount; c++) {
        final isDark = qrImage.isDark(r, c);
        if (!isDark) continue;

        final x = (padding + (c * moduleSize)).toInt();
        final y = (padding + (r * moduleSize)).toInt();
        final mSize = moduleSize.toInt();

        // Check if inside center safe zone
        final moduleCenterX = x + (mSize / 2);
        final moduleCenterY = y + (mSize / 2);
        final distFromCenter = _distance(moduleCenterX, moduleCenterY, centerPoint, centerPoint);

        if (distFromCenter < centerCutoutRadius) {
          continue; // Leave cutout clear for branding logo
        }

        final isFinder = _isFinderPatternModule(r, c, moduleCount);

        if (isFinder) {
          _drawFinderModule(canvas, x, y, mSize, fgColor, branding.finderPatternStyle);
        } else {
          _drawDataModule(canvas, x, y, mSize, fgColor, branding.qrModuleShape);
        }
      }
    }

    // 5. Draw Central Branding Logo if available
    final logoPath = branding.centerLogoPath;
    if (logoPath.isNotEmpty) {
      try {
        Uint8List? logoBytes;
        if (File(logoPath).existsSync()) {
          logoBytes = await File(logoPath).readAsBytes();
        } else {
          final relativeFile = File(p.join(Directory.current.path, logoPath));
          if (relativeFile.existsSync()) {
            logoBytes = await relativeFile.readAsBytes();
          } else {
            try {
              final byteData = await rootBundle.load(logoPath);
              logoBytes = byteData.buffer.asUint8List();
            } catch (_) {}
          }
        }

        if (logoBytes != null) {
          final decodedLogo = img.decodeImage(logoBytes);
          if (decodedLogo != null) {
            final logoTargetSize = (canvasSize * branding.centerLogoScale).toInt();
            final resizedLogo = img.copyResize(
              decodedLogo,
              width: logoTargetSize,
              height: logoTargetSize,
              interpolation: img.Interpolation.cubic,
            );

            final logoX = ((canvasSize - logoTargetSize) / 2).toInt();
            final logoY = ((canvasSize - logoTargetSize) / 2).toInt();

            // Circular backdrop for logo
            final bgCircleRadius = (logoTargetSize / 2 * 1.1).toInt();
            img.fillCircle(
              canvas,
              x: (canvasSize / 2).toInt(),
              y: (canvasSize / 2).toInt(),
              radius: bgCircleRadius,
              color: img.ColorRgba8(255, 255, 255, 255),
            );

            img.compositeImage(canvas, resizedLogo, dstX: logoX, dstY: logoY);
          }
        }
      } catch (_) {
        // Fallback gracefully without logo on read error
      }
    }

    return Uint8List.fromList(img.encodePng(canvas));
  }

  bool _isFinderPatternModule(int r, int c, int moduleCount) {
    // Top-left
    if (r < 7 && c < 7) return true;
    // Top-right
    if (r < 7 && c >= moduleCount - 7) return true;
    // Bottom-left
    if (r >= moduleCount - 7 && c < 7) return true;
    return false;
  }

  void _drawDataModule(img.Image canvas, int x, int y, int size, img.ColorRgba8 color, String shape) {
    final half = size ~/ 2;
    if (shape == 'circle') {
      img.fillCircle(canvas, x: x + half, y: y + half, radius: half, color: color);
    } else if (shape == 'rounded') {
      img.fillCircle(canvas, x: x + half, y: y + half, radius: half, color: color);
      img.fillRect(canvas, x1: x + (half ~/ 2), y1: y + (half ~/ 2), x2: x + size - (half ~/ 2), y2: y + size - (half ~/ 2), color: color);
    } else {
      img.fillRect(canvas, x1: x, y1: y, x2: x + size, y2: y + size, color: color);
    }
  }

  void _drawFinderModule(img.Image canvas, int x, int y, int size, img.ColorRgba8 color, String style) {
    final half = size ~/ 2;
    if (style == 'circle') {
      img.fillCircle(canvas, x: x + half, y: y + half, radius: half, color: color);
    } else if (style == 'rounded') {
      img.fillCircle(canvas, x: x + half, y: y + half, radius: half, color: color);
      img.fillRect(canvas, x1: x + 1, y1: y + 1, x2: x + size - 1, y2: y + size - 1, color: color);
    } else {
      img.fillRect(canvas, x1: x, y1: y, x2: x + size, y2: y + size, color: color);
    }
  }

  double _distance(num x1, num y1, num x2, num y2) {
    final dx = x1 - x2;
    final dy = y1 - y2;
    return (dx * dx + dy * dy).abs().toDouble();
  }

  img.ColorRgba8 _hexToImgColor(String hex) {
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      final r = int.parse(clean.substring(0, 2), radix: 16);
      final g = int.parse(clean.substring(2, 4), radix: 16);
      final b = int.parse(clean.substring(4, 6), radix: 16);
      return img.ColorRgba8(r, g, b, 255);
    }
    return img.ColorRgba8(0, 0, 0, 255);
  }
}
