import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:qr_management_software/core/theme/app_theme.dart';
import 'package:qr_management_software/features/participants/presentation/bloc/participant_bloc.dart';
import 'package:qr_management_software/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:qr_management_software/features/delivery/domain/entities/email_batch_record.dart';

class DashboardView extends StatelessWidget {
  final Function(int targetTab) onNavigateTab;

  const DashboardView({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParticipantBloc, ParticipantState>(
      builder: (context, pState) {
        return BlocBuilder<DeliveryBloc, DeliveryState>(
          builder: (context, dState) {
            return ScaffoldPage.scrollable(
              header: PageHeader(
                title: const Text('Operations Dashboard'),
                commandBar: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Button(
                      onPressed: () {
                        context.read<ParticipantBloc>().add(const LoadParticipantsEvent());
                        context.read<DeliveryBloc>().add(InitDeliveryEngineEvent());
                      },
                      child: const Row(
                        children: [
                          Icon(FluentIcons.refresh, size: 14),
                          SizedBox(width: 6),
                          Text('Sync Databases'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              children: [
                // Top KPI Metrics Row (4 primary operational cards)
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Total Registered',
                        value: pState.totalCount.toString(),
                        icon: FluentIcons.group,
                        accentColor: AppTheme.primaryColor,
                        subtitle: 'MongoDB Atlas Source',
                        onTap: () => onNavigateTab(1), // Participants
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'QR Passes Generated',
                        value: pState.generatedCount.toString(),
                        icon: FluentIcons.q_r_code,
                        accentColor: AppTheme.statusSuccessFg,
                        subtitle: 'Saved on Local Disk',
                        onTap: () => onNavigateTab(1),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Pending Generation',
                        value: pState.pendingCount.toString(),
                        icon: FluentIcons.clock,
                        accentColor: AppTheme.statusWarningFg,
                        subtitle: 'Awaiting Rendering',
                        onTap: () => onNavigateTab(2), // Bulk Gen
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Email Passes Sent',
                        value: dState.sentEmails.toString(),
                        icon: FluentIcons.mail,
                        accentColor: AppTheme.secondaryColor,
                        subtitle: '${dState.failedEmails} failed in record',
                        onTap: () => onNavigateTab(4), // Email History
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Secondary KPI Metrics Row
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Delivery Success Rate',
                        value: '${dState.successRate.toStringAsFixed(1)}%',
                        icon: FluentIcons.completed,
                        accentColor: Colors.teal,
                        subtitle: '${dState.sentEmails} of ${dState.sentEmails + dState.failedEmails} attempts',
                        onTap: () => onNavigateTab(4),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Delivery Failures',
                        value: dState.failedEmails.toString(),
                        icon: FluentIcons.error,
                        accentColor: AppTheme.statusErrorFg,
                        subtitle: 'Diagnosable in History',
                        onTap: () => onNavigateTab(4),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Active Dispatch Queue',
                        value: dState.pendingEmails.toString(),
                        icon: FluentIcons.bulleted_list,
                        accentColor: Colors.purple,
                        subtitle: 'Pending/In-Flight Tasks',
                        onTap: () => onNavigateTab(3), // Queue
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Completed Batches',
                        value: dState.batchHistory.length.toString(),
                        icon: FluentIcons.history,
                        accentColor: Colors.blue,
                        subtitle: 'Archived Dispatch Runs',
                        onTap: () => onNavigateTab(4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // COMPLETE BATCH HISTORY SECTION
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10,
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
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Email Dispatch Batch History',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Complete chronological log of bulk delivery sessions',
                                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                          Button(
                            onPressed: () => onNavigateTab(4), // Go to Email History
                            child: const Row(
                              children: [
                                Icon(FluentIcons.history, size: 14),
                                SizedBox(width: 6),
                                Text('View Full History Report'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (dState.batchHistory.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(28),
                          alignment: Alignment.center,
                          child: const Text(
                            'No email batches dispatched yet. Launch a batch from Participants or Email Queue.',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                          ),
                        )
                      else
                        _buildBatchTable(context, dState.batchHistory),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Quick Operational Actions Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quick Operational Workflows',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Fast administrative actions for participant verification and pass distribution',
                        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          FilledButton(
                            onPressed: () => onNavigateTab(2), // Bulk generation
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(FluentIcons.q_r_code, size: 14),
                                  SizedBox(width: 8),
                                  Text('Launch Bulk QR Generator'),
                                ],
                              ),
                            ),
                          ),
                          Button(
                            onPressed: () => onNavigateTab(4), // Email History
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(FluentIcons.history, size: 14),
                                  SizedBox(width: 8),
                                  Text('View Delivery Reports & History'),
                                ],
                              ),
                            ),
                          ),
                          Button(
                            onPressed: () => onNavigateTab(1), // Participants
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(FluentIcons.group, size: 14),
                                  SizedBox(width: 8),
                                  Text('Browse Registered Participants'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildBatchTable(BuildContext context, List<EmailBatchRecord> batches) {
    final dateFormat = DateFormat('dd MMM, HH:mm');

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.borderColor)),
            ),
            child: const Row(
              children: [
                SizedBox(width: 100, child: Text('BATCH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary))),
                Expanded(flex: 2, child: Text('DATE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary))),
                SizedBox(width: 90, child: Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary))),
                SizedBox(width: 90, child: Text('SENT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary))),
                SizedBox(width: 90, child: Text('FAILED', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary))),
                SizedBox(width: 110, child: Text('DURATION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary))),
                SizedBox(width: 110, child: Text('ACTION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary))),
              ],
            ),
          ),

          // Table Rows
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: batches.length,
            separatorBuilder: (_, __) => const Divider(style: DividerThemeData(thickness: 0.5)),
            itemBuilder: (context, index) {
              final b = batches[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppTheme.borderColor),
                        ),
                        child: Text(
                          b.batchId,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.primaryColor),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        b.date != null ? dateFormat.format(b.date!) : 'Pending',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                      ),
                    ),
                    SizedBox(
                      width: 90,
                      child: Text(
                        '${b.total}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textPrimary),
                      ),
                    ),
                    SizedBox(
                      width: 90,
                      child: Text(
                        '${b.sent}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.statusSuccessFg),
                      ),
                    ),
                    SizedBox(
                      width: 90,
                      child: Text(
                        '${b.failed}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: b.failed > 0 ? AppTheme.statusErrorFg : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 110,
                      child: Text(
                        b.formattedDuration,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ),
                    SizedBox(
                      width: 110,
                      child: b.failed > 0
                          ? FilledButton(
                              onPressed: () {
                                context.read<DeliveryBloc>().add(RetryBatchEvent(b.batchId));
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 2),
                                child: Text('Retry Failed', style: TextStyle(fontSize: 11)),
                              ),
                            )
                          : const Text('Complete', style: TextStyle(fontSize: 12, color: AppTheme.statusSuccessFg, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return HoverButton(
      onPressed: onTap,
      builder: (context, states) {
        final isHovered = states.isHovered;
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isHovered ? AppTheme.cardColor : AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isHovered ? accentColor : AppTheme.borderColor,
              width: isHovered ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isHovered ? 0.04 : 0.02),
                blurRadius: isHovered ? 8 : 4,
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
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 16, color: accentColor),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}
