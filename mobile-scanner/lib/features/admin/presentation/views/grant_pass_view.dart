import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/supabase_rest_client.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/local_scan_audit_service.dart';
import '../../../../core/services/device_info_service.dart';
import '../../../../core/services/haptic_service.dart';
import 'live_monitor_view.dart';

class GrantPassView extends ConsumerStatefulWidget {
  const GrantPassView({super.key});

  @override
  ConsumerState<GrantPassView> createState() => _GrantPassViewState();
}

class _GrantPassViewState extends ConsumerState<GrantPassView> {
  String? _selectedEventId;
  String _selectedEventName = '';
  final TextEditingController _searchController = TextEditingController();
  List<ParticipantsTableData> _searchResults = [];
  bool _isSearching = false;
  bool _isProcessing = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Core enrollment logic: offline-first SQLite + outbox queue + online Supabase
  Future<void> _enrollParticipant(String regId, {String? studentName}) async {
    final cleanId = regId.trim().toUpperCase();
    if (_selectedEventId == null) {
      _showErrorFeedback('Please select a target Event/Pass first!');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final db = ref.read(databaseProvider);
      final supabase = SupabaseRestClient();

      // 1. Enqueue in Outbox Queue locally so it is guaranteed safe offline
      final payload = {
        'registrationId': cleanId,
        'eventId': _selectedEventId,
        'registrationType': 'INDIVIDUAL',
        'status': 'CONFIRMED',
      };
      await db.enqueueSyncItem('REGISTRATION', jsonEncode(payload));

      // 2. Also record in local CSV audit
      await LocalScanAuditService().recordScan(
        registrationId: cleanId,
        name: studentName ?? 'Enrolled Student',
        college: 'Admin Search Enrollment',
        eventId: _selectedEventId!,
        scannedBy: 'ADMIN',
        deviceId: 'LOCAL',
        scanMode: 'ADMIN_SEARCH',
        status: 'ENROLLED',
        message: 'Registered for $_selectedEventName',
      );

      // 3. Attempt direct Supabase upsert asynchronously if online
      try {
        if (_selectedEventId == 'EVT-FOOD-COUPON') {
          await supabase.upsertTable('events', data: {
            'event_id': 'EVT-FOOD-COUPON',
            'name': 'Food Coupon Pass',
            'category': 'Food & Beverage',
            'event_type': 'SYSTEM',
            'lifecycle_state': 'SCANNING_OPEN',
          });
        }
        await supabase.upsertTable('registrations', data: {
          'registration_id': cleanId,
          'event_id': _selectedEventId,
          'registration_type': 'INDIVIDUAL',
          'status': 'CONFIRMED',
        }, onConflict: 'registration_id,event_id');
      } catch (_) {
        // If offline, it is already safely queued locally in Step 1!
      }

      await HapticService.lightPulse();
      _showSuccessFeedback('Pass Granted: $cleanId registered for $_selectedEventName!');
    } catch (e) {
      _showErrorFeedback('Enrollment failed: $e');
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _onSearchChanged(String val) async {
    if (val.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    final db = ref.read(databaseProvider);
    final matches = await db.searchParticipants(val);
    if (mounted) {
      setState(() {
        _searchResults = matches;
        _isSearching = false;
      });
    }
  }

  /// Register completely new walk-in student on the spot
  void _showNewWalkInDialog() {
    if (_selectedEventId == null) {
      _showErrorFeedback('Please choose a target Event first!');
      return;
    }

    final nameCtrl = TextEditingController();
    final schoolCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surfaceColor,
          title: Text(
            'New Walk-in: $_selectedEventName',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Student Full Name *'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: schoolCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'School / Institution *'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Phone Number (Optional)'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (formKey.currentState?.validate() ?? false) {
                        setDialogState(() => isSaving = true);
                        try {
                          final name = nameCtrl.text.trim();
                          final school = schoolCtrl.text.trim();
                          final phone = phoneCtrl.text.trim();

                          // Globally unique collision-resistant ID combining device identity and UUID
                          final telemetry = await DeviceInfoService().getDeviceTelemetry();
                          final cleanDev = telemetry.deviceId.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
                          final devPrefix = cleanDev.length >= 4 ? cleanDev.substring(0, 4) : cleanDev.padRight(4, 'X');
                          final uniqueUuid = const Uuid().v4().replaceAll('-', '').substring(0, 12).toUpperCase();
                          final spotId = 'SPOT-$devPrefix-$uniqueUuid';

                          final db = ref.read(databaseProvider);

                          // Insert participant locally
                          await db.into(db.participantsTable).insertOnConflictUpdate(
                                ParticipantsTableCompanion.insert(
                                  registrationId: spotId,
                                  name: name,
                                  college: school,
                                  phone: Value(phone),
                                  isVerified: const Value(true),
                                ),
                              );

                          // Enqueue participant insertion for safe offline outbox synchronization
                          final participantPayload = {
                            'registrationId': spotId,
                            'name': name,
                            'college': school,
                            'phone': phone.isNotEmpty ? phone : 'NA',
                            'gender': 'Other',
                            'course': 'On-Spot',
                            'semester': '1',
                          };
                          await db.enqueueSyncItem('PARTICIPANT', jsonEncode(participantPayload));

                          // Attempt immediate direct cloud sync if online
                          final supabase = SupabaseRestClient();
                          try {
                            await supabase.upsertTable('participants', data: {
                              'registration_id': spotId,
                              'name': name,
                              'college': school,
                              'phone': phone.isNotEmpty ? phone : null,
                              'is_verified': true,
                              'role': 'PARTICIPANT',
                            }, onConflict: 'registration_id');
                          } catch (_) {
                            // Offline safe via outbox queue
                          }

                          // Now enroll them directly in the target event
                          await _enrollParticipant(spotId, studentName: name);

                          Navigator.pop(ctx);
                          _showSuccessFeedback('Walk-in Enrolled! ID: $spotId');
                        } catch (e) {
                          setDialogState(() => isSaving = false);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(backgroundColor: AppTheme.statusErrorBg, content: Text('Error: $e')),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
              child: isSaving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : const Text('ENROLL NOW', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessFeedback(String msg) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 2000),
        backgroundColor: AppTheme.statusSuccessBg,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: AppTheme.statusSuccessFg, width: 1),
        ),
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: AppTheme.statusSuccessFg, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                msg,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.statusSuccessFg),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorFeedback(String msg) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 2000),
        backgroundColor: AppTheme.statusErrorBg,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: AppTheme.statusErrorFg, width: 1),
        ),
        content: Row(
          children: [
            const Icon(Icons.cancel_outlined, color: AppTheme.statusErrorFg, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                msg,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.statusErrorFg),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateEventDialog() {
    final formKey = GlobalKey<FormState>();
    final idController = TextEditingController();
    final nameController = TextEditingController();
    String category = 'On Spot';
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surfaceColor,
          title: const Text('Create On-Spot Event', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: idController,
                    decoration: const InputDecoration(
                      labelText: 'Event ID (e.g. EVT-SPOT-CODE)',
                      hintText: 'Must be unique',
                    ),
                    style: const TextStyle(color: Colors.white),
                    validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Event Name (e.g. Coding Battle)'),
                    style: const TextStyle(color: Colors.white),
                    validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: category,
                    dropdownColor: AppTheme.surfaceColor,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: const [
                      DropdownMenuItem(value: 'On Spot', child: Text('On Spot')),
                      DropdownMenuItem(value: 'Technical', child: Text('Technical')),
                      DropdownMenuItem(value: 'Creative', child: Text('Creative')),
                      DropdownMenuItem(value: 'Cultural', child: Text('Cultural')),
                      DropdownMenuItem(value: 'Gaming', child: Text('Gaming')),
                      DropdownMenuItem(value: 'Other', child: Text('Other')),
                    ],
                    onChanged: (val) {
                      if (val != null) category = val;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('CANCEL', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (formKey.currentState?.validate() ?? false) {
                        setDialogState(() => isSaving = true);
                        final eventId = idController.text.trim();
                        final eventName = nameController.text.trim();
                        final supabase = SupabaseRestClient();

                        try {
                          await supabase.upsertTable('events', data: {
                            'event_id': eventId,
                            'name': eventName,
                            'category': category,
                            'event_type': 'SINGLE',
                            'lifecycle_state': 'REGISTRATION_OPEN',
                          });

                          ref.invalidate(liveEventsProvider);
                          if (mounted) {
                            setState(() {
                              _selectedEventId = eventId;
                              _selectedEventName = eventName;
                            });
                          }
                          Navigator.pop(ctx);
                          _showSuccessFeedback('Event "$eventName" created successfully!');
                        } catch (e) {
                          setDialogState(() => isSaving = false);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(backgroundColor: AppTheme.statusErrorBg, content: Text('Failed: $e')),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
              child: isSaving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : const Text('CREATE', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(liveEventsProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Admin Registration & Spot Passes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: _showCreateEventDialog,
            icon: const Icon(Icons.add, size: 16, color: AppTheme.primaryColor),
            label: const Text('New Event', style: TextStyle(color: AppTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Choose Target Event / Pass Dropdown
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderColor.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        '1. SELECT TARGET EVENT OR PASS',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryColor, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 10),
                      eventsAsync.when(
                        loading: () => const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                        error: (err, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('Could not load events: $err', style: const TextStyle(color: AppTheme.statusErrorFg, fontSize: 12)),
                            const SizedBox(height: 6),
                            OutlinedButton.icon(
                              onPressed: () => ref.invalidate(liveEventsProvider),
                              icon: const Icon(Icons.refresh, size: 14, color: AppTheme.primaryColor),
                              label: const Text('Retry', style: TextStyle(color: AppTheme.primaryColor, fontSize: 12)),
                            ),
                          ],
                        ),
                        data: (events) {
                          if (events.isEmpty) {
                            return const Text('No events found in Supabase.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12));
                          }
                          final dropdownItems = [
                            {'event_id': 'EVT-FOOD-COUPON', 'name': '🍔 Food Coupon Pass'},
                            ...events.map((e) => {
                                  'event_id': e['event_id'],
                                  'name': '🏆 ${e['name']}',
                                }),
                          ];

                          return DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: _selectedEventId,
                            dropdownColor: AppTheme.surfaceColor,
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                            decoration: const InputDecoration(
                              labelText: 'Choose Target Pass / Event',
                              labelStyle: TextStyle(color: Colors.white60, fontSize: 12),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(),
                            ),
                            items: dropdownItems.map((e) {
                              return DropdownMenuItem<String>(
                                value: e['event_id'] as String,
                                child: Text(e['name'] as String, overflow: TextOverflow.ellipsis),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                final match = dropdownItems.firstWhere((e) => e['event_id'] == val);
                                setState(() {
                                  _selectedEventId = val;
                                  _selectedEventName = match['name']!.replaceAll('🍔 ', '').replaceAll('🏆 ', '');
                                });
                              }
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _showNewWalkInDialog,
                              icon: const Icon(Icons.person_add, size: 16, color: Colors.black),
                              label: const Text(
                                '+ CREATE NEW WALK-IN REGISTRATION',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 2. Search Existing Participants
                const Text(
                  '2. SEARCH & ENROLL EXISTING PARTICIPANTS',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70, letterSpacing: 0.5),
                ),
                const SizedBox(height: 8),

                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search by Name, College, Reg ID, or Phone...',
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                    prefixIcon: const Icon(Icons.search, color: AppTheme.primaryColor),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.white54, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppTheme.surfaceColor,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  ),
                  onChanged: _onSearchChanged,
                ),

                const SizedBox(height: 12),

                // Search Results List
                Expanded(
                  child: _isSearching
                      ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
                      : _searchResults.isEmpty
                          ? Center(
                              child: Text(
                                _searchController.text.trim().isEmpty
                                    ? 'Search a registered student above to grant a pass or enroll.'
                                    : 'No matching participants found.',
                                style: const TextStyle(color: Colors.white38, fontSize: 13),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _searchResults.length,
                              separatorBuilder: (_, __) => const Divider(color: Colors.white12, height: 1),
                              itemBuilder: (context, i) {
                                final p = _searchResults[i];
                                return Container(
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.white10),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    title: Text(p.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                                    subtitle: Text(
                                      '${p.college} • ID: ${p.registrationId}',
                                      style: const TextStyle(color: Colors.white60, fontSize: 12),
                                    ),
                                    trailing: ElevatedButton(
                                      onPressed: () => _enrollParticipant(p.registrationId, studentName: p.name),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.primaryColor,
                                        foregroundColor: Colors.black,
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                      ),
                                      child: const Text('ENROLL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    ),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),

          // Processing Indicator
          if (_isProcessing)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.5),
                child: const Center(
                  child: CircularProgressIndicator(color: AppTheme.primaryColor),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
