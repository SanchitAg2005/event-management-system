import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:technika_volunteer_app/core/api/supabase_rest_client.dart';
import 'package:technika_volunteer_app/core/database/app_database.dart';
import 'package:technika_volunteer_app/core/theme/app_theme.dart';
import 'package:technika_volunteer_app/shared/widgets/status_pill.dart';

final liveNotificationsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final supabase = SupabaseRestClient();
  final db = ref.read(databaseProvider);

  try {
    final resp = await supabase.queryTable('notifications', queryParameters: {
      'select': '*',
      'order': 'created_at.desc',
    });

    if (resp.data is List) {
      final list = List<Map<String, dynamic>>.from(resp.data);
      // Cache into local SQLite
      await db.batch((batch) {
        batch.insertAllOnConflictUpdate(
          db.notificationsTable,
          list.map((n) => NotificationsTableCompanion.insert(
                id: n['id'].toString(),
                title: n['title'] ?? 'Notice',
                message: n['message'] ?? '',
                priority: Value(n['priority'] ?? 'Normal'),
                createdAt: DateTime.tryParse(n['created_at'] ?? '') ?? DateTime.now(),
                expiresAt: Value(DateTime.tryParse(n['expires_at'] ?? '')),
              )),
        );
      });
      return list;
    }
  } catch (_) {}

  // Fallback to local SQLite cache if offline
  final local = await db.select(db.notificationsTable).get();
  return local
      .map((n) => {
            'id': n.id,
            'title': n.title,
            'message': n.message,
            'priority': n.priority,
            'created_at': n.createdAt.toIso8601String(),
            'expires_at': n.expiresAt?.toIso8601String(),
          })
      .toList();
});

class NotificationsView extends ConsumerWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifsAsync = ref.watch(liveNotificationsProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Broadcast Notices', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(liveNotificationsProvider),
            tooltip: 'Refresh Notices',
          ),
          const NetworkStatusPill(),
          const SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(liveNotificationsProvider);
          await ref.read(liveNotificationsProvider.future);
        },
        child: notifsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, size: 48, color: AppTheme.statusErrorFg),
                  const SizedBox(height: 12),
                  Text('Could not load notices: $err', style: const TextStyle(color: AppTheme.textSecondary), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref.invalidate(liveNotificationsProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          data: (notices) {
            if (notices.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Column(
                      children: [
                        Icon(Icons.campaign_outlined, size: 54, color: AppTheme.textMuted),
                        SizedBox(height: 14),
                        Text(
                          'No Broadcast Announcements',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Official announcements from festival admins will appear here.',
                          style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            // Sort: Emergency first, then newest
            final sorted = List<Map<String, dynamic>>.from(notices);
            sorted.sort((a, b) {
              final aPri = (a['priority'] ?? '').toString();
              final bPri = (b['priority'] ?? '').toString();
              final aIsEm = aPri == 'Emergency' || aPri == 'URGENT';
              final bIsEm = bPri == 'Emergency' || bPri == 'URGENT';

              if (aIsEm && !bIsEm) return -1;
              if (bIsEm && !aIsEm) return 1;

              final aDate = DateTime.tryParse(a['created_at'] ?? '') ?? DateTime.now();
              final bDate = DateTime.tryParse(b['created_at'] ?? '') ?? DateTime.now();
              return bDate.compareTo(aDate);
            });

            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: sorted.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = sorted[index];
                final title = item['title'] ?? 'Notice';
                final message = item['message'] ?? '';
                final priority = item['priority'] ?? 'Normal';
                final createdAt = DateTime.tryParse(item['created_at'] ?? '') ?? DateTime.now();
                final dateFormatted = DateFormat('d MMM, hh:mm a').format(createdAt);

                Color priorityBg = AppTheme.surfaceElevated;
                Color priorityFg = AppTheme.textSecondary;
                final isEmergency = priority == 'Emergency' || priority == 'URGENT';

                if (isEmergency) {
                  priorityBg = AppTheme.statusErrorBg;
                  priorityFg = AppTheme.statusErrorFg;
                } else if (priority == 'Important' || priority == 'HIGH') {
                  priorityBg = AppTheme.statusWarningBg;
                  priorityFg = AppTheme.statusWarningFg;
                }

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isEmergency ? AppTheme.statusErrorFg : AppTheme.borderColor,
                      width: isEmergency ? 1.8 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: priorityBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  priority.toString().toUpperCase(),
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: priorityFg),
                                ),
                              ),
                              if (isEmergency) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.push_pin, size: 14, color: AppTheme.statusErrorFg),
                                const SizedBox(width: 2),
                                const Text('PINNED', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.statusErrorFg)),
                              ],
                            ],
                          ),
                          Text(
                            dateFormatted,
                            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        message,
                        style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.4),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
