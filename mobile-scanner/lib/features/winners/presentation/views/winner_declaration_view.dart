import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/winner_controller.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class WinnerDeclarationView extends ConsumerStatefulWidget {
  const WinnerDeclarationView({super.key});

  @override
  ConsumerState<WinnerDeclarationView> createState() => _WinnerDeclarationViewState();
}

class _WinnerDeclarationViewState extends ConsumerState<WinnerDeclarationView> {
  final _searchController = TextEditingController();
  int _activePositionSlot = 1; // 1 = Winner, 2 = Runner-up

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _assignSelectedParticipant(ParticipantsTableData participant) async {
    final winnerState = ref.read(winnerControllerProvider);

    // If already in this position, ignore
    final alreadyInCurrentSlot = winnerState.existingWinners.any(
        (w) => w.registrationId == participant.registrationId && w.position == _activePositionSlot);
    if (alreadyInCurrentSlot) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 1),
          backgroundColor: AppTheme.statusWarningBg,
          content: Text('${participant.name} is already added to ${_activePositionSlot == 1 ? "Winner" : "Runner-up"}!'),
        ),
      );
      return;
    }

    // Check if already in opposite slot
    final inOppositeSlot = winnerState.existingWinners.any(
        (w) => w.registrationId == participant.registrationId && w.position != _activePositionSlot);
    if (inOppositeSlot) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.statusErrorBg,
          content: Text('✕ ${participant.name} is already assigned to the other position!'),
        ),
      );
      return;
    }

    final posName = _activePositionSlot == 1 ? "1st Place (Winner - 10 pts)" : "2nd Place (Runner-up - 7 pts)";
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: Text('Confirm Winner Declaration', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Assign ${participant.name} to:'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _activePositionSlot == 1 ? Colors.amber.withValues(alpha: 0.15) : Colors.grey.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _activePositionSlot == 1 ? Colors.amber : Colors.grey,
                ),
              ),
              child: Row(
                children: [
                  Icon(_activePositionSlot == 1 ? Icons.emoji_events : Icons.military_tech,
                      color: _activePositionSlot == 1 ? Colors.amber : Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      posName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text('ID: ${participant.registrationId}', style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
            Text('College: ${participant.college}', style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _activePositionSlot == 1 ? const Color(0xFFFFD700) : AppTheme.primaryColor,
              foregroundColor: Colors.black,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('CONFIRM DECLARATION', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final success = await ref.read(winnerControllerProvider.notifier).assignWinner(
          position: _activePositionSlot,
          registrationId: participant.registrationId,
          teamId: participant.teamId,
        );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 1),
          backgroundColor: AppTheme.statusSuccessBg,
          content: Text('✓ Added ${participant.name} to ${_activePositionSlot == 1 ? "Winner" : "Runner-up"} Team!'),
        ),
      );
    } else if (!success && mounted) {
      final err = ref.read(winnerControllerProvider).errorMessage ?? 'Failed to assign winner';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.statusErrorBg,
          content: Text('✕ $err'),
        ),
      );
    }
  }

  void _removeParticipantFromSlot(WinnersTableData w) async {
    final success = await ref.read(winnerControllerProvider.notifier).removeWinner(
          eventId: w.eventId,
          position: w.position,
          registrationId: w.registrationId,
        );
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 1),
          backgroundColor: AppTheme.statusSuccessBg,
          content: Text('✓ Removed ${w.registrationId} from position ${w.position}'),
        ),
      );
    }
  }

  void _clearSlot(int position, String eventId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: Text('Clear Position $position?'),
        content: Text('This will remove all team members assigned to ${position == 1 ? "Winner" : "Runner-up"}.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusErrorFg),
            child: const Text('CLEAR ALL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(winnerControllerProvider.notifier).clearPosition(
            eventId: eventId,
            position: position,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final winnerState = ref.watch(winnerControllerProvider);
    final authState = ref.watch(authControllerProvider);

    final winnersList = winnerState.existingWinners.where((w) => w.position == 1).toList();
    final runnerUpList = winnerState.existingWinners.where((w) => w.position == 2).toList();

    // Check if the leaderboard winners are synced
    final isSynced = winnerState.existingWinners.any((w) => w.syncStatus == 'SYNCED');
    final isLocked = isSynced && !authState.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Winner & Team Declaration'),
        actions: const [
          NetworkStatusPill(),
          SizedBox(width: 16),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner for Team declaration instruction
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            child: Row(
              children: [
                const Icon(Icons.group, size: 16, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Multi-Member Team Support: Select slot & tap participants to add all winning teammates!',
                    style: TextStyle(fontSize: 11, color: AppTheme.primaryColor, fontWeight: FontWeight.w600),
                  ),
                ),
                if (authState.isAdmin)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(4)),
                    child: const Text('ADMIN EDIT MODE', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ),

          // 2 Large Winner Cards: WINNER & RUNNER UP
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildWinnerSlotCard(
                    position: 1,
                    title: '🏆 WINNER',
                    subtitle: '10 POINTS EACH',
                    color: const Color(0xFFFFD700),
                    members: winnersList,
                    isLocked: isLocked,
                    onClear: (eid) => _clearSlot(1, eid),
                    onRemoveMember: _removeParticipantFromSlot,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildWinnerSlotCard(
                    position: 2,
                    title: '🥈 RUNNER-UP',
                    subtitle: '7 POINTS EACH',
                    color: const Color(0xFFC0C0C0),
                    members: runnerUpList,
                    isLocked: isLocked,
                    onClear: (eid) => _clearSlot(2, eid),
                    onRemoveMember: _removeParticipantFromSlot,
                  ),
                ),
              ],
            ),
          ),

          if (isLocked) ...[
            const Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline, size: 48, color: AppTheme.statusErrorFg),
                      SizedBox(height: 12),
                      Text(
                        'Leaderboard Locked for Volunteers',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'This leaderboard has been synced online.\nAdmins can edit and modify winners from the Admin Event Hub.',
                        style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ] else ...[
            // Search Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    'Assigning for: ${_activePositionSlot == 1 ? "Winner (1st) Team" : "Runner-up (2nd) Team"}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primaryColor),
                  ),
                  const Spacer(),
                  Text(
                    winnerState.isTechnicalEvent ? 'Present Only (Attendance Required)' : 'All Registered (Scanner Bypassed)',
                    style: TextStyle(
                      fontSize: 11,
                      color: winnerState.isTechnicalEvent ? AppTheme.statusSuccessFg : Colors.amber.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Fast Search Field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  ref.read(winnerControllerProvider.notifier).loadWinnersAndParticipants(query: val);
                },
                decoration: InputDecoration(
                  hintText: winnerState.isTechnicalEvent
                      ? 'Search Present Participants by Name, ID, College...'
                      : 'Search Participants by Name, ID, College...',
                  prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            ref.read(winnerControllerProvider.notifier).loadWinnersAndParticipants(query: '');
                          },
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Present / Eligible Participants List
            Expanded(
              child: winnerState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : winnerState.presentParticipants.isEmpty
                      ? Center(
                          child: Text(
                            _searchController.text.isEmpty
                                ? (winnerState.isTechnicalEvent
                                    ? 'No participants marked PRESENT yet.\nScan attendance first.'
                                    : 'No participants found in database.')
                                : 'No matching participants found.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: winnerState.presentParticipants.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final p = winnerState.presentParticipants[index];
                            final isAddedInSlot = winnerState.existingWinners.any(
                                (w) => w.registrationId == p.registrationId && w.position == _activePositionSlot);

                            return InkWell(
                              onTap: () => _assignSelectedParticipant(p),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isAddedInSlot
                                      ? AppTheme.primaryColor.withValues(alpha: 0.12)
                                      : AppTheme.surfaceColor,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isAddedInSlot ? AppTheme.primaryColor : AppTheme.borderColor,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: isAddedInSlot ? AppTheme.primaryColor : AppTheme.statusSuccessBg,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        isAddedInSlot ? Icons.check : Icons.person,
                                        color: isAddedInSlot ? Colors.black : AppTheme.statusSuccessFg,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p.name,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary),
                                          ),
                                          Text(
                                            '${p.registrationId} • ${p.college}',
                                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    FilledButton(
                                      onPressed: () => _assignSelectedParticipant(p),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: isAddedInSlot ? Colors.grey[800] : AppTheme.primaryColor,
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        isAddedInSlot
                                            ? '✓ ADDED'
                                            : (_activePositionSlot == 1 ? '+ ADD TO WINNER' : '+ ADD TO RUNNER-UP'),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: isAddedInSlot ? Colors.white70 : Colors.black,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWinnerSlotCard({
    required int position,
    required String title,
    required String subtitle,
    required Color color,
    required List<WinnersTableData> members,
    required bool isLocked,
    required Function(String eventId) onClear,
    required Function(WinnersTableData member) onRemoveMember,
  }) {
    final isSelectedSlot = _activePositionSlot == position;
    final hasMembers = members.isNotEmpty;

    return InkWell(
      onTap: isLocked
          ? null
          : () {
              setState(() => _activePositionSlot = position);
            },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelectedSlot && !isLocked ? color.withValues(alpha: 0.15) : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelectedSlot && !isLocked ? color : AppTheme.borderColor,
            width: isSelectedSlot && !isLocked ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: color, letterSpacing: 0.5),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color.withValues(alpha: 0.8)),
                      ),
                    ],
                  ),
                ),
                if (hasMembers && !isLocked)
                  IconButton(
                    icon: const Icon(Icons.delete_sweep, color: AppTheme.statusErrorFg, size: 20),
                    tooltip: 'Clear Slot',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => onClear(members.first.eventId),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            if (hasMembers) ...[
              Text(
                '${members.length} Member${members.length > 1 ? "s" : ""}:',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white70),
              ),
              const SizedBox(height: 4),
              // Chips for each team member
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: members.map((m) {
                  return Chip(
                    backgroundColor: Colors.black.withValues(alpha: 0.5),
                    side: BorderSide(color: color.withValues(alpha: 0.5)),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      m.registrationId,
                      style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    deleteIcon: !isLocked
                        ? const Icon(Icons.close, size: 14, color: AppTheme.statusErrorFg)
                        : null,
                    onDeleted: !isLocked ? () => onRemoveMember(m) : null,
                  );
                }).toList(),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: [
                    Icon(Icons.add_circle_outline, color: isLocked ? Colors.white24 : AppTheme.textMuted, size: 22),
                    const SizedBox(height: 4),
                    Text(
                      isLocked ? 'Locked' : 'Tap to Select & Add',
                      style: TextStyle(fontSize: 10, color: isLocked ? Colors.white24 : AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
