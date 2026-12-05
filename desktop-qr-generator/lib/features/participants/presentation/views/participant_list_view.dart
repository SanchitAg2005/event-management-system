import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_management_software/core/theme/app_theme.dart';
import 'package:qr_management_software/features/participants/domain/entities/participant.dart';
import 'package:qr_management_software/features/participants/presentation/bloc/participant_bloc.dart';
import 'package:qr_management_software/features/participants/presentation/views/participant_detail_pane.dart';
import 'package:qr_management_software/features/qr_generator/infrastructure/isolate_qr_worker.dart';
import 'package:qr_management_software/features/qr_generator/presentation/views/bulk_generation_dialog.dart';
import 'package:qr_management_software/features/delivery/presentation/bloc/delivery_bloc.dart';

class ParticipantListView extends StatefulWidget {
  const ParticipantListView({super.key});

  @override
  State<ParticipantListView> createState() => _ParticipantListViewState();
}

class _ParticipantListViewState extends State<ParticipantListView> {
  final TextEditingController _searchController = TextEditingController();
  String _filterStatus = 'ALL'; // 'ALL', 'GENERATED', 'PENDING'

  @override
  void initState() {
    super.initState();
    context.read<ParticipantBloc>().add(const LoadParticipantsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParticipantBloc, ParticipantState>(
      builder: (context, state) {
        // Filter participants based on local tab filter
        List<Participant> displayList = state.filteredParticipants;
        if (_filterStatus == 'GENERATED') {
          displayList = displayList.where((p) => p.isQrGenerated).toList();
        } else if (_filterStatus == 'PENDING') {
          displayList = displayList.where((p) => !p.isQrGenerated).toList();
        }

        return ScaffoldPage(
          header: PageHeader(
            title: const Text('Registered Participants & QR Passes'),
            commandBar: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Button(
                  onPressed: () {
                    context.read<ParticipantBloc>().add(LoadParticipantsEvent(query: _searchController.text));
                  },
                  child: const Row(
                    children: [
                      Icon(FluentIcons.refresh, size: 14),
                      SizedBox(width: 6),
                      Text('Sync Atlas'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          content: Row(
            children: [
              // Main Table & Controls Area
              Expanded(
                child: Column(
                  children: [
                    // Search & Batch Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              // Search Input
                              Expanded(
                                child: TextBox(
                                  controller: _searchController,
                                  placeholder: 'Search by Registration ID, Name, Email, WhatsApp, or Institution...',
                                  prefix: const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 10),
                                    child: Icon(FluentIcons.search, size: 14),
                                  ),
                                  onChanged: (val) {
                                    context.read<ParticipantBloc>().add(SearchParticipantsEvent(val));
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Filter Toggle Buttons
                              ToggleButton(
                                checked: _filterStatus == 'ALL',
                                onChanged: (v) => setState(() => _filterStatus = 'ALL'),
                                child: Text('All (${state.totalCount})'),
                              ),
                              const SizedBox(width: 8),
                              ToggleButton(
                                checked: _filterStatus == 'GENERATED',
                                onChanged: (v) => setState(() => _filterStatus = 'GENERATED'),
                                child: Text('Generated (${state.generatedCount})'),
                              ),
                              const SizedBox(width: 8),
                              ToggleButton(
                                checked: _filterStatus == 'PENDING',
                                onChanged: (v) => setState(() => _filterStatus = 'PENDING'),
                                child: Text('Pending (${state.pendingCount})'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Batch Actions Bar (when items selected)
                          if (state.selectedCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceColor,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.4)),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryColor.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    '${state.selectedCount} participant(s) selected',
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                                  ),
                                  const Spacer(),
                                  FilledButton(
                                    onPressed: () {
                                      _launchBulkDialog(context, state.selectedParticipants, GenerationMode.selected);
                                    },
                                    child: const Row(
                                      children: [
                                        Icon(FluentIcons.q_r_code, size: 14),
                                        SizedBox(width: 6),
                                        Text('Generate Passes'),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Button(
                                    onPressed: () {
                                      context.read<DeliveryBloc>().add(PrintBadgesEvent(state.selectedParticipants));
                                    },
                                    child: const Row(
                                      children: [
                                        Icon(FluentIcons.print, size: 14),
                                        SizedBox(width: 6),
                                        Text('Print Badges'),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Button(
                                    onPressed: () {
                                      context.read<DeliveryBloc>().add(SendBulkEmailEvent(state.selectedParticipants));
                                    },
                                    child: const Row(
                                      children: [
                                        Icon(FluentIcons.mail, size: 14),
                                        SizedBox(width: 6),
                                        Text('Email Passes'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Table Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      decoration: const BoxDecoration(
                        color: AppTheme.cardColor,
                        border: Border(
                          top: BorderSide(color: AppTheme.borderColor),
                          bottom: BorderSide(color: AppTheme.borderColor),
                        ),
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            checked: state.selectedCount > 0 && state.selectedCount == displayList.length,
                            onChanged: (val) {
                              context.read<ParticipantBloc>().add(SelectAllParticipantsEvent(val ?? false));
                            },
                          ),
                          const SizedBox(width: 16),
                          const SizedBox(width: 110, child: Text('REG ID', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary))),
                          const Expanded(flex: 3, child: Text('PARTICIPANT NAME', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary))),
                          const Expanded(flex: 3, child: Text('INSTITUTION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary))),
                          const SizedBox(width: 90, child: Text('EVENTS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary))),
                          const SizedBox(width: 110, child: Text('QR PASS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary))),
                        ],
                      ),
                    ),

                    // Table Rows
                    Expanded(
                      child: state.status == ParticipantStatus.loading
                          ? const Center(child: ProgressRing())
                          : displayList.isEmpty
                              ? const Center(child: Text('No participants found matching your criteria.'))
                              : ListView.separated(
                                  itemCount: displayList.length,
                                  separatorBuilder: (_, __) => const Divider(style: DividerThemeData(thickness: 0.5)),
                                  itemBuilder: (context, index) {
                                    final p = displayList[index];
                                    final isSelected = state.selectedRegistrationIds.contains(p.registrationId);
                                    final isFocused = state.selectedDetailParticipant?.registrationId == p.registrationId;

                                    return ListTile.selectable(
                                      selected: isFocused,
                                      selectionMode: ListTileSelectionMode.single,
                                      onPressed: () {
                                        context.read<ParticipantBloc>().add(SelectParticipantDetailEvent(p));
                                      },
                                      title: Row(
                                        children: [
                                          Checkbox(
                                            checked: isSelected,
                                            onChanged: (_) {
                                              context.read<ParticipantBloc>().add(ToggleSelectParticipantEvent(p.registrationId));
                                            },
                                          ),
                                          const SizedBox(width: 16),
                                          SizedBox(
                                            width: 110,
                                            child: Text(
                                              p.registrationId,
                                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                                                Text(p.email, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Text(p.institution, style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                                          ),
                                          SizedBox(
                                            width: 90,
                                            child: Text('${p.enrolledEvents.length} enrolled', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                          ),
                                          SizedBox(
                                            width: 110,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: p.isQrGenerated ? AppTheme.statusSuccessBg : AppTheme.statusWarningBg,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                p.isQrGenerated ? 'GENERATED' : 'PENDING',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: p.isQrGenerated ? AppTheme.statusSuccessFg : AppTheme.statusWarningFg,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),

              // Side Inspector Pane (when participant selected)
              if (state.selectedDetailParticipant != null)
                ParticipantDetailPane(
                  participant: state.selectedDetailParticipant!,
                  onClose: () {
                    context.read<ParticipantBloc>().add(const SelectParticipantDetailEvent(null));
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _launchBulkDialog(BuildContext context, List<Participant> targetList, GenerationMode mode) {
    showDialog(
      context: context,
      builder: (ctx) => BulkGenerationDialog(
        participants: targetList,
        mode: mode,
      ),
    );
  }
}
