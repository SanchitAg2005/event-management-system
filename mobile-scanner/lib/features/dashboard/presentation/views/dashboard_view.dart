import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:technika_volunteer_app/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:technika_volunteer_app/features/sync/presentation/controllers/sync_controller.dart';
import 'package:technika_volunteer_app/core/theme/app_theme.dart';
import 'package:technika_volunteer_app/shared/widgets/status_pill.dart';

class DashboardView extends ConsumerWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(dashboardMetricsStreamProvider);
    final metrics = metricsAsync.value ?? DashboardMetrics.empty();
    final syncState = ref.watch(syncControllerProvider);

    final todayFormatted = DateFormat('EEE, d MMM yyyy').format(DateTime.now());
    final lastSyncText = syncState.lastSyncTime != null
        ? DateFormat('hh:mm:ss a').format(syncState.lastSyncTime!)
        : 'On Login';

    final progressRatio = metrics.totalRegistered > 0
        ? (metrics.presentCount / metrics.totalRegistered).clamp(0.0, 1.0)
        : 0.0;
    final progressPct = progressRatio * 100.0;

    // Scanning is only enabled for Technical events and festival gates
    final isTechnical = metrics.eventCategory.toLowerCase() == 'technical';
    final isFestivalGate = metrics.eventId.toUpperCase().contains('ENTRY') ||
        metrics.eventId.toUpperCase().contains('FOOD') ||
        metrics.eventId.toUpperCase().contains('COUPON') ||
        metrics.eventId == 'ALL_EVENTS';
    final canScan = isTechnical || isFestivalGate;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(syncControllerProvider.notifier).triggerSync();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Event Scope Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            todayFormatted,
                            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w600),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppTheme.primaryColor, width: 0.8),
                            ),
                            child: Text(
                              metrics.lifecycleState.replaceAll('_', ' '),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        metrics.eventName,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            '${metrics.eventCategory} • ${metrics.eventType}',
                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                          const Spacer(),
                          const NetworkStatusPill(showSyncHint: true),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Attendance Progress Card (Today's Awareness)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Attendance Progress',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                          ),
                          Text(
                            '${metrics.presentCount} / ${metrics.totalRegistered} (${progressPct.toStringAsFixed(1)}%)',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progressRatio,
                          minHeight: 10,
                          backgroundColor: AppTheme.surfaceElevated,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 3 Core Counts (Registered, Present, Remaining)
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricTile(
                        label: 'TOTAL',
                        value: '${metrics.totalRegistered}',
                        color: AppTheme.textPrimary,
                        bgColor: AppTheme.surfaceElevated,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMetricTile(
                        label: 'PRESENT',
                        value: '${metrics.presentCount}',
                        color: AppTheme.statusSuccessFg,
                        bgColor: AppTheme.statusSuccessBg,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMetricTile(
                        label: 'REMAINING',
                        value: '${metrics.remainingCount}',
                        color: AppTheme.statusWarningFg,
                        bgColor: AppTheme.statusWarningBg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Progressive Sync Status Banner
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        syncState.isSyncing ? Icons.sync : Icons.cloud_done_outlined,
                        size: 20,
                        color: syncState.isSyncing ? AppTheme.primaryColor : AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              syncState.isSyncing ? syncState.statusText : 'Last Synced: $lastSyncText',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                            ),
                            if (metrics.pendingSyncCount > 0)
                              Text(
                                '${metrics.pendingSyncCount} offline scan(s) pending sync',
                                style: const TextStyle(fontSize: 11, color: AppTheme.statusWarningFg),
                              ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: syncState.isSyncing
                            ? null
                            : () => ref.read(syncControllerProvider.notifier).triggerSync(),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('SYNC NOW', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Large Action Buttons
                if (canScan) ...[
                  FilledButton.icon(
                    onPressed: () => context.go('/scanner'),
                    icon: const Icon(Icons.qr_code_scanner, size: 28),
                    label: const Text(
                      'START SCANNING',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(64),
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                if (metrics.isCompetition) ...[
                  FilledButton.icon(
                    onPressed: () => context.go('/winners'),
                    icon: const Icon(Icons.emoji_events, color: Colors.black, size: 24),
                    label: const Text(
                      'DECLARE WINNERS / LEADERBOARD',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: Size.fromHeight(canScan ? 54 : 64),
                      backgroundColor: canScan ? AppTheme.surfaceColor : AppTheme.primaryColor,
                      foregroundColor: canScan ? AppTheme.textPrimary : Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: canScan ? AppTheme.borderColor : AppTheme.primaryColor,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color.withValues(alpha: 0.8), letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }
}
