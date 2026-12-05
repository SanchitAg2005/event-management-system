import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_management_software/core/theme/app_theme.dart';
import 'package:qr_management_software/features/participants/presentation/bloc/participant_bloc.dart';
import 'package:qr_management_software/features/delivery/domain/entities/email_history_record.dart';
import 'package:qr_management_software/features/delivery/presentation/bloc/delivery_bloc.dart';

class DeliveryQueueView extends StatelessWidget {
  const DeliveryQueueView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveryBloc, DeliveryState>(
      builder: (context, dState) {
        return BlocBuilder<ParticipantBloc, ParticipantState>(
          builder: (context, pState) {
            final activeQueue = dState.historyRecords.where((r) => r.emailStatus == EmailDeliveryStatus.pending || r.emailStatus == EmailDeliveryStatus.sending).toList();

            return ScaffoldPage.scrollable(
              header: PageHeader(
                title: const Text('Live Email Dispatch Queue'),
                commandBar: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FilledButton(
                      onPressed: dState.status == DeliveryOpStatus.running || pState.selectedCount == 0
                          ? null
                          : () {
                              context.read<DeliveryBloc>().add(SendBulkEmailEvent(pState.selectedParticipants));
                            },
                      child: Row(
                        children: [
                          const Icon(FluentIcons.mail, size: 14),
                          const SizedBox(width: 6),
                          Text('Dispatch to Selected (${pState.selectedCount})'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              padding: const EdgeInsets.all(24),
              children: [
                // Status Overview Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryBox('Active Queue Tasks', '${dState.pendingEmails}', AppTheme.statusWarningFg),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildSummaryBox('Delivered (SQLite DB)', '${dState.sentEmails}', AppTheme.statusSuccessFg),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildSummaryBox('Failed (SQLite DB)', '${dState.failedEmails}', AppTheme.statusErrorFg),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildSummaryBox('Success Rate', '${dState.successRate.toStringAsFixed(1)}%', AppTheme.primaryColor),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                if (dState.currentAction != null) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(10),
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
                        if (dState.status == DeliveryOpStatus.running)
                          const Padding(
                            padding: EdgeInsets.only(right: 12),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: ProgressRing(),
                            ),
                          ),
                        Expanded(
                          child: Text(dState.currentAction!, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                const Text('Pending Tasks in Active Queue', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                const SizedBox(height: 12),

                if (activeQueue.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(40),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(FluentIcons.completed, size: 36, color: AppTheme.statusSuccessFg),
                        SizedBox(height: 10),
                        Text('Live queue is currently idle.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary)),
                        SizedBox(height: 4),
                        Text('Select participants from the Participants tab to dispatch email passes.', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      ],
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: activeQueue.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, i) {
                        final task = activeQueue[i];
                        return ListTile(
                          title: Text(task.participantName, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                          subtitle: Text('${task.registrationId} • ${task.email}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          trailing: _buildStatusBadge(task.emailStatus),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSummaryBox(String label, String value, Color fgColor) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: fgColor)),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(EmailDeliveryStatus status) {
    Color bg = AppTheme.statusWarningBg;
    Color fg = AppTheme.statusWarningFg;
    String text = status.name.toUpperCase();

    if (status == EmailDeliveryStatus.sending) {
      bg = AppTheme.statusInfoBg;
      fg = AppTheme.statusInfoFg;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: fg)),
    );
  }
}
