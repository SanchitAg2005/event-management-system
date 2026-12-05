import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/supabase_rest_client.dart';
import 'live_monitor_view.dart';

final volunteersListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final supabase = SupabaseRestClient();
  final resp = await supabase.queryTable('volunteers', queryParameters: {
    'select': 'volunteer_id, name, assigned_event_id, active_device_id, last_login_at, is_active',
    'volunteer_id': 'neq.SYSTEM_DELETED',
    'order': 'volunteer_id.asc',
  });
  if (resp.data is List) {
    return List<Map<String, dynamic>>.from(resp.data);
  }
  return [];
});

class VolunteerControlView extends ConsumerStatefulWidget {
  const VolunteerControlView({super.key});

  @override
  ConsumerState<VolunteerControlView> createState() => _VolunteerControlViewState();
}

class _VolunteerControlViewState extends ConsumerState<VolunteerControlView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _clearVolunteerSession(BuildContext context, WidgetRef ref, String volunteerId) async {
    final supabase = SupabaseRestClient();
    try {
      await supabase.updateTable(
        'volunteers',
        data: {
          'active_session_token': null,
          'active_device_id': null,
        },
        queryParameters: {
          'volunteer_id': 'eq.$volunteerId',
        },
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.statusSuccessBg,
            content: Text('✓ Cleared device session for $volunteerId'),
          ),
        );
        ref.invalidate(volunteersListProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: AppTheme.statusErrorBg, content: Text('Failed to clear session: $e')),
        );
      }
    }
  }

  Future<void> _toggleVolunteerStatus(BuildContext context, WidgetRef ref, String volunteerId, bool currentStatus) async {
    final supabase = SupabaseRestClient();
    try {
      await supabase.updateTable(
        'volunteers',
        data: {
          'is_active': !currentStatus,
        },
        queryParameters: {
          'volunteer_id': 'eq.$volunteerId',
        },
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.statusSuccessBg,
            content: Text('✓ Updated status for $volunteerId'),
          ),
        );
        ref.invalidate(volunteersListProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: AppTheme.statusErrorBg, content: Text('Failed to update status: $e')),
        );
      }
    }
  }

  Future<void> _deleteVolunteer(BuildContext context, WidgetRef ref, String volunteerId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: const Text('Delete Volunteer Account', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to permanently delete volunteer "$volunteerId"? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusErrorFg),
            child: const Text('DELETE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final supabase = SupabaseRestClient();
    try {
      // 1. Reassign any attendance scans made by this volunteer to the SYSTEM_DELETED fallback
      try {
        await supabase.updateTable(
          'attendance',
          data: {'scanned_by': 'SYSTEM_DELETED'},
          queryParameters: {'scanned_by': 'eq.$volunteerId'},
        );
      } catch (_) {}

      // 2. Reassign any winner declarations made by this volunteer to the SYSTEM_DELETED fallback
      try {
        await supabase.updateTable(
          'winners',
          data: {'declared_by': 'SYSTEM_DELETED'},
          queryParameters: {'declared_by': 'eq.$volunteerId'},
        );
      } catch (_) {}

      // 3. Delete the volunteer record cleanly
      await supabase.deleteFromTable(
        'volunteers',
        queryParameters: {
          'volunteer_id': 'eq.$volunteerId',
        },
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.statusSuccessBg,
            content: Text('✓ Volunteer $volunteerId deleted successfully'),
          ),
        );
        ref.invalidate(volunteersListProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.statusErrorBg,
            content: Text('Failed to delete volunteer: $e'),
          ),
        );
      }
    }
  }


  Future<void> _resetPassword(BuildContext context, String volunteerId) async {
    final passwordController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: Text('Reset Password for $volunteerId'),
        content: TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'New Password'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
            child: const Text('CONFIRM', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm != true || passwordController.text.trim().isEmpty) return;

    final supabase = SupabaseRestClient();
    try {
      await supabase.updateTable(
        'volunteers',
        data: {
          'password_hash': passwordController.text.trim(),
        },
        queryParameters: {
          'volunteer_id': 'eq.$volunteerId',
        },
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: AppTheme.statusSuccessBg, content: Text('✓ Password reset for $volunteerId')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: AppTheme.statusErrorBg, content: Text('Failed to reset password: $e')),
        );
      }
    }
  }

  Future<void> _assignEvent(
    BuildContext context,
    WidgetRef ref,
    String volunteerId,
    String? eventId,
    List<Map<String, dynamic>> allVolunteers,
  ) async {
    final supabase = SupabaseRestClient();

    if (eventId != null && eventId != 'UNASSIGNED') {
      // Rule constraint check: One Event = One Volunteer
      final isAlreadyAssigned = allVolunteers.any((v) =>
          v['assigned_event_id'] == eventId &&
          v['volunteer_id'] != volunteerId &&
          (v['is_active'] as bool? ?? true));

      if (isAlreadyAssigned) {
        final currentVol = allVolunteers.firstWhere((v) => v['assigned_event_id'] == eventId);
        final currentVolName = (currentVol['name'] as String? ?? '').split('|').first.trim();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.statusErrorBg,
            content: Text(
              'Cannot assign event: Already assigned to active volunteer $currentVolName (${currentVol['volunteer_id']})',
            ),
          ),
        );
        return;
      }
    }

    try {
      await supabase.updateTable(
        'volunteers',
        data: {
          'assigned_event_id': eventId == 'UNASSIGNED' ? null : eventId,
          'active_session_token': null,
          'active_device_id': null, // Force clean downloads on reassignment
        },
        queryParameters: {
          'volunteer_id': 'eq.$volunteerId',
        },
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.statusSuccessBg,
            content: Text('✓ Duty updated for $volunteerId (Session Reset)'),
          ),
        );
        ref.invalidate(volunteersListProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: AppTheme.statusErrorBg, content: Text('Failed to assign event: $e')),
        );
      }
    }
  }

  void _showAddVolunteerDialog(BuildContext context, WidgetRef ref) {
    final idController = TextEditingController();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final passwordController = TextEditingController(text: 'changeme123');
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Create Volunteer Credentials',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Create login credentials. Event duty can be assigned directly from their card after creation.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: idController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Volunteer ID / Username',
                      hintText: 'e.g. VOL-001',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'e.g. Rahul Sharma',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      hintText: 'e.g. +91 9876543210',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      hintText: 'e.g. changeme123',
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            final volId = idController.text.trim().toUpperCase();
                            final rawName = nameController.text.trim();
                            final rawPhone = phoneController.text.trim();
                            final volPass = passwordController.text.trim();

                            if (volId.isEmpty || rawName.isEmpty || rawPhone.isEmpty || volPass.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please fill all fields')),
                              );
                              return;
                            }

                            // Safe concatenation scheme to store phone without table migration
                            final volName = '$rawName | $rawPhone';

                            setSheetState(() => isSaving = true);
                            final supabase = SupabaseRestClient();

                            try {
                              await supabase.upsertTable(
                                'volunteers',
                                data: {
                                  'volunteer_id': volId,
                                  'name': volName,
                                  'password_hash': volPass,
                                  'assigned_event_id': null,
                                  'is_active': true,
                                },
                                onConflict: 'volunteer_id',
                              );

                              if (context.mounted) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: AppTheme.statusSuccessBg,
                                    content: Text('✓ Volunteer $volId registered!'),
                                  ),
                                );
                                ref.invalidate(volunteersListProvider);
                              }
                            } catch (e) {
                              setSheetState(() => isSaving = false);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: AppTheme.statusErrorBg,
                                    content: Text('Failed to add volunteer: $e'),
                                  ),
                                );
                              }
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: isSaving
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                        : const Text('CREATE VOLUNTEER ACCOUNT', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAssignEventSheet(
    BuildContext context,
    WidgetRef ref,
    String volunteerId,
    String? currentEventId,
    List<Map<String, dynamic>> allVolunteers,
    List<Map<String, dynamic>> allEvents,
  ) {
    String selectedEvent = currentEventId ?? 'UNASSIGNED';

    final items = [
      {'event_id': 'UNASSIGNED', 'name': 'UNASSIGNED - No Duty', 'category': 'General'},
      {'event_id': 'CAMPUS_ENTRY', 'name': 'Campus Entry (Male & Female Gates)', 'category': 'Entry Gate'},
      {'event_id': 'EVT-ENTRY-MALE', 'name': 'Campus Entry (Male Gate)', 'category': 'Entry Gate'},
      {'event_id': 'EVT-ENTRY-FEMALE', 'name': 'Campus Entry (Female Gate)', 'category': 'Entry Gate'},
      ...allEvents,
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Assign Event: $volunteerId',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedEvent,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Choose Target Duty'),
                  items: items.map((e) {
                    final id = e['event_id'] as String;
                    final name = e['name'] as String? ?? id;
                    final cat = e['category'] as String? ?? 'General';
                    return DropdownMenuItem(
                      value: id,
                      child: Text('$name ($id) • $cat', style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setSheetState(() => selectedEvent = val);
                    }
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await _assignEvent(context, ref, volunteerId, selectedEvent, allVolunteers);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('CONFIRM ASSIGNMENT', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final volunteersAsync = ref.watch(volunteersListProvider);
    final eventsAsync = ref.watch(liveEventsProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddVolunteerDialog(context, ref),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.person_add),
        label: const Text('ADD VOLUNTEER', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search Volunteer ID, Name, Phone, Duty...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: volunteersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: AppTheme.statusErrorFg),
                      const SizedBox(height: 12),
                      Text('Error loading volunteers: $err', style: const TextStyle(color: AppTheme.textSecondary), textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(volunteersListProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (volunteers) {
                final query = _searchController.text.trim().toLowerCase();
                final filtered = query.isEmpty
                    ? volunteers
                    : volunteers.where((vol) {
                        final vId = (vol['volunteer_id'] ?? '').toString().toLowerCase();
                        final vName = (vol['name'] ?? '').toString().toLowerCase();
                        final vEvent = (vol['assigned_event_id'] ?? '').toString().toLowerCase();
                        return vId.contains(query) || vName.contains(query) || vEvent.contains(query);
                      }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.people_outline, size: 64, color: AppTheme.textMuted),
                        const SizedBox(height: 12),
                        Text(
                          volunteers.isEmpty ? 'No volunteers registered yet' : 'No matching volunteers found',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                        ),
                        if (volunteers.isEmpty) ...[
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => _showAddVolunteerDialog(context, ref),
                            icon: const Icon(Icons.add),
                            label: const Text('Create First Volunteer'),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 80),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final vol = filtered[index];
                    final volId = vol['volunteer_id'] ?? 'VOL';
                    final rawName = vol['name'] ?? 'Volunteer';
                    
                    // De-concatenate name and phone
                    final nameParts = rawName.toString().split('|');
                    final name = nameParts[0].trim();
                    final phone = nameParts.length > 1 ? nameParts[1].trim() : 'No Phone Added';

                    final eventId = vol['assigned_event_id'] as String? ?? 'UNASSIGNED';
                    final deviceId = vol['active_device_id'] as String?;
                    final isActive = vol['is_active'] as bool? ?? true;
                    final hasActiveDevice = deviceId != null && deviceId.isNotEmpty;

              return Card(
                color: AppTheme.surfaceColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppTheme.borderColor),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: hasActiveDevice ? AppTheme.primaryColor.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.2),
                            child: Icon(
                              hasActiveDevice ? Icons.phone_android : Icons.phone_disabled,
                              color: hasActiveDevice ? AppTheme.primaryColor : Colors.grey,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                                ),
                                Text(
                                  'Phone: $phone',
                                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'ID: $volId • Duty: $eventId',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: eventId == 'UNASSIGNED' ? AppTheme.statusErrorFg : AppTheme.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isActive ? AppTheme.statusSuccessBg : AppTheme.statusErrorBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isActive ? 'ACTIVE' : 'DEACTIVATED',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isActive ? AppTheme.statusSuccessFg : AppTheme.statusErrorFg,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        hasActiveDevice ? 'Device Bound: $deviceId' : 'No Active Device Session',
                        style: TextStyle(
                          fontSize: 12,
                          color: hasActiveDevice ? AppTheme.primaryColor : AppTheme.textMuted,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const Divider(height: 20, color: AppTheme.borderColor),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          eventsAsync.when(
                            loading: () => const SizedBox(),
                            error: (_, __) => const SizedBox(),
                            data: (events) => OutlinedButton.icon(
                              onPressed: () => _showAssignEventSheet(context, ref, volId, eventId == 'UNASSIGNED' ? null : eventId, volunteers, events),
                              icon: const Icon(Icons.assignment_ind_outlined, size: 14),
                              label: const Text('Assign Duty', style: TextStyle(fontSize: 11)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                side: const BorderSide(color: AppTheme.primaryColor),
                                foregroundColor: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              TextButton.icon(
                                onPressed: () => _resetPassword(context, volId),
                                icon: const Icon(Icons.vpn_key_outlined, size: 14, color: AppTheme.textSecondary),
                                label: const Text('Reset PW', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _toggleVolunteerStatus(context, ref, volId, isActive),
                                icon: Icon(isActive ? Icons.block : Icons.check_circle, size: 14, color: isActive ? AppTheme.statusErrorFg : AppTheme.statusSuccessFg),
                                label: Text(
                                  isActive ? 'Deactivate' : 'Activate',
                                  style: TextStyle(color: isActive ? AppTheme.statusErrorFg : AppTheme.statusSuccessFg, fontSize: 11),
                                ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _deleteVolunteer(context, ref, volId),
                                icon: const Icon(Icons.delete_outline, size: 14, color: AppTheme.statusErrorFg),
                                label: const Text('Delete', style: TextStyle(color: AppTheme.statusErrorFg, fontSize: 11)),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                              if (hasActiveDevice) ...[
                                FilledButton.icon(
                                  onPressed: () => _clearVolunteerSession(context, ref, volId),
                                  icon: const Icon(Icons.logout, size: 12),
                                  label: const Text('Reset Session', style: TextStyle(fontSize: 10)),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.statusErrorFg,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
          ),
        ],
      ),
    );
  }
}
