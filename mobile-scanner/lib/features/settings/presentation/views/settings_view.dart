import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:technika_volunteer_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:technika_volunteer_app/features/sync/presentation/controllers/sync_controller.dart';
import 'package:technika_volunteer_app/core/config/config_manager.dart';
import 'package:technika_volunteer_app/core/theme/app_theme.dart';
import 'package:technika_volunteer_app/core/services/diagnostics_package_service.dart';
import 'package:technika_volunteer_app/core/services/secure_storage_service.dart';
import 'package:technika_volunteer_app/core/services/local_scan_audit_service.dart';

class SettingsView extends ConsumerStatefulWidget {
  const SettingsView({super.key});

  @override
  ConsumerState<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends ConsumerState<SettingsView> {
  String? _lastApiSuccessStr;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _loadApiHealth();
  }

  Future<void> _loadApiHealth() async {
    final storage = SecureStorageService();
    final str = await storage.getLastApiSuccess();
    if (mounted) {
      setState(() {
        _lastApiSuccessStr = str != null ? DateFormat('hh:mm:ss a').format(DateTime.parse(str)) : 'On Initial Boot';
      });
    }
  }

  Future<void> _handleReloadConfig() async {
    final success = await ConfigManager().reloadConfiguration();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: success ? AppTheme.statusSuccessBg : AppTheme.statusErrorBg,
          content: Text(
            success
                ? 'Configuration reloaded: Environment (${Config.app.environment.toUpperCase()})'
                : 'Config Reload Failed: ${ConfigManager().lastReloadError ?? "Invalid format"}',
          ),
        ),
      );
      setState(() {});
    }
  }

  Future<void> _handleExportDiagnostics() async {
    setState(() => _isExporting = true);
    try {
      final service = DiagnosticsPackageService();
      final zipFile = await service.generateDiagnosticsZip();

      if (mounted) {
        await Share.shareXFiles(
          [XFile(zipFile.path)],
          subject: 'Technika Scanner Diagnostics Package',
          text: 'Technika Volunteer Scanner diagnostics export.',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: AppTheme.statusErrorBg, content: Text('Export Failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final syncState = ref.watch(syncControllerProvider);

    final lastSyncStr = syncState.lastSyncTime != null
        ? DateFormat('d MMM yyyy, hh:mm:ss a').format(syncState.lastSyncTime!)
        : 'On Initial Login';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Diagnostics'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Volunteer Profile Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                  radius: 24,
                  child: const Icon(Icons.person, color: AppTheme.primaryColor, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LOGGED IN AS',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        authState.volunteerName ?? 'Volunteer',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      Text(
                        'ID: ${authState.volunteerId ?? "Unknown"}',
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                      Text(
                        'Event: ${authState.assignedEventId ?? "Unassigned"}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Actions Group
          const Text('DATA & SYNCHRONIZATION', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
          const SizedBox(height: 8),

          SwitchListTile(
            tileColor: AppTheme.surfaceColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            secondary: Icon(Icons.cloud_sync, color: syncState.isAutoSyncEnabled ? AppTheme.primaryColor : AppTheme.textMuted),
            title: const Text('Periodic Auto-Sync', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(syncState.isAutoSyncEnabled
                ? 'Active: Polling every 60s (turn OFF if network is slow)'
                : 'Disabled: Maximum scanning speed & offline safety'),
            value: syncState.isAutoSyncEnabled,
            activeColor: AppTheme.primaryColor,
            onChanged: (val) {
              ref.read(syncControllerProvider.notifier).toggleAutoSync(val);
            },
          ),
          const SizedBox(height: 8),

          ListTile(
            tileColor: AppTheme.surfaceColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            leading: const Icon(Icons.download_for_offline, color: AppTheme.statusSuccessFg),
            title: const Text('Export Scans to Device (.CSV)', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Share or save raw offline scans file (WhatsApp, Drive, etc.)'),
            trailing: const Icon(Icons.share, color: AppTheme.primaryColor),
            onTap: () async {
              await LocalScanAuditService().shareCsv(context, eventId: authState.assignedEventId);
            },
          ),
          const SizedBox(height: 8),

          ListTile(
            tileColor: AppTheme.surfaceColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            leading: const Icon(Icons.sync, color: AppTheme.primaryColor),
            title: const Text('Force Sync with Server', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(syncState.isSyncing ? syncState.statusText : 'Upload pending scans & download updates'),
            trailing: syncState.isSyncing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.chevron_right),
            onTap: syncState.isSyncing
                ? null
                : () async {
                    final result = await ref.read(syncControllerProvider.notifier).triggerSync();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: result.success ? AppTheme.statusSuccessBg : AppTheme.statusErrorBg,
                          content: Text(result.success ? 'Sync completed: ${result.uploadedCount} uploaded, ${result.downloadedCount} downloaded' : 'Sync Failed • Retry Later'),
                        ),
                      );
                    }
                  },
          ),
          const SizedBox(height: 8),

          ListTile(
            tileColor: AppTheme.surfaceColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            leading: const Icon(Icons.refresh, color: AppTheme.statusSuccessFg),
            title: const Text('Reload Configuration', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('Profile: ${Config.app.environment.toUpperCase()} • API v${Config.app.apiVersion}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _handleReloadConfig,
          ),
          const SizedBox(height: 8),

          ListTile(
            tileColor: AppTheme.surfaceColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            leading: const Icon(Icons.archive_outlined, color: AppTheme.primaryColor),
            title: const Text('Export Diagnostics (ZIP)', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Package logs, config & telemetry (Masked secrets)'),
            trailing: _isExporting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.chevron_right),
            onTap: _isExporting ? null : _handleExportDiagnostics,
          ),
          const SizedBox(height: 24),

          // Technical Diagnostics Info
          const Text('SYSTEM DIAGNOSTICS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Column(
              children: [
                _buildDiagRow('Last Sync', lastSyncStr),
                const Divider(color: AppTheme.borderColor, height: 16),
                _buildDiagRow('Last Successful API Call', _lastApiSuccessStr ?? 'Active'),
                const Divider(color: AppTheme.borderColor, height: 16),
                _buildDiagRow('Environment Profile', Config.app.environment.toUpperCase()),
                const Divider(color: AppTheme.borderColor, height: 16),
                _buildDiagRow('Supabase Host', Config.supabaseUrl),
                const Divider(color: AppTheme.borderColor, height: 16),
                _buildDiagRow('Database Engine', 'Drift SQLite (Schema v${Config.app.databaseVersion})'),
                const Divider(color: AppTheme.borderColor, height: 16),
                _buildDiagRow('Application Build', '${Config.app.appName} v${Config.app.appVersion}'),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Logout Button
          FilledButton.icon(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: AppTheme.surfaceColor,
                  title: const Text('Sign Out?'),
                  content: const Text('Signing out will clear local offline data for this event.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusErrorFg),
                      child: const Text('SIGN OUT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) {
                  context.go('/login');
                }
              }
            },
            icon: const Icon(Icons.logout, color: Colors.white),
            label: const Text('LOGOUT', style: TextStyle(color: Colors.white)),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.statusErrorBg,
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppTheme.statusErrorFg),
              ),
            ),
          ),
          const SizedBox(height: 32),
          // About / Branding
          const Center(
            child: Column(
              children: [
                Text(
                  'Technika MGT',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textSecondary,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Developed by Sanchit Agarwal',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDiagRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
