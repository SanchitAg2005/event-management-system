import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:technika_volunteer_app/core/theme/app_theme.dart';
import 'package:technika_volunteer_app/shared/widgets/status_pill.dart';
import 'package:technika_volunteer_app/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:technika_volunteer_app/features/sos/presentation/views/sos_dialog.dart';
import 'package:technika_volunteer_app/features/sync/presentation/widgets/sync_dialog.dart';
import 'package:technika_volunteer_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:technika_volunteer_app/features/scanner/presentation/controllers/scanner_controller.dart';

/// Returns true when the Leaderboard tab should be hidden for the given event.
bool _shouldHideLeaderboard(String? eventId) {
  if (eventId == null || eventId.isEmpty) return false;
  final id = eventId.toUpperCase();
  // System entry and food events do not have competitions/leaderboards
  return id.contains('CAMPUS_ENTRY') ||
      id.contains('ENTRY') ||
      id.contains('FOOD') ||
      id.contains('COUPON') ||
      id.contains('MEAL') ||
      id == 'ALL_EVENTS';
}

/// Known set of technical event IDs for immediate fallback before metrics stream loads
const Set<String> _knownTechnicalEventIds = {
  'code-busters',
  'coding-ladder',
  'web-wizard',
  'app-attack',
  'cyber-shield',
  'data-dash',
  'ai-quizathon',
  'ecoai-challenge',
  'intelliquest',
  'brainstorm-battle',
  'design-dash',
  'circuit-crafter',
  'electrofix-challenge',
  'robo-wars',
  'robo-race',
  'robo-pick-n-place',
  'project-model-exhibition',
  'red-tech',
  'junkyard-wars',
  'load-bridging',
};

/// Returns true when the event is a Technical event or System gate/pass.
/// Non-technical competition events (Creative, Cultural, Special) only have Leaderboard access.
bool _isScanningAllowed(DashboardMetrics metrics, String? eventId) {
  if (eventId == null || eventId.isEmpty) return true;
  final id = eventId.toLowerCase().trim();
  final upperId = eventId.toUpperCase().trim();

  // Always allow scanning for system gates and food counters
  if (upperId.contains('CAMPUS_ENTRY') ||
      upperId.contains('ENTRY') ||
      upperId.contains('FOOD') ||
      upperId.contains('COUPON') ||
      upperId.contains('MEAL') ||
      upperId == 'ALL_EVENTS') {
    return true;
  }

  // Fast check: Known technical event IDs
  if (_knownTechnicalEventIds.contains(id)) {
    return true;
  }

  // Category check from SQLite / metrics
  final category = metrics.eventCategory.trim().toLowerCase();
  if (category == 'technical') {
    return true;
  }

  // If category is not yet loaded, default to allowing scanning so technical coordinators are never locked out
  if (category.isEmpty || category == 'general' || category == 'loading...') {
    return true;
  }

  // Strictly non-technical categories (cultural, creative, special) disable the scanner
  if (category == 'cultural' || category == 'creative' || category == 'special' || category == 'non-technical') {
    return false;
  }

  return true;
}

class MainShellView extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const MainShellView({
    super.key,
    required this.navigationShell,
  });

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(dashboardMetricsStreamProvider);
    final metrics = metricsAsync.value ?? DashboardMetrics.empty();
    final authState = ref.watch(authControllerProvider);
    final hideLeaderboard = _shouldHideLeaderboard(authState.assignedEventId);

    final isScanAllowed = _isScanningAllowed(metrics, authState.assignedEventId);

    // If scanning is not allowed for this non-technical event, auto-route to leaderboard (index 1)
    if (!isScanAllowed && navigationShell.currentIndex == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigationShell.goBranch(1);
      });
    }

    // Sync tab index in post-frame callback to avoid build-time state modifications
    final currentIndex = navigationShell.currentIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(activeTabProvider) != currentIndex) {
        ref.read(activeTabProvider.notifier).state = currentIndex;
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    metrics.eventName.isNotEmpty ? metrics.eventName : 'Technika Scanner',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                const NetworkStatusPill(),
              ],
            ),
            if (metrics.volunteerName.isNotEmpty)
              Text(
                'Volunteer: ${metrics.volunteerName}',
                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              ),
          ],
        ),
        actions: [
          // 0. On-Spot Registration / Pass Granting (Admin only, removed for volunteers)
          if (authState.isAdmin)
            IconButton(
              onPressed: () => context.push('/grant-pass'),
              icon: const Icon(Icons.how_to_reg_outlined, color: AppTheme.primaryColor, size: 22),
              tooltip: 'On-Spot Registration',
            ),

          // 1. Sync Dialog Button (shows sync status and pending counts)
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const SyncDialog(),
              );
            },
            icon: const Icon(Icons.sync, color: AppTheme.primaryColor, size: 22),
            tooltip: 'Sync Data',
          ),

          // 2. Broadcast Notices Bell
          IconButton(
            onPressed: () => context.push('/notifications'),
            icon: const Icon(Icons.notifications_outlined, color: AppTheme.textPrimary, size: 22),
            tooltip: 'Announcements',
          ),

          // 3. SOS Dialog Button
          IconButton(
            onPressed: () {
              showDialog(context: context, builder: (context) => const SosDialog());
            },
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.statusErrorBg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppTheme.statusErrorFg, width: 1),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.emergency, color: AppTheme.statusErrorFg, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'SOS',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.statusErrorFg),
                  ),
                ],
              ),
            ),
            tooltip: 'Emergency SOS',
          ),

          // 4. Safe Sign Out Button
          IconButton(
            icon: const Icon(Icons.logout_outlined, color: AppTheme.statusErrorFg, size: 22),
            onPressed: () async {
              final success = await ref.read(authControllerProvider.notifier).logout();
              if (success) {
                if (context.mounted) context.go('/login');
              } else {
                final error = ref.read(authControllerProvider).errorMessage ?? 'Unsynced records remain.';
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppTheme.statusErrorBg,
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.all(16),
                      content: Row(
                        children: [
                          const Icon(Icons.warning_amber_outlined, color: AppTheme.statusErrorFg),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              error,
                              style: const TextStyle(color: AppTheme.statusErrorFg, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              }
            },
            tooltip: 'Logout',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: navigationShell,
      // Hide the bottom navigation bar if only one mode is applicable (e.g. entry/food gate or non-technical event)
      bottomNavigationBar: (hideLeaderboard || !isScanAllowed)
          ? null
          : NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onTap,
              backgroundColor: AppTheme.surfaceColor,
              indicatorColor: AppTheme.primaryColor.withValues(alpha: 0.2),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.qr_code_scanner_outlined),
                  selectedIcon: Icon(Icons.qr_code_scanner, color: AppTheme.primaryColor),
                  label: 'Scanner',
                ),
                NavigationDestination(
                  icon: Icon(Icons.emoji_events_outlined),
                  selectedIcon: Icon(Icons.emoji_events, color: AppTheme.primaryColor),
                  label: 'Leaderboard',
                ),
              ],
            ),
    );
  }
}
