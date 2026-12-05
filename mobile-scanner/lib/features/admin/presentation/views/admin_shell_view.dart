import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../scanner/presentation/views/scanner_view.dart';
import 'live_monitor_view.dart';
import 'volunteer_control_view.dart';
import 'event_lifecycle_view.dart';
import 'broadcast_publisher_view.dart';
import 'grant_pass_view.dart';

class AdminShellView extends ConsumerStatefulWidget {
  const AdminShellView({super.key});

  @override
  ConsumerState<AdminShellView> createState() => _AdminShellViewState();
}

class _AdminShellViewState extends ConsumerState<AdminShellView> {
  int _currentIndex = 0;

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return const LiveMonitorView();
      case 1:
        return const VolunteerControlView();
      case 2:
        return const ScannerView();
      case 3:
        return const EventLifecycleView();
      case 4:
        return const BroadcastPublisherView();
      case 5:
        return const GrantPassView();
      default:
        return const LiveMonitorView();
    }
  }

  String _getTitle() {
    switch (_currentIndex) {
      case 0:
        return 'Dashboard Monitor';
      case 1:
        return 'Volunteer & Duty Management';
      case 2:
        return 'Admin Emergency Scanner';
      case 3:
        return 'Event Management';
      case 4:
        return 'Broadcast Announcements';
      case 5:
        return 'Grant Event/Food Pass';
      default:
        return 'Admin Suite';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(_getTitle(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppTheme.textSecondary),
            onPressed: () => context.push('/settings'),
            tooltip: 'Settings & Diagnostics',
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.statusErrorFg),
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
            tooltip: 'Sign Out',
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: AppTheme.surfaceColor,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: AppTheme.backgroundColor,
                border: Border(bottom: BorderSide(color: AppTheme.borderColor)),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                child: const Icon(Icons.admin_panel_settings, color: AppTheme.primaryColor, size: 36),
              ),
              accountName: Text(
                authState.volunteerName ?? 'Master Administrator',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              accountEmail: Text(
                authState.volunteerId ?? 'admin@technika.org',
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerTile(0, 'Dashboard Monitor', Icons.analytics_outlined, Icons.analytics),
                  _buildDrawerTile(1, 'Volunteer & Duty', Icons.group_outlined, Icons.group),
                  _buildDrawerTile(2, 'Emergency Scanner', Icons.qr_code_scanner_outlined, Icons.qr_code_scanner),
                  _buildDrawerTile(3, 'Event Management', Icons.emoji_events_outlined, Icons.emoji_events),
                  _buildDrawerTile(4, 'Broadcast announcements', Icons.campaign_outlined, Icons.campaign),
                  _buildDrawerTile(5, 'Grant Event/Food Pass', Icons.vpn_key_outlined, Icons.vpn_key),
                ],
              ),
            ),
            const Divider(color: AppTheme.borderColor),
            ListTile(
              leading: const Icon(Icons.logout, color: AppTheme.statusErrorFg),
              title: const Text('Logout', style: TextStyle(color: AppTheme.statusErrorFg, fontWeight: FontWeight.bold)),
              onTap: () async {
                Navigator.of(context).pop(); // close drawer
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildDrawerTile(int index, String label, IconData normalIcon, IconData selectedIcon) {
    final isSelected = _currentIndex == index;
    return ListTile(
      leading: Icon(
        isSelected ? selectedIcon : normalIcon,
        color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
        ),
      ),
      selected: isSelected,
      selectedTileColor: AppTheme.primaryColor.withValues(alpha: 0.1),
      onTap: () {
        setState(() => _currentIndex = index);
        Navigator.of(context).pop(); // close drawer
      },
    );
  }
}
