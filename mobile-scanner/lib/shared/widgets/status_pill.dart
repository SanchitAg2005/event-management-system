import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/connectivity_service.dart';
import '../../core/theme/app_theme.dart';

class NetworkStatusPill extends ConsumerWidget {
  final bool showSyncHint;

  const NetworkStatusPill({super.key, this.showSyncHint = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnlineAsync = ref.watch(networkStatusStreamProvider);
    final isOnline = isOnlineAsync.value ?? true;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isOnline ? AppTheme.statusSuccessBg : AppTheme.statusErrorBg,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isOnline ? AppTheme.statusSuccessFg : AppTheme.statusErrorFg,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isOnline ? AppTheme.statusSuccessFg : AppTheme.statusErrorFg,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                isOnline ? 'ONLINE' : 'OFFLINE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isOnline ? AppTheme.statusSuccessFg : AppTheme.statusErrorFg,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        if (!isOnline && showSyncHint) ...[
          const SizedBox(width: 6),
          const Text(
            'Changes will sync automatically',
            style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
          ),
        ],
      ],
    );
  }
}
