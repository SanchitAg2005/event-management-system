import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/supabase_rest_client.dart';
import 'live_monitor_view.dart';

class EventLifecycleView extends ConsumerStatefulWidget {
  const EventLifecycleView({super.key});

  @override
  ConsumerState<EventLifecycleView> createState() => _EventLifecycleViewState();
}

class _EventLifecycleViewState extends ConsumerState<EventLifecycleView> {
  String _searchQuery = '';
  bool _isSaving = false;

  Future<void> _toggleScanning(String eventId, bool enable) async {
    final supabase = SupabaseRestClient();
    final newState = enable ? 'SCANNING_OPEN' : 'SCANNING_CLOSED';
    final messenger = ScaffoldMessenger.of(context);

    try {
      await supabase.updateTable(
        'events',
        data: {
          'lifecycle_state': newState,
          'updated_at': DateTime.now().toIso8601String(),
        },
        queryParameters: {
          'event_id': 'eq.$eventId',
        },
      );
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.statusSuccessBg,
          content: Text('✓ ${enable ? "Enabled" : "Disabled"} scanning for $eventId'),
        ),
      );
      ref.invalidate(liveEventsProvider);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(backgroundColor: AppTheme.statusErrorBg, content: Text('Failed to update event: $e')),
      );
    }
  }

  void _showCreateEventDialog() {
    final idController = TextEditingController();
    final nameController = TextEditingController();
    final categoryController = TextEditingController();
    String eventType = 'COMPETITION';
    final messenger = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      builder: (ctx) {
        final navigator = Navigator.of(ctx);
        return StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            backgroundColor: AppTheme.surfaceColor,
            title: const Text('Create New Event'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: idController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: 'Event ID', hintText: 'e.g. EVT-050'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Event Name', hintText: 'e.g. BugHunt'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: categoryController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Category', hintText: 'e.g. Coding'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: eventType,
                    decoration: const InputDecoration(labelText: 'Event Type'),
                    items: const [
                      DropdownMenuItem(value: 'COMPETITION', child: Text('COMPETITION')),
                      DropdownMenuItem(value: 'WORKSHOP', child: Text('WORKSHOP')),
                      DropdownMenuItem(value: 'TALK', child: Text('TALK')),
                      DropdownMenuItem(value: 'ENTRY_GATE', child: Text('ENTRY_GATE')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => eventType = val);
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: _isSaving ? null : () => navigator.pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        final id = idController.text.trim().toUpperCase();
                        final name = nameController.text.trim();
                        final cat = categoryController.text.trim();

                        if (id.isEmpty || name.isEmpty || cat.isEmpty) {
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Please fill all fields')),
                          );
                          return;
                        }

                        setDialogState(() => _isSaving = true);
                        final supabase = SupabaseRestClient();
                        try {
                          await supabase.upsertTable(
                            'events',
                            data: {
                              'event_id': id,
                              'name': name,
                              'category': cat,
                              'event_type': eventType,
                              'lifecycle_state': 'SCANNING_OPEN',
                              'updated_at': DateTime.now().toIso8601String(),
                            },
                            onConflict: 'event_id',
                          );
                          navigator.pop();
                          messenger.showSnackBar(
                            SnackBar(backgroundColor: AppTheme.statusSuccessBg, content: Text('✓ Created Event $name')),
                          );
                          ref.invalidate(liveEventsProvider);
                        } catch (e) {
                          setDialogState(() => _isSaving = false);
                          messenger.showSnackBar(
                            SnackBar(backgroundColor: AppTheme.statusErrorBg, content: Text('Creation Failed: $e')),
                          );
                        } finally {
                          setDialogState(() => _isSaving = false);
                        }
                      },
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                child: _isSaving
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                    : const Text('CREATE', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditEventDialog(Map<String, dynamic> event) {
    final eventId = event['event_id'] as String;
    final nameController = TextEditingController(text: event['name']);
    final categoryController = TextEditingController(text: event['category']);
    String eventType = event['event_type'] ?? 'COMPETITION';
    final messenger = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      builder: (ctx) {
        final navigator = Navigator.of(ctx);
        return StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            backgroundColor: AppTheme.surfaceColor,
            title: Text('Edit Event: $eventId'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Event Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: categoryController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: eventType,
                    decoration: const InputDecoration(labelText: 'Event Type'),
                    items: const [
                      DropdownMenuItem(value: 'COMPETITION', child: Text('COMPETITION')),
                      DropdownMenuItem(value: 'WORKSHOP', child: Text('WORKSHOP')),
                      DropdownMenuItem(value: 'TALK', child: Text('TALK')),
                      DropdownMenuItem(value: 'ENTRY_GATE', child: Text('ENTRY_GATE')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => eventType = val);
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: _isSaving ? null : () => navigator.pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        final name = nameController.text.trim();
                        final cat = categoryController.text.trim();

                        if (name.isEmpty || cat.isEmpty) {
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Please fill all fields')),
                          );
                          return;
                        }

                        setDialogState(() => _isSaving = true);
                        final supabase = SupabaseRestClient();
                        try {
                          await supabase.updateTable(
                            'events',
                            data: {
                              'name': name,
                              'category': cat,
                              'event_type': eventType,
                              'updated_at': DateTime.now().toIso8601String(),
                            },
                            queryParameters: {
                              'event_id': 'eq.$eventId',
                            },
                          );
                          navigator.pop();
                          messenger.showSnackBar(
                            SnackBar(backgroundColor: AppTheme.statusSuccessBg, content: Text('✓ Updated Event: $name')),
                          );
                          ref.invalidate(liveEventsProvider);
                        } catch (e) {
                          setDialogState(() => _isSaving = false);
                          messenger.showSnackBar(
                            SnackBar(backgroundColor: AppTheme.statusErrorBg, content: Text('Update Failed: $e')),
                          );
                        } finally {
                          setDialogState(() => _isSaving = false);
                        }
                      },
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                child: _isSaving
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                    : const Text('SAVE', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(liveEventsProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateEventDialog,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('CREATE EVENT', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Search Input Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Search event by name, ID or category...',
                prefixIcon: Icon(Icons.search, color: AppTheme.textSecondary),
              ),
            ),
          ),

          // Events List
          Expanded(
            child: eventsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
              error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: AppTheme.statusErrorFg))),
              data: (events) {
                final filtered = events.where((e) {
                  final name = (e['name'] ?? '').toString().toLowerCase();
                  final id = (e['event_id'] ?? '').toString().toLowerCase();
                  final cat = (e['category'] ?? '').toString().toLowerCase();
                  return name.contains(_searchQuery) || id.contains(_searchQuery) || cat.contains(_searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No matching events found', style: TextStyle(color: AppTheme.textMuted)));
                }

                return ListView.separated(
                  padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final eventId = item['event_id'] as String;
                    final name = item['name'] as String? ?? eventId;
                    final cat = item['category'] as String? ?? 'General';
                    final currentState = item['lifecycle_state'] as String? ?? 'SCANNING_OPEN';
                    final isScanningOpen = currentState == 'SCANNING_OPEN';

                    return Card(
                      color: AppTheme.surfaceColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppTheme.borderColor),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                                  ),
                                  Text(
                                    'ID: $eventId • Category: $cat',
                                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isScanningOpen
                                          ? AppTheme.statusSuccessBg
                                          : AppTheme.statusErrorBg,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      isScanningOpen ? 'SCANNING ENABLED' : 'SCANNING DISABLED',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: isScanningOpen ? AppTheme.statusSuccessFg : AppTheme.statusErrorFg,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: isScanningOpen,
                              activeThumbColor: AppTheme.primaryColor,
                              onChanged: (val) => _toggleScanning(eventId, val),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: AppTheme.textSecondary),
                              onPressed: () => _showEditEventDialog(item),
                              tooltip: 'Edit Event',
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
