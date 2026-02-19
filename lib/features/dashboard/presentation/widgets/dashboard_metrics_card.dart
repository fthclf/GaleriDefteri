import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../reporting/domain/entities/dashboard_metrics.dart';

class DashboardMetricsCard extends StatelessWidget {
  final DashboardMetrics metrics;

  const DashboardMetricsCard({
    super.key,
    required this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormatter = NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '₺',
      decimalDigits: 0,
    );
    
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bu Ay Özeti',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Metrics grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _MetricItem(
                  icon: Icons.inventory,
                  title: 'Toplam Stok Değeri',
                  value: currencyFormatter.format(metrics.currentMonth.totalStockValue),
                  color: theme.colorScheme.primary,
                ),
                _MetricItem(
                  icon: Icons.trending_up,
                  title: 'Satılan Araç',
                  value: '${metrics.currentMonth.monthlySalesCount} adet',
                  color: theme.colorScheme.secondary,
                ),
                _MetricItem(
                  icon: Icons.account_balance_wallet,
                  title: 'Aylık Kar',
                  value: currencyFormatter.format(metrics.currentMonth.monthlyProfit),
                  color: metrics.currentMonth.monthlyProfit >= 0 ? Colors.green : Colors.red,
                ),
                _MetricItem(
                  icon: Icons.directions_car,
                  title: 'Stokta Araç',
                  value: '${metrics.currentMonth.monthlySalesCount} adet', // Using sales count as placeholder
                  color: theme.colorScheme.tertiary,
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Previous month comparison
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Geçen Ay Karşılaştırması',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            _ComparisonRow(
              title: 'Satış',
              current: metrics.currentMonth.monthlySalesCount,
              previous: metrics.previousMonth.monthlySalesCount,
              unit: 'adet',
            ),
            _ComparisonRow(
              title: 'Kar',
              current: metrics.currentMonth.monthlyProfit,
              previous: metrics.previousMonth.monthlyProfit,
              unit: '₺',
              isCurrency: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _MetricItem({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  final String title;
  final num current;
  final num previous;
  final String unit;
  final bool isCurrency;

  const _ComparisonRow({
    required this.title,
    required this.current,
    required this.previous,
    required this.unit,
    this.isCurrency = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final difference = current - previous;
    final percentageChange = previous != 0 ? (difference / previous * 100) : 0;
    final isPositive = difference >= 0;
    
    String formatValue(num value) {
      if (isCurrency) {
        return NumberFormat.currency(
          locale: 'tr_TR',
          symbol: '₺',
          decimalDigits: 0,
        ).format(value);
      }
      return '${value.toInt()} $unit';
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: theme.textTheme.bodyMedium,
          ),
          Row(
            children: [
              Text(
                formatValue(current),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isPositive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 12,
                      color: isPositive ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${percentageChange.abs().toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isPositive ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}