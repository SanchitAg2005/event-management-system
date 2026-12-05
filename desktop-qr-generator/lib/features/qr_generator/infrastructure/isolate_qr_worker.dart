import 'dart:async';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:qr_management_software/core/config/config_manager.dart';
import 'package:qr_management_software/core/logging/app_logger.dart';
import 'package:qr_management_software/features/participants/domain/entities/participant.dart';
import 'package:qr_management_software/features/qr_generator/domain/entities/qr_generation_result.dart';
import 'package:qr_management_software/features/qr_generator/infrastructure/qr_render_engine.dart';

enum GenerationMode {
  selected,
  pending,
  regenerateExisting,
  all,
}

class IsolateQrWorker {
  final _progressController = StreamController<QrProgressUpdate>.broadcast();
  Stream<QrProgressUpdate> get progressStream => _progressController.stream;

  bool _isCancelled = false;

  void cancel() {
    _isCancelled = true;
  }

  Future<File> generateSingleQr(Participant participant) async {
    final configManager = ConfigManager();
    final outDir = configManager.appConfig.outputDirectory;
    final dir = Directory(outDir);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }

    final engine = QrRenderEngine(configManager: configManager);
    final bytes = await engine.generateQrImageBytes(
      registrationId: participant.registrationId,
      participantName: participant.name,
    );

    final targetFile = File(p.join(outDir, '${participant.registrationId}.png'));
    await targetFile.writeAsBytes(bytes, flush: true);
    AppLogger.info('Generated QR for ${participant.registrationId} -> ${targetFile.path}');
    return targetFile;
  }

  Future<QrBatchSummary> generateBatch({
    required List<Participant> participants,
    required GenerationMode mode,
  }) async {
    _isCancelled = false;
    final stopwatch = Stopwatch()..start();
    final configManager = ConfigManager();
    final outDir = configManager.appConfig.outputDirectory;

    final dir = Directory(outDir);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }

    final engine = QrRenderEngine(configManager: configManager);

    int generatedCount = 0;
    int skippedCount = 0;
    int failedCount = 0;
    final List<QrFailureDetail> failures = [];

    final total = participants.length;

    for (int i = 0; i < total; i++) {
      if (_isCancelled) {
        AppLogger.warn('Bulk QR generation cancelled by user.');
        break;
      }

      final pItem = participants[i];
      final targetPath = p.join(outDir, '${pItem.registrationId}.png');
      final fileExists = File(targetPath).existsSync();

      // Filter check based on Mode
      if (mode == GenerationMode.pending && fileExists) {
        skippedCount++;
        _emitProgress(i + 1, total, pItem, generatedCount, skippedCount, failedCount, stopwatch);
        continue;
      }

      try {
        final bytes = await engine.generateQrImageBytes(
          registrationId: pItem.registrationId,
          participantName: pItem.name,
        );

        final targetFile = File(targetPath);
        await targetFile.writeAsBytes(bytes, flush: true);
        generatedCount++;
      } catch (e) {
        failedCount++;
        failures.add(QrFailureDetail(
          registrationId: pItem.registrationId,
          name: pItem.name,
          reason: e.toString(),
        ));
        AppLogger.error('Failed to generate QR for ${pItem.registrationId}: $e');
      }

      _emitProgress(i + 1, total, pItem, generatedCount, skippedCount, failedCount, stopwatch);

      // Yield event loop to ensure UI reactivity
      await Future.delayed(const Duration(milliseconds: 1));
    }

    stopwatch.stop();

    final summary = QrBatchSummary(
      generatedCount: generatedCount,
      skippedCount: skippedCount,
      failedCount: failedCount,
      timeTaken: stopwatch.elapsed,
      outputFolder: outDir,
      failures: failures,
    );

    AppLogger.info('Bulk QR Generation completed in ${stopwatch.elapsed.inSeconds}s. Generated: $generatedCount, Skipped: $skippedCount, Failed: $failedCount');
    return summary;
  }

  void _emitProgress(
    int completed,
    int total,
    Participant current,
    int generated,
    int skipped,
    int failed,
    Stopwatch stopwatch,
  ) {
    final double pct = total > 0 ? completed / total : 1.0;
    Duration? eta;
    if (completed > 0 && pct < 1.0) {
      final elapsedMs = stopwatch.elapsedMilliseconds;
      final totalEstimatedMs = elapsedMs / pct;
      final remainingMs = (totalEstimatedMs - elapsedMs).toInt();
      eta = Duration(milliseconds: remainingMs);
    }

    _progressController.add(QrProgressUpdate(
      completedCount: completed,
      totalCount: total,
      percentage: pct,
      currentParticipantName: current.name,
      currentRegistrationId: current.registrationId,
      generatedCount: generated,
      skippedCount: skipped,
      failedCount: failed,
      estimatedTimeRemaining: eta,
    ));
  }

  void dispose() {
    _progressController.close();
  }
}
