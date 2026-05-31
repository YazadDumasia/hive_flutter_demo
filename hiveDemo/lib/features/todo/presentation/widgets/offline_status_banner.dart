import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_demo/core/theme/app_theme.dart';
import 'package:hive_demo/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:hive_demo/features/todo/presentation/bloc/todo_event.dart';

class OfflineStatusBanner extends StatelessWidget {
  final int pendingCount;
  final bool isSyncing;

  const OfflineStatusBanner({
    super.key,
    required this.pendingCount,
    required this.isSyncing,
  });

  @override
  Widget build(BuildContext context) {
    if (pendingCount == 0 && !isSyncing) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSyncing ? AppTheme.neonTeal.withValues(alpha: 0.5) : AppTheme.deepAmber.withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (isSyncing ? AppTheme.neonTeal : AppTheme.deepAmber).withValues(alpha: 0.12),
            blurRadius: 12,
            spreadRadius: 2,
          )
        ],
      ),
      child: Row(
        children: [
          Icon(
            isSyncing ? Icons.sync : Icons.cloud_off,
            color: isSyncing ? AppTheme.neonTeal : AppTheme.deepAmber,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isSyncing ? 'Syncing with Server' : 'Offline Mode Active',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isSyncing
                      ? 'Uploading pending local modifications...'
                      : '$pendingCount unsynced changes recorded offline.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: isSyncing
                ? null
                : () {
                    context.read<TodoBloc>().add(const SyncQueueEvent());
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: isSyncing ? Colors.transparent : AppTheme.deepAmber,
              foregroundColor: isSyncing ? AppTheme.neonTeal : const Color(0xFF0D111A),
              disabledBackgroundColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: isSyncing
                    ? const BorderSide(color: AppTheme.neonTeal, width: 1.2)
                    : BorderSide.none,
              ),
              elevation: isSyncing ? 0 : 4,
            ),
            child: isSyncing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppTheme.neonTeal),
                    ),
                  )
                : const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.sync, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Sync Now',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
