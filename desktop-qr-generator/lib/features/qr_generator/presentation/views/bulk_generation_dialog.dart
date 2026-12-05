import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_file/open_file.dart';
import 'package:qr_management_software/core/config/config_manager.dart';
import 'package:qr_management_software/core/theme/app_theme.dart';
import 'package:qr_management_software/features/participants/domain/entities/participant.dart';
import 'package:qr_management_software/features/participants/presentation/bloc/participant_bloc.dart';
import 'package:qr_management_software/features/qr_generator/infrastructure/isolate_qr_worker.dart';
import 'package:qr_management_software/features/qr_generator/presentation/bloc/qr_generation_bloc.dart';

class BulkGenerationDialog extends StatefulWidget {
  final List<Participant> participants;
  final GenerationMode mode;

  const BulkGenerationDialog({
    super.key,
    required this.participants,
    required this.mode,
  });

  @override
  State<BulkGenerationDialog> createState() => _BulkGenerationDialogState();
}

class _BulkGenerationDialogState extends State<BulkGenerationDialog> {
  @override
  void initState() {
    super.initState();
    context.read<QrGenerationBloc>().add(StartBulkGenerationEvent(
          participants: widget.participants,
          mode: widget.mode,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      constraints: const BoxConstraints(maxWidth: 560),
      title: const Row(
        children: [
          Icon(FluentIcons.q_r_code, size: 20, color: AppTheme.primaryColor),
          SizedBox(width: 8),
          Text('Batch QR Pass Generator'),
        ],
      ),
      content: BlocBuilder<QrGenerationBloc, QrGenerationState>(
        builder: (context, state) {
          if (state.status == QrGenerationStatus.running) {
            final p = state.progress;
            final percentage = p != null ? (p.percentage * 100).toStringAsFixed(1) : '0';
            final etaSec = p?.estimatedTimeRemaining != null ? '${p!.estimatedTimeRemaining!.inSeconds}s' : 'Calculating...';

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProgressBar(value: (p?.percentage ?? 0) * 100),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Batch Progress: $percentage%', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                    Text('ETA Remaining: $etaSec', style: const TextStyle(color: AppTheme.textSecondary)),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    children: [
                      _buildStatRow('Active Item:', '${p?.currentParticipantName ?? ""} (${p?.currentRegistrationId ?? ""})'),
                      _buildStatRow('Processed:', '${p?.completedCount ?? 0} of ${p?.totalCount ?? widget.participants.length}'),
                      _buildStatRow('Generated / Skipped:', '${p?.generatedCount ?? 0} generated, ${p?.skippedCount ?? 0} skipped'),
                      _buildStatRow('Errors:', '${p?.failedCount ?? 0}'),
                    ],
                  ),
                ),
              ],
            );
          } else if (state.status == QrGenerationStatus.completed) {
            final summary = state.summary;
            final outputFolder = ConfigManager().appConfig.outputDirectory;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.statusSuccessBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.statusSuccessFg.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(FluentIcons.check_mark, color: AppTheme.statusSuccessFg, size: 20),
                      SizedBox(width: 10),
                      Text('Batch QR Generation Finished Successfully!', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.statusSuccessFg)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    children: [
                      _buildStatRow('Total Passes Generated:', '${summary?.generatedCount ?? 0}', color: AppTheme.statusSuccessFg),
                      _buildStatRow('Skipped (Already Present):', '${summary?.skippedCount ?? 0}', color: AppTheme.statusWarningFg),
                      _buildStatRow('Failed:', '${summary?.failedCount ?? 0}', color: summary != null && summary.failedCount > 0 ? AppTheme.statusErrorFg : null),
                      _buildStatRow('Execution Time:', '${summary?.timeTaken.inSeconds ?? 0} seconds'),
                      _buildStatRow('Target Output Folder:', outputFolder),
                    ],
                  ),
                ),
                if (summary != null && summary.failures.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text('Failure Diagnostics:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.statusErrorFg)),
                  const SizedBox(height: 6),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 100),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.statusErrorBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: summary.failures.length,
                      itemBuilder: (context, i) {
                        final f = summary.failures[i];
                        return Text('• ${f.registrationId} (${f.name}): ${f.reason}', style: const TextStyle(fontSize: 11, color: AppTheme.statusErrorFg));
                      },
                    ),
                  ),
                ],
              ],
            );
          } else if (state.status == QrGenerationStatus.cancelled) {
            return const Center(child: Text('Operation was cancelled by user.'));
          } else {
            return const Center(child: ProgressRing());
          }
        },
      ),
      actions: [
        BlocBuilder<QrGenerationBloc, QrGenerationState>(
          builder: (context, state) {
            if (state.status == QrGenerationStatus.running) {
              return Button(
                onPressed: () {
                  context.read<QrGenerationBloc>().add(CancelBulkGenerationEvent());
                },
                child: const Text('Cancel Operation'),
              );
            } else {
              return Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Button(
                    onPressed: () async {
                      await OpenFile.open(ConfigManager().appConfig.outputDirectory);
                    },
                    child: const Row(
                      children: [
                        Icon(FluentIcons.folder_open, size: 14),
                        SizedBox(width: 6),
                        Text('Browse Folder'),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.read<ParticipantBloc>().add(const LoadParticipantsEvent());
                    },
                    child: const Text('Done'),
                  ),
                ],
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildStatRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          Flexible(
            child: Text(
              value,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color ?? AppTheme.textPrimary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
