import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_management_software/core/config/config_manager.dart';
import 'package:qr_management_software/core/theme/app_theme.dart';
import 'package:qr_management_software/features/dashboard/presentation/views/dashboard_view.dart';
import 'package:qr_management_software/features/participants/presentation/views/participant_list_view.dart';
import 'package:qr_management_software/features/qr_generator/presentation/views/bulk_generation_view.dart';
import 'package:qr_management_software/features/delivery/presentation/views/delivery_queue_view.dart';
import 'package:qr_management_software/features/delivery/presentation/views/email_history_view.dart';
import 'package:qr_management_software/features/logs/presentation/views/logs_view.dart';
import 'package:qr_management_software/features/settings/presentation/views/settings_view.dart';
import 'package:qr_management_software/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:qr_management_software/features/participants/presentation/bloc/participant_bloc.dart';

class MainShellView extends StatefulWidget {
  final VoidCallback onLockRequested;

  const MainShellView({super.key, required this.onLockRequested});

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  int _selectedTabIndex = 0;
  bool _sessionCheckPrompted = false;

  @override
  void initState() {
    super.initState();
    // Initialize delivery engine and hydrate SQLite statistics
    context.read<DeliveryBloc>().add(InitDeliveryEngineEvent());
  }

  void _checkInterruptedSession(BuildContext context, DeliveryState state) {
    if (_sessionCheckPrompted) return;
    if (state.hasInterruptedSession && state.interruptedCount > 0) {
      _sessionCheckPrompted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          builder: (ctx) => ContentDialog(
            title: Row(
              children: [
                Icon(FluentIcons.warning, color: Colors.orange.normal, size: 20),
                const SizedBox(width: 8),
                const Text('Previous Email Session Detected'),
              ],
            ),
            content: Text(
              'Detected ${state.interruptedCount} pending/sending email tasks from a previous session that was interrupted. Would you like to resume sending them now?',
            ),
            actions: [
              Button(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.read<DeliveryBloc>().add(DiscardPreviousSessionEvent());
                },
                child: const Text('Discard Session'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.read<DeliveryBloc>().add(ResumePreviousSessionEvent());
                },
                child: const Text('Resume Dispatch'),
              ),
            ],
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final branding = ConfigManager().brandingConfig;

    return MultiBlocListener(
      listeners: [
        BlocListener<DeliveryBloc, DeliveryState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            _checkInterruptedSession(context, state);
            if (state.status == DeliveryOpStatus.success) {
              final action = state.currentAction;
              if (action != null &&
                  action.isNotEmpty &&
                  !action.startsWith('Email history successfully exported')) {
                displayInfoBar(
                  context,
                  builder: (ctx, close) => InfoBar(
                    title: const Text('Operation Successful'),
                    content: Text(action),
                    severity: InfoBarSeverity.success,
                    onClose: close,
                  ),
                );
              }
            } else if (state.status == DeliveryOpStatus.error) {
              final err = state.errorMessage ?? state.currentAction ?? 'An error occurred during operation.';
              displayInfoBar(
                context,
                builder: (ctx, close) => InfoBar(
                  title: const Text('Operation Failed'),
                  content: Text(err),
                  severity: InfoBarSeverity.error,
                  onClose: close,
                ),
              );
            }
          },
        ),
        BlocListener<ParticipantBloc, ParticipantState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            if (state.status == ParticipantStatus.loaded) {
              displayInfoBar(
                context,
                builder: (ctx, close) => InfoBar(
                  title: const Text('Atlas Sync Complete'),
                  content: Text('Successfully loaded ${state.totalCount} participants from MongoDB Atlas.'),
                  severity: InfoBarSeverity.success,
                  onClose: close,
                ),
              );
            } else if (state.status == ParticipantStatus.error) {
              displayInfoBar(
                context,
                builder: (ctx, close) => InfoBar(
                  title: const Text('Atlas Sync Failed'),
                  content: Text(state.errorMessage ?? 'Failed to connect or sync with MongoDB Atlas.'),
                  severity: InfoBarSeverity.error,
                  onClose: close,
                ),
              );
            }
          },
        ),
      ],
      child: NavigationView(
        pane: NavigationPane(
          header: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset(
                    'assets/brand/event_logo.png',
                    width: 26,
                    height: 26,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(FluentIcons.q_r_code, size: 22, color: AppTheme.primaryColor),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    branding.eventName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          selected: _selectedTabIndex,
          onChanged: (index) => setState(() => _selectedTabIndex = index),
          displayMode: PaneDisplayMode.auto,
          items: [
            PaneItem(
              icon: const Icon(FluentIcons.view_dashboard),
              title: const Text('Operations Dashboard'),
              body: DashboardView(onNavigateTab: (idx) => setState(() => _selectedTabIndex = idx)),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.group),
              title: const Text('Participants & Passes'),
              body: const ParticipantListView(),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.q_r_code),
              title: const Text('Bulk QR Generator'),
              body: const BulkGenerationView(),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.mail),
              title: const Text('Email Dispatch Queue'),
              body: const DeliveryQueueView(),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.history),
              title: const Text('Delivery History & Reports'),
              body: const EmailHistoryView(),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.diagnostic),
              title: const Text('Diagnostic Logs'),
              body: const LogsView(),
            ),
          ],
          footerItems: [
            PaneItem(
              icon: const Icon(FluentIcons.settings),
              title: const Text('Settings & Branding'),
              body: const SettingsView(),
            ),
            PaneItemAction(
              icon: const Icon(FluentIcons.lock),
              title: const Text('Lock Session'),
              onTap: widget.onLockRequested,
            ),
          ],
        ),
      ),
    );
  }
}
