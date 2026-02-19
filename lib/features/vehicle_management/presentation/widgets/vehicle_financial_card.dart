import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/vehicle.dart';

class VehicleFinancialCard extends StatelessWidget {
  final Vehicle vehicle;

  const VehicleFinancialCard({
    super.key,
    required this.vehicle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormatter = NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '₺',
      decimalDigits: 2,
    );
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mali Bilgiler',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Financial metrics
            Column(
              children: [
                _FinancialRow(
                  icon: Icons.shopping_cart,
                  label: 'Alış Fiyatı',
                  value: currencyFormatter.format(vehicle.alisFiyati),
                  color: theme.colorScheme.primary,
                ),
                
                if (vehicle.masraflar.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _FinancialRow(
                    icon: Icons.receipt_long,
                    label: 'Toplam Masraflar',
                    value: currencyFormatter.format(
                      vehicle.masraflar.fold(0.0, (sum, expense) => sum + expense.amount),
                    ),
                    color: Colors.orange,
                  ),
                ],
                
                const SizedBox(height: 8),
                _FinancialRow(
                  icon: Icons.calculate,
                  label: 'Toplam Maliyet',
                  value: currencyFormatter.format(vehicle.toplamMaliyet),
                  color: Colors.red,
                  isTotal: true,
                ),
                
                if (vehicle.satisFiyati != null) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  
                  _FinancialRow(
                    icon: Icons.sell,
                    label: 'Satış Fiyatı',
                    value: currencyFormatter.format(vehicle.satisFiyati!),
                    color: theme.colorScheme.secondary,
                  ),
                  
                  const SizedBox(height: 8),
                  _FinancialRow(
                    icon: vehicle.hasLoss ? Icons.trending_down : Icons.trending_up,
                    label: vehicle.hasLoss ? 'Zarar' : (vehicle.isProfitable ? 'Kar' : 'Başabaş'),
                    value: vehicle.netKar != null 
                        ? currencyFormatter.format(vehicle.netKar!.abs())
                        : '0,00 ₺',
                    color: vehicle.hasLoss ? Colors.red : (vehicle.isProfitable ? Colors.green : Colors.grey),
                    isTotal: true,
                  ),
                  
                  // Profit margin
                  if (vehicle.profitMargin != null) ...[
                    const SizedBox(height: 8),
                    _FinancialRow(
                      icon: Icons.percent,
                      label: 'Kar Marjı',
                      value: '${vehicle.profitMargin!.toStringAsFixed(1)}%',
                      color: vehicle.profitMargin! >= 0 ? Colors.green : Colors.red,
                    ),
                  ],
                ],
              ],
            ),
            
            // Financial summary
            if (vehicle.netKar != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (vehicle.hasLoss ? Colors.red : Colors.green).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: vehicle.hasLoss ? Colors.red : Colors.green,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      vehicle.hasLoss ? Icons.warning_outlined : Icons.check_circle_outline,
                      color: vehicle.hasLoss ? Colors.red : Colors.green,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        vehicle.formattedProfitDisplay,
                        style: TextStyle(
                          color: vehicle.hasLoss ? Colors.red : Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: theme.colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kar/zarar hesaplaması için satış fiyatı girilmesi gerekiyor',
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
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

class _FinancialRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool isTotal;

  const _FinancialRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isTotal ? 12 : 8,
        horizontal: isTotal ? 12 : 0,
      ),
      decoration: isTotal
          ? BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withOpacity(0.3)),
            )
          : null,
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: isTotal ? 24 : 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
                color: isTotal ? color : null,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}