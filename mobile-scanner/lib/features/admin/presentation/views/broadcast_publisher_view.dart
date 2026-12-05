import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/supabase_rest_client.dart';
import '../../../notifications/presentation/views/notifications_view.dart';

class BroadcastPublisherView extends ConsumerStatefulWidget {
  const BroadcastPublisherView({super.key});

  @override
  ConsumerState<BroadcastPublisherView> createState() => _BroadcastPublisherViewState();
}

class _BroadcastPublisherViewState extends ConsumerState<BroadcastPublisherView> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedPriority = 'Normal';
  bool _isPublishing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handlePublish() async {
    final title = _titleController.text.trim();
    final message = _messageController.text.trim();

    if (title.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both Title and Message')),
      );
      return;
    }

    setState(() => _isPublishing = true);
    final supabase = SupabaseRestClient();
    const uuidGen = Uuid();

    try {
      await supabase.upsertTable(
        'notifications',
        data: {
          'id': uuidGen.v4(),
          'title': title,
          'message': message,
          'priority': _selectedPriority,
          'created_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'id',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.statusSuccessBg,
            content: Text('✓ Broadcast "$title" published to all volunteers'),
          ),
        );
        _titleController.clear();
        _messageController.clear();
        setState(() => _selectedPriority = 'Normal');
        ref.invalidate(liveNotificationsProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: AppTheme.statusErrorBg, content: Text('Publish failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  Future<void> _deleteBroadcast(String id, String title) async {
    final supabase = SupabaseRestClient();
    try {
      await supabase.deleteFromTable(
        'notifications',
        queryParameters: {'id': 'eq.$id'},
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted announcement "$title"')),
        );
        ref.invalidate(liveNotificationsProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifsAsync = ref.watch(liveNotificationsProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Broadcast Announcements', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(liveNotificationsProvider),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Compose Card
            Card(
              color: AppTheme.surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppTheme.borderColor),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Compose Volunteer Broadcast',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pushes live announcement to all volunteer phones instantly.',
                      style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                    ),
                    const SizedBox(height: 20),

                    // Priority Selector
                    const Text('Priority Level', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                    const SizedBox(height: 8),
                    Row(
                      children: ['Normal', 'Important', 'Emergency'].map((p) {
                        final isSelected = _selectedPriority == p;
                        Color activeColor = AppTheme.primaryColor;
                        if (p == 'Emergency') activeColor = AppTheme.statusErrorFg;
                        if (p == 'Important') activeColor = AppTheme.statusAlreadyPresentFg;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(p, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.black : AppTheme.textSecondary)),
                            selected: isSelected,
                            selectedColor: activeColor,
                            backgroundColor: AppTheme.backgroundColor,
                            onSelected: (_) => setState(() => _selectedPriority = p),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Title
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Broadcast Title',
                        hintText: 'e.g. Schedule Update: Round 2 at 3 PM',
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Message
                    TextField(
                      controller: _messageController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Message Body',
                        hintText: 'Enter announcement details for volunteers...',
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Publish Button
                    FilledButton(
                      onPressed: _isPublishing ? null : _handlePublish,
                      style: FilledButton.styleFrom(
                        backgroundColor: _selectedPriority == 'Emergency' ? AppTheme.statusErrorFg : AppTheme.primaryColor,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _isPublishing
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                          : const Text('PUBLISH LIVE BROADCAST', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
            const Text(
              'Active Published Announcements',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 12),

            notifsAsync.when(
              loading: () => const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())),
              error: (err, _) => Text('Error loading broadcasts: $err', style: const TextStyle(color: AppTheme.statusErrorFg)),
              data: (notices) {
                if (notices.isEmpty) {
                  return const Card(
                    color: AppTheme.surfaceColor,
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text('No active broadcast announcements published yet', style: TextStyle(color: AppTheme.textMuted)),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: notices.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = notices[index];
                    final id = item['id'].toString();
                    final title = item['title'] ?? 'Notice';
                    final message = item['message'] ?? '';
                    final priority = item['priority'] ?? 'Normal';
                    final createdAt = DateTime.tryParse(item['created_at'] ?? '') ?? DateTime.now();
                    final dateStr = DateFormat('d MMM, hh:mm a').format(createdAt);

                    return Card(
                      color: AppTheme.surfaceColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: AppTheme.borderColor),
                      ),
                      child: ListTile(
                        title: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: priority == 'Emergency' ? AppTheme.statusErrorBg : AppTheme.surfaceElevated,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                priority.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: priority == 'Emergency' ? AppTheme.statusErrorFg : AppTheme.primaryColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(message, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                            const SizedBox(height: 2),
                            Text(dateStr, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppTheme.statusErrorFg, size: 20),
                          onPressed: () => _deleteBroadcast(id, title),
                          tooltip: 'Delete Announcement',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
