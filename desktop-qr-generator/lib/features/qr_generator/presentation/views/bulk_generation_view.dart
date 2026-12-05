import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_file/open_file.dart';
import 'package:qr_management_software/core/config/config_manager.dart';
import 'package:qr_management_software/core/theme/app_theme.dart';
import 'package:qr_management_software/features/participants/domain/entities/participant.dart';
import 'package:qr_management_software/features/participants/presentation/bloc/participant_bloc.dart';
import 'package:qr_management_software/features/qr_generator/infrastructure/isolate_qr_worker.dart';
import 'package:qr_management_software/features/qr_generator/presentation/views/bulk_generation_dialog.dart';

class BulkGenerationView extends StatelessWidget {
  const BulkGenerationView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParticipantBloc, ParticipantState>(
      builder: (context, state) {
        final outDir = ConfigManager().appConfig.outputDirectory;

        return ScaffoldPage.scrollable(
          header: const PageHeader(
            title: Text('Bulk QR Pass Generation Engine'),
          ),
          padding: const EdgeInsets.all(24),
          children: [
            // Target Output Directory Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(FluentIcons.folder_open, size: 20, color: AppTheme.primaryColor),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Local Output Target Directory', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textPrimary)),
                        const SizedBox(height: 2),
                        Text(outDir, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                  Button(
                    onPressed: () => OpenFile.open(outDir),
                    child: const Row(
                      children: [
                        Icon(FluentIcons.folder_open, size: 14),
                        SizedBox(width: 6),
                        Text('Browse Folder'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            const Text('Select Generation Workflow', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            const SizedBox(height: 16),

            // 4 Generation Mode Action Cards
            Row(
              children: [
                // Mode 1: Generate Pending
                Expanded(
                  child: _buildModeCard(
                    title: 'Generate Missing Passes',
                    subtitle: 'Renders high-resolution encrypted QRs only for participants without a saved PNG pass.',
                    badge: '${state.pendingCount} Pending',
                    badgeBg: AppTheme.statusWarningBg,
                    badgeFg: AppTheme.statusWarningFg,
                    icon: FluentIcons.clock,
                    buttonLabel: 'Process Missing Passes (${state.pendingCount})',
                    onPressed: state.pendingCount > 0
                        ? () => _launchBulk(context, state.pendingParticipants, GenerationMode.pending)
                        : null,
                  ),
                ),
                const SizedBox(width: 16),

                // Mode 2: Generate Selected
                Expanded(
                  child: _buildModeCard(
                    title: 'Process Selected Items',
                    subtitle: 'Renders QR passes strictly for checked/selected participants in the directory.',
                    badge: '${state.selectedCount} Selected',
                    badgeBg: AppTheme.statusInfoBg,
                    badgeFg: AppTheme.statusInfoFg,
                    icon: FluentIcons.checkbox_composite,
                    buttonLabel: 'Process Selected (${state.selectedCount})',
                    onPressed: state.selectedCount > 0
                        ? () => _launchBulk(context, state.selectedParticipants, GenerationMode.selected)
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                // Mode 3: Regenerate Existing
                Expanded(
                  child: _buildModeCard(
                    title: 'Force Re-render Existing',
                    subtitle: 'Overwrites previously generated PNG passes with updated branding colors or event logos.',
                    badge: '${state.generatedCount} Generated',
                    badgeBg: AppTheme.statusSuccessBg,
                    badgeFg: AppTheme.statusSuccessFg,
                    icon: FluentIcons.refresh,
                    buttonLabel: 'Re-render Existing Passes',
                    onPressed: state.generatedCount > 0
                        ? () {
                            final existing = state.allParticipants.where((p) => p.isQrGenerated).toList();
                            _launchBulk(context, existing, GenerationMode.regenerateExisting);
                          }
                        : null,
                  ),
                ),
                const SizedBox(width: 16),

                // Mode 4: Generate All
                Expanded(
                  child: _buildModeCard(
                    title: 'Full Batch Run (All Registrations)',
                    subtitle: 'Full batch pass generation across every registered participant synced from MongoDB Atlas.',
                    badge: '${state.totalCount} Total',
                    badgeBg: AppTheme.cardColor,
                    badgeFg: AppTheme.textPrimary,
                    icon: FluentIcons.all_apps,
                    buttonLabel: 'Run Full Batch (${state.totalCount})',
                    onPressed: state.totalCount > 0
                        ? () => _launchBulk(context, state.allParticipants, GenerationMode.all)
                        : null,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildModeCard({
    required String title,
    required String subtitle,
    required String badge,
    required Color badgeBg,
    required Color badgeFg,
    required IconData icon,
    required String buttonLabel,
    required VoidCallback? onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: badgeFg),
                  const SizedBox(width: 8),
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(badge, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: badgeFg)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(buttonLabel),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _launchBulk(BuildContext context, List<Participant> targetList, GenerationMode mode) {
    showDialog(
      context: context,
      builder: (ctx) => BulkGenerationDialog(
        participants: targetList,
        mode: mode,
      ),
    );
  }
}
