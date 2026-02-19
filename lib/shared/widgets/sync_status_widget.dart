import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/sync/sync_manager.dart';

class SyncStatusWidget extends ConsumerWidget {
  final bool showText;
  final double iconSize;
  
  const SyncStatusWidget({
    super.key,
    this.showText = true,
    this.iconSize = 16,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This would need to be connected to actual sync manager provider
    return StreamBuilder<SyncStatus>(
      stream: null, // ref.watch(syncManagerProvider).syncStatusStream,
      builder: (context, snapshot) {
        final status = snapshot.data ?? SyncStatus.offline;
        
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatusIcon(status),
            if (showText) ...[
              const SizedBox(width: 4),
              Text(
                _getStatusText(status),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _getStatusColor(status),
                  fontSize: 12,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildStatusIcon(SyncStatus status) {
    IconData iconData;
    Color color;
    bool animate = false;

    switch (status) {
      case SyncStatus.offline:
        iconData = Icons.cloud_off;
        color = Colors.grey;
        break;
      case SyncStatus.syncing:
        iconData = Icons.sync;
        color = Colors.blue;
        animate = true;
        break;
      case SyncStatus.synced:
        iconData = Icons.cloud_done;
        color = Colors.green;
        break;
      case SyncStatus.partialSync:
        iconData = Icons.sync_problem;
        color = Colors.orange;
        break;
      case SyncStatus.error:
        iconData = Icons.error_outline;
        color = Colors.red;
        break;
    }

    Widget icon = Icon(
      iconData,
      size: iconSize,
      color: color,
    );

    if (animate) {
      return RotationTransition(
        turns: const AlwaysStoppedAnimation(0.5),
        child: AnimatedRotation(
          turns: 1,
          duration: const Duration(seconds: 2),
          child: icon,
        ),
      );
    }

    return icon;
  }

  String _getStatusText(SyncStatus status) {
    switch (status) {
      case SyncStatus.offline:
        return 'Çevrimdışı';
      case SyncStatus.syncing:
        return 'Senkronize ediliyor...';
      case SyncStatus.synced:
        return 'Senkronize edildi';
      case SyncStatus.partialSync:
        return 'Kısmi senkronizasyon';
      case SyncStatus.error:
        return 'Senkronizasyon hatası';
    }
  }

  Color _getStatusColor(SyncStatus status) {
    switch (status) {
      case SyncStatus.offline:
        return Colors.grey;
      case SyncStatus.syncing:
        return Colors.blue;
      case SyncStatus.synced:
        return Colors.green;
      case SyncStatus.partialSync:
        return Colors.orange;
      case SyncStatus.error:
        return Colors.red;
    }
  }
}

class SyncStatusIndicator extends ConsumerWidget {
  const SyncStatusIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
        ),
      ),
      child: const SyncStatusWidget(
        showText: false,
        iconSize: 14,
      ),
    );
  }
}

class SyncStatusBanner extends ConsumerWidget {
  const SyncStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<SyncStatus>(
      stream: null, // ref.watch(syncManagerProvider).syncStatusStream,
      builder: (context, snapshot) {
        final status = snapshot.data ?? SyncStatus.offline;
        
        // Only show banner for error states
        if (status != SyncStatus.error && status != SyncStatus.offline) {
          return const SizedBox.shrink();
        }
        
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: status == SyncStatus.error ? Colors.red.shade100 : Colors.grey.shade100,
          child: Row(
            children: [
              Icon(
                status == SyncStatus.error ? Icons.error_outline : Icons.cloud_off,
                color: status == SyncStatus.error ? Colors.red : Colors.grey,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  status == SyncStatus.error 
                    ? 'Veriler senkronize edilemedi. Lütfen internet bağlantınızı kontrol edin.'
                    : 'Çevrimdışı moddasınız. Değişiklikler internet bağlantısı kurulduğunda senkronize edilecek.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: status == SyncStatus.error ? Colors.red.shade700 : Colors.grey.shade700,
                  ),
                ),
              ),
              if (status == SyncStatus.error)
                TextButton(
                  onPressed: () {
                    // ref.read(syncManagerProvider).forceSync();
                  },
                  child: const Text('Tekrar Dene'),
                ),
            ],
          ),
        );
      },
    );
  }
}