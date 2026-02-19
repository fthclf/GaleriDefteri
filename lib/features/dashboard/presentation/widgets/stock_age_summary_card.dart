import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_providers.dart';

class StockAgeSummaryCard extends ConsumerWidget {
  const StockAgeSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final stockAgeSummary = ref.watch(stockAgeSummaryProvider);
    final criticalAlerts = ref.watch(criticalStockAlertsProvider);
    final warningAlerts = ref.watch(warningStockAlertsProvider);
    
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Stok Yaşı Durumu',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (criticalAlerts.isNotEmpty || warningAlerts.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: criticalAlerts.isNotEmpty ? Colors.red.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.warning,
                          size: 16,
                          color: criticalAlerts.isNotEmpty ? Colors.red : Colors.orange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${criticalAlerts.length + warningAlerts.length}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: criticalAlerts.isNotEmpty ? Colors.red : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Stock age breakdown
            Column(
              children: [
                _StockAgeRow(
                  title: '0-30 gün',
                  count: stockAgeSummary['under30'] ?? 0,
                  color: Colors.green,
                  icon: Icons.check_circle_outline,
                ),
                _StockAgeRow(
                  title: '30-60 gün',
                  count: stockAgeSummary['between30And60'] ?? 0,
                  color: Colors.blue,
                  icon: Icons.info_outline,
                ),
                _StockAgeRow(
                  title: '60-90 gün',
                  count: stockAgeSummary['between60And90'] ?? 0,
                  color: Colors.orange,
                  icon: Icons.warning_outlined,
                ),
                _StockAgeRow(
                  title: '90+ gün',
                  count: stockAgeSummary['over90'] ?? 0,
                  color: Colors.red,
                  icon: Icons.error_outline,
                ),
              ],
            ),
            
            // Action buttons for alerts
            if (criticalAlerts.isNotEmpty || warningAlerts.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (criticalAlerts.isNotEmpty)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _showCriticalAlertsDialog(context, criticalAlerts);
                        },
                        icon: const Icon(Icons.error_outline, size: 18),
                        label: Text('Kritik (${criticalAlerts.length})'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                  if (criticalAlerts.isNotEmpty && warningAlerts.isNotEmpty)
                    const SizedBox(width: 8),
                  if (warningAlerts.isNotEmpty)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _showWarningAlertsDialog(context, warningAlerts);
                        },
                        icon: const Icon(Icons.warning_outlined, size: 18),
                        label: Text('Uyarı (${warningAlerts.length})'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.orange,
                          side: const BorderSide(color: Colors.orange),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showCriticalAlertsDialog(BuildContext context, List vehicles) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kritik Stok Uyarısı'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('90 günden fazla stokta bekleyen ${vehicles.length} araç var:'),
            const SizedBox(height: 12),
            ...vehicles.take(5).map((vehicle) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                '• ${vehicle.plaka} - ${vehicle.stokYasi} gün',
                style: const TextStyle(fontSize: 14),
              ),
            )),
            if (vehicles.length > 5)
              Text('... ve ${vehicles.length - 5} araç daha'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushNamed('/vehicles', arguments: {'filter': 'critical'});
            },
            child: const Text('Araçları Görüntüle'),
          ),
        ],
      ),
    );
  }

  void _showWarningAlertsDialog(BuildContext context, List vehicles) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stok Uyarısı'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('60-90 gün arası stokta bekleyen ${vehicles.length} araç var:'),
            const SizedBox(height: 12),
            ...vehicles.take(5).map((vehicle) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                '• ${vehicle.plaka} - ${vehicle.stokYasi} gün',
                style: const TextStyle(fontSize: 14),
              ),
            )),
            if (vehicles.length > 5)
              Text('... ve ${vehicles.length - 5} araç daha'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushNamed('/vehicles', arguments: {'filter': 'warning'});
            },
            child: const Text('Araçları Görüntüle'),
          ),
        ],
      ),
    );
  }
}

class _StockAgeRow extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;

  const _StockAgeRow({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$count adet',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}