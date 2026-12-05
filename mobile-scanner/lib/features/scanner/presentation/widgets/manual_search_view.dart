import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../attendance/data/attendance_repository.dart';
import '../controllers/scanner_controller.dart';
import 'participant_verification_dialog.dart';

class ManualSearchView extends ConsumerStatefulWidget {
  const ManualSearchView({super.key});

  @override
  ConsumerState<ManualSearchView> createState() => _ManualSearchViewState();
}

class _ManualSearchViewState extends ConsumerState<ManualSearchView> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;
  List<ParticipantsTableData> _results = [];
  Map<String, AttendanceTableData?> _attendanceStatus = {};
  bool _isLoading = false;
  String _activeEventId = '';
  String _activeEventName = 'Campus Entry';

  @override
  void initState() {
    super.initState();
    _loadEventContext();
    _performSearch('');
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEventContext() async {
    final storage = SecureStorageService();
    final eventId = await storage.getAssignedEventId() ?? '';
    final db = ref.read(databaseProvider);
    final evt = await (db.select(db.assignedEventsTable)..where((t) => t.eventId.equals(eventId))).getSingleOrNull();

    if (mounted) {
      setState(() {
        _activeEventId = eventId;
        _activeEventName = evt?.name ?? (eventId.isEmpty ? 'Campus Entry' : eventId);
      });
    }
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 250), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      final list = await db.searchParticipants(query);

      // Check attendance status for each result
      final Map<String, AttendanceTableData?> statusMap = {};
      for (final p in list.take(50)) {
        final att = await db.findAttendanceByRegIdAndEventId(p.registrationId, _activeEventId);
        statusMap[p.registrationId] = att;
      }

      if (mounted) {
        setState(() {
          _results = list;
          _attendanceStatus = statusMap;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleCheckIn(ParticipantsTableData participant) async {
    final cleanId = participant.registrationId.trim().toUpperCase();
    final eventId = _activeEventId;

    // Check if already checked in
    final db = ref.read(databaseProvider);
    final existing = await db.findAttendanceByRegIdAndEventId(cleanId, eventId);
    if (existing != null && existing.present) {
      if (mounted) {
        await ParticipantVerificationDialog.show(
          context,
          result: AttendanceScanResult(
            status: AttendanceScanStatus.alreadyPresent,
            registrationId: cleanId,
            participantName: participant.name,
            college: participant.college,
            course: participant.course,
            semester: participant.semester,
            phone: participant.phone,
            eventId: eventId,
            firstScannedTime: existing.scanTime,
            message: 'Already Checked In',
            latencyMs: 0,
          ),
          onReject: () => _performSearch(_searchController.text),
        );
      }
      return;
    }

    // Show verification card with ALLOW and REJECT buttons
    if (mounted) {
      await ParticipantVerificationDialog.show(
        context,
        result: AttendanceScanResult(
          status: AttendanceScanStatus.readyToConfirm,
          registrationId: cleanId,
          participantName: participant.name,
          college: participant.college,
          course: participant.course,
          semester: participant.semester,
          phone: participant.phone,
          eventId: eventId,
          message: 'Manual Participant Entry. Verify Physical ID.',
          latencyMs: 0,
        ),
        onAllow: () async {
          final repo = ref.read(attendanceRepositoryProvider);
          await repo.confirmAttendance(cleanId);
          if (mounted) _performSearch(_searchController.text);
        },
        onReject: () {
          // Do nothing; participant remains un-checked
          if (mounted) _performSearch(_searchController.text);
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Column(
        children: [
          // Event Banner & Search Bar Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 52, 16, 14),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              border: const Border(bottom: BorderSide(color: AppTheme.borderColor)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Event: $_activeEventName',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${_results.length} found',
                      style: const TextStyle(fontSize: 12, color: Colors.white54),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  autofocus: false,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search Name, School/College, Reg ID, Phone...',
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                    prefixIcon: const Icon(Icons.search, color: AppTheme.primaryColor, size: 22),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.white54, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _performSearch('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.black,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.primaryColor),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Search Results List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
                : _results.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_search, size: 48, color: Colors.white24),
                              const SizedBox(height: 12),
                              const Text(
                                'No matching participants found',
                                style: TextStyle(color: Colors.white60, fontSize: 15, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Verify spelling, school name, or registration ID.',
                                style: TextStyle(color: Colors.white38, fontSize: 12),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(12),
                        itemCount: _results.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final p = _results[index];
                          final att = _attendanceStatus[p.registrationId];
                          final isPresent = att != null && att.present;

                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isPresent
                                    ? AppTheme.statusSuccessFg.withValues(alpha: 0.5)
                                    : AppTheme.borderColor,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Left Icon / Initial
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: isPresent
                                      ? AppTheme.statusSuccessBg
                                      : AppTheme.primaryColor.withValues(alpha: 0.15),
                                  child: Text(
                                    p.name.isNotEmpty ? p.name[0].toUpperCase() : '?',
                                    style: TextStyle(
                                      color: isPresent ? AppTheme.statusSuccessFg : AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Participant Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        p.college,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.white70,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              p.registrationId,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.primaryColor,
                                              ),
                                            ),
                                          ),
                                          if (p.course != null && p.course!.isNotEmpty) ...[
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                p.course!,
                                                style: const TextStyle(fontSize: 11, color: Colors.white38),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),

                                // Right Action: Check In or Present Pill
                                if (isPresent)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.statusSuccessBg,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppTheme.statusSuccessFg.withValues(alpha: 0.5)),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.check, size: 14, color: AppTheme.statusSuccessFg),
                                        SizedBox(width: 4),
                                        Text(
                                          'CHECKED IN',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.statusSuccessFg,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  FilledButton(
                                    onPressed: () => _handleCheckIn(p),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppTheme.primaryColor,
                                      foregroundColor: Colors.black,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    child: const Text(
                                      'CHECK IN',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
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
    );
  }
}

