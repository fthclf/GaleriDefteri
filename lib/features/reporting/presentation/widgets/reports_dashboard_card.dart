import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/dashboard_metrics.dart';

class ReportsDashboardCard extends StatelessWidget {
  final DashboardMetrics metrics;
  final DateTime startDate;
  final DateTime endDate;

  const ReportsDashboardCard({
    super.key,
    required this.metrics,
    required this.startDate,
    required this.endDate,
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dönem Özeti',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${endDate.difference(startDate).inDays + 1} gün',
                    style: TextStyle(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Main metrics grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _MetricCard(
                  icon: Icons.inventory,
                  title: 'Toplam Stok Değeri',
                  value: currencyFormatter.format(metrics.currentMonth.totalStockValue),
                  color: theme.colorScheme.primary,
                  subtitle: 'Mevcut stok',
                ),
                _MetricCard(
                  icon: Icons.trending_up,
                  title: 'Satılan Araç',
                  value: '${metrics.currentMonth.monthlySalesCount}',
                  color: theme.colorScheme.secondary,
                  subtitle: 'Bu dönemde',
                ),
                _MetricCard(
                  icon: Icons.account_balance_wallet,
                  title: 'Toplam Kar',
                  value: currencyFormatter.format(metrics.currentMonth.monthlyProfit),
                  color: metrics.currentMonth.monthlyProfit >= 0 ? Colors.green : Colors.red,
                  subtitle: metrics.currentMonth.monthlyProfit >= 0 ? 'Kar' : 'Zarar',
                ),
                _MetricCard(
                  icon: Icons.directions_car,
                  title: 'Stokta Araç',
                  value: '${metrics.currentMonth.monthlySalesCount}', // Using sales count as placeholder
                  color: Colors.blue,
                  subtitle: 'Satışa hazır',
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Performance indicators
            const Divider(),
            const SizedBox(height: 16),
            Text(
              'Performans Göstergeleri',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            
            _PerformanceIndicator(
              title: 'Satış Performansı',
              current: metrics.currentMonth.monthlySalesCount.toDouble(),
              previous: metrics.previousMonth.monthlySalesCount.toDouble(),
              unit: 'araç',
              icon: Icons.trending_up,
            ),
            
            const SizedBox(height: 8),
            
            _PerformanceIndicator(
              title: 'Kar Performansı',
              current: metrics.currentMonth.monthlyProfit,
              previous: metrics.previousMonth.monthlyProfit,
              unit: '₺',
              icon: Icons.account_balance_wallet,
              isCurrency: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final String subtitle;

  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    required this.subtitle,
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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                icon,
                color: color,
                size: 24,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  subtitle,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _PerformanceIndicator extends StatelessWidget {
  final String title;
  final double current;
  final double previous;
  final String unit;
  final IconData icon;
  final bool isCurrency;

  const _PerformanceIndicator({
    required this.title,
    required this.current,
    required this.previous,
    required this.unit,
    required this.icon,
    this.isCurrency = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final difference = current - previous;
    final percentageChange = previous != 0 ? (difference / previous * 100) : 0;
    final isPositive = difference >= 0;
    
    String formatValue(double value) {
      if (isCurrency) {
        return NumberFormat.currency(
          locale: 'tr_TR',
          symbol: '₺',
          decimalDigits: 0,
        ).format(value);
      }
      return '${value.toInt()} $unit';
    }
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: theme.colorScheme.primary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Mevcut: ${formatValue(current)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isPositive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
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
    );
  }
}