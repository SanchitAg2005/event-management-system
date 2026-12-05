import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/supabase_rest_client.dart';

final liveEventsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final supabase = SupabaseRestClient();
  try {
    final resp = await supabase.queryTable('events', queryParameters: {
      'select': '*',
      'order': 'name.asc',
    });
    if (resp.data is List && (resp.data as List).isNotEmpty) {
      return List<Map<String, dynamic>>.from(resp.data);
    }
  } catch (_) {}
  // Fallback: return empty list — caller shows error or empty state
  return [];
});

final liveMonitorDashboardProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final supabase = SupabaseRestClient();

  final eventsResp = await supabase.queryTable('events', queryParameters: {'select': '*', 'order': 'name.asc'});
  final volsResp = await supabase.queryTable('volunteers', queryParameters: {'select': '*'});
  final attResp = await supabase.queryTable('attendance', queryParameters: {'select': 'event_id'});

  final events = eventsResp.data is List ? List<Map<String, dynamic>>.from(eventsResp.data) : <Map<String, dynamic>>[];
  final volunteers = volsResp.data is List ? List<Map<String, dynamic>>.from(volsResp.data) : <Map<String, dynamic>>[];
  final attendance = attResp.data is List ? List<Map<String, dynamic>>.from(attResp.data) : <Map<String, dynamic>>[];

  // Group server attendance scans count by event_id
  final Map<String, int> attendanceCounts = {};
  for (final att in attendance) {
    final eId = att['event_id'] as String?;
    if (eId != null) {
      attendanceCounts[eId] = (attendanceCounts[eId] ?? 0) + 1;
    }
  }

  // Merge volunteer assignment details and statistics
  return events.map((evt) {
    final eventId = evt['event_id'] as String;

    // Find assigned volunteer
    final assignedVol = volunteers.firstWhere(
      (v) => v['assigned_event_id'] == eventId,
      orElse: () => <String, dynamic>{},
    );

    String volName = 'Unassigned';
    String volPhone = 'N/A';
    String volId = '';
    bool isVolActive = false;

    if (assignedVol.isNotEmpty) {
      volId = assignedVol['volunteer_id'] ?? '';
      isVolActive = assignedVol['is_active'] as bool? ?? true;
      final rawName = assignedVol['name'] ?? '';
      final parts = rawName.toString().split('|');
      volName = parts[0].trim();
      volPhone = parts.length > 1 ? parts[1].trim() : 'No Phone';
    }

    return {
      'event_id': eventId,
      'name': evt['name'] ?? eventId,
      'category': evt['category'] ?? 'General',
      'lifecycle_state': evt['lifecycle_state'] ?? 'SCANNING_OPEN',
      'volunteer_id': volId,
      'volunteer_name': volName,
      'volunteer_phone': volPhone,
      'volunteer_active': isVolActive,
      'scanned_count': attendanceCounts[eventId] ?? 0,
      'device_id': assignedVol['active_device_id'],
    };
  }).toList();
});

class LiveMonitorView extends ConsumerStatefulWidget {
  const LiveMonitorView({super.key});

  @override
  ConsumerState<LiveMonitorView> createState() => _LiveMonitorViewState();
}

class _LiveMonitorViewState extends ConsumerState<LiveMonitorView> {
  String _searchQuery = '';

  Future<void> _makeCall(String phoneNumber) async {
    final Uri url = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(liveMonitorDashboardProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Live Monitor Dashboard', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(liveMonitorDashboardProvider);
            },
            tooltip: 'Refresh Monitor',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Box
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Search events, categories or volunteers...',
                prefixIcon: Icon(Icons.search, color: AppTheme.textSecondary),
              ),
            ),
          ),

          // Event Cards List
          Expanded(
            child: dashboardAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_off, size: 48, color: AppTheme.statusErrorFg),
                      const SizedBox(height: 12),
                      Text('Could not load monitor stats: $err', style: const TextStyle(color: AppTheme.textSecondary), textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(liveMonitorDashboardProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (dataList) {
                final filtered = dataList.where((e) {
                  final name = e['name'].toString().toLowerCase();
                  final id = e['event_id'].toString().toLowerCase();
                  final cat = e['category'].toString().toLowerCase();
                  final volName = e['volunteer_name'].toString().toLowerCase();
                  return name.contains(_searchQuery) ||
                      id.contains(_searchQuery) ||
                      cat.contains(_searchQuery) ||
                      volName.contains(_searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('No matching events found', style: TextStyle(color: AppTheme.textMuted)),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final eventId = item['event_id'];
                    final name = item['name'];
                    final category = item['category'];
                    final state = item['lifecycle_state'];
                    final isScanning = state == 'SCANNING_OPEN';

                    final volId = item['volunteer_id'] as String;
                    final volName = item['volunteer_name'] as String;
                    final volPhone = item['volunteer_phone'] as String;
                    final scannedCount = item['scanned_count'] as int;
                    final boundDevice = item['device_id'] as String?;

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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                        'ID: $eventId • Category: $category',
                                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isScanning ? AppTheme.statusSuccessBg : AppTheme.statusErrorBg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isScanning ? 'SCANNING OPEN' : 'CLOSED',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isScanning ? AppTheme.statusSuccessFg : AppTheme.statusErrorFg,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24, color: AppTheme.borderColor),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'ASSIGNED VOLUNTEER',
                                        style: TextStyle(fontSize: 10, color: AppTheme.textMuted, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        volId.isNotEmpty ? '$volName ($volId)' : 'Unassigned',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: volId.isNotEmpty ? AppTheme.textPrimary : AppTheme.statusErrorFg,
                                        ),
                                      ),
                                      if (volId.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(Icons.phone_outlined, size: 14, color: AppTheme.textSecondary),
                                            const SizedBox(width: 6),
                                            Text(
                                              volPhone,
                                              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                            ),
                                            if (volPhone != 'N/A' && volPhone != 'No Phone') ...[
                                              const SizedBox(width: 8),
                                              GestureDetector(
                                                onTap: () => _makeCall(volPhone),
                                                child: const Icon(Icons.call, size: 14, color: AppTheme.primaryColor),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          boundDevice != null ? 'Device ID: $boundDevice' : 'Offline • No active session',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: boundDevice != null ? AppTheme.primaryColor : AppTheme.textMuted,
                                            fontFamily: 'monospace',
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.backgroundColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppTheme.borderColor),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '$scannedCount',
                                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primaryColor),
                                      ),
                                      const Text(
                                        'SCANS',
                                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                                      ),
                                    ],
                                  ),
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
