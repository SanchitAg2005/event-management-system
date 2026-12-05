import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path/path.dart' as p;
import 'package:qr_management_software/core/config/config_manager.dart';
import 'package:qr_management_software/core/logging/app_logger.dart';
import 'package:qr_management_software/features/participants/domain/entities/participant.dart';

class BadgePrinter {
  final ConfigManager _configManager;

  BadgePrinter({ConfigManager? configManager})
      : _configManager = configManager ?? ConfigManager();

  Future<void> printBadges(List<Participant> participants) async {
    final branding = _configManager.brandingConfig;
    final outDir = _configManager.appConfig.outputDirectory;

    final doc = pw.Document();

    for (final participant in participants) {
      final qrFilePath = p.join(outDir, '${participant.registrationId}.png');
      pw.MemoryImage? qrImage;

      if (File(qrFilePath).existsSync()) {
        final bytes = await File(qrFilePath).readAsBytes();
        qrImage = pw.MemoryImage(bytes);
      }

      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a6,
          margin: const pw.EdgeInsets.all(20),
          build: (pw.Context context) {
            return pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.indigo900, width: 2),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
              ),
              padding: const pw.EdgeInsets.all(16),
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  // Event Header
                  pw.Column(
                    children: [
                      pw.Text(
                        branding.eventName,
                        style: const pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.indigo800,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'OFFICIAL ENTRY PASS',
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),

                  // QR Code
                  if (qrImage != null)
                    pw.SizedBox(
                      width: 140,
                      height: 140,
                      child: pw.Image(qrImage),
                    )
                  else
                    pw.Container(
                      width: 140,
                      height: 140,
                      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400)),
                      child: pw.Center(child: pw.Text('QR Pending')),
                    ),

                  // Participant Details
                  pw.Column(
                    children: [
                      pw.Text(
                        participant.name,
                        style: const pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                        textAlign: pw.TextAlign.center,
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        participant.registrationId,
                        style: const pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.indigo700,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        participant.institution,
                        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
                        textAlign: pw.TextAlign.center,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    try {
      AppLogger.info('Sending ${participants.length} badges to Windows print spooler...');
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => doc.save(),
        name: '${branding.eventName}_Badges.pdf',
      );
    } catch (e, stack) {
      AppLogger.error('Printing failed', e, stack);
      rethrow;
    }
  }
}
