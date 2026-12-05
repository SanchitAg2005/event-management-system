import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../controllers/sync_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/local_scan_audit_service.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class SyncDialog extends ConsumerWidget {
  const SyncDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final assignedEventId = authState.assignedEventId;
    final lastSyncStr = syncState.lastSyncTime != null
        ? DateFormat('d MMM, hh:mm:ss a').format(syncState.lastSyncTime!)
        : 'Never';

    return Dialog(
      backgroundColor: AppTheme.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.sync, color: AppTheme.primaryColor, size: 28),
                const SizedBox(width: 12),
                const Text(
                  'Data Synchronization',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const Spacer(),
                if (!syncState.isSyncing)
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: AppTheme.borderColor),
            const SizedBox(height: 16),

            // Pending count and sync status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Pending Sync Records:',
                  style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: syncState.pendingCount > 0
                        ? AppTheme.statusAlreadyPresentBg
                        : AppTheme.statusSuccessBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${syncState.pendingCount}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: syncState.pendingCount > 0
                          ? AppTheme.statusAlreadyPresentFg
                          : AppTheme.statusSuccessFg,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Last Synced Timestamp:',
                  style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                ),
                Text(
                  lastSyncStr,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Status Card
            if (syncState.isSyncing || syncState.stage != SyncStage.idle) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Column(
                  children: [
                    if (syncState.isSyncing) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: syncState.progress > 0 ? syncState.progress : null,
                          minHeight: 8,
                          backgroundColor: AppTheme.surfaceColor,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (syncState.progress > 0)
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '${(syncState.progress * 100).toStringAsFixed(0)}%',
                            style: const TextStyle(
                              color: AppTheme.primaryColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                    ] else if (syncState.stage == SyncStage.completed) ...[
                      const Icon(Icons.check_circle_outline, color: AppTheme.statusSuccessFg, size: 28),
                      const SizedBox(height: 8),
                    ] else ...[
                      const Icon(Icons.error_outline, color: AppTheme.statusErrorFg, size: 28),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      syncState.statusText,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (syncState.stage == SyncStage.completed) ...[
                      const SizedBox(height: 4),
                      const Text(
                        '✓ Attendance Uploaded\n✓ Leaderboard Uploaded\n✓ Checksum Verified',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.statusSuccessFg,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ] else if (syncState.stage == SyncStage.failed && syncState.errorMessage != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        syncState.errorMessage!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.statusErrorFg,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Action Buttons
            if (!syncState.isSyncing) ...[
              FilledButton.icon(
                onPressed: () async {
                  await ref.read(syncControllerProvider.notifier).triggerSync();
                },
                icon: const Icon(Icons.cloud_upload_outlined, color: Colors.black),
                label: const Text(
                  'SYNC NOW',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(syncControllerProvider.notifier).triggerForceFetch();
                },
                icon: const Icon(Icons.download_for_offline_outlined, color: AppTheme.primaryColor),
                label: const Text(
                  'FORCE RE-FETCH ALL DATA',
                  style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.primaryColor),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  // Pass the volunteer's assigned event ID so the correct CSV file is found
                  await LocalScanAuditService().shareCsv(
                    context,
                    eventId: (assignedEventId != null && assignedEventId != 'ALL_EVENTS')
                        ? assignedEventId
                        : null,
                  );
                },
                icon: const Icon(Icons.file_download_outlined, color: AppTheme.statusSuccessFg),
                label: const Text(
                  'EXPORT SCANS BACKUP (.CSV)',
                  style: TextStyle(color: AppTheme.statusSuccessFg, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.statusSuccessFg),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close', style: TextStyle(color: AppTheme.textSecondary)),
              ),
            ] else ...[
              FilledButton(
                onPressed: null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.borderColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'SYNCING...',
                  style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
