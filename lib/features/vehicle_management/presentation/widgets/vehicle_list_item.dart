import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/vehicle.dart';

class VehicleListItem extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback onTap;

  const VehicleListItem({
    super.key,
    required this.vehicle,
    required this.onTap,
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
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row with plaka and status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    vehicle.plaka,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  _StatusChip(status: vehicle.durum),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Vehicle info
              Text(
                '${vehicle.marka} ${vehicle.model} (${vehicle.modelYili})',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Financial info row
              Row(
                children: [
                  Expanded(
                    child: _InfoItem(
                      icon: Icons.shopping_cart,
                      label: 'Alış',
                      value: currencyFormatter.format(vehicle.alisFiyati),
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  if (vehicle.satisFiyati != null) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InfoItem(
                        icon: Icons.sell,
                        label: 'Satış',
                        value: currencyFormatter.format(vehicle.satisFiyati!),
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ],
                  if (vehicle.netKar != null) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InfoItem(
                        icon: vehicle.hasLoss ? Icons.trending_down : Icons.trending_up,
                        label: vehicle.hasLoss ? 'Zarar' : 'Kar',
                        value: currencyFormatter.format(vehicle.netKar!.abs()),
                        color: vehicle.hasLoss ? Colors.red : Colors.green,
                      ),
                    ),
                  ],
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Bottom row with stock age and expenses
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (vehicle.durum == VehicleStatus.stokta) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 16,
                          color: _getStockAgeColor(vehicle.stokYasi),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          vehicle.formattedStockAgeDisplay,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _getStockAgeColor(vehicle.stokYasi),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (vehicle.stockAgeWarningLevel > 0) ...[
                          const SizedBox(width: 4),
                          Icon(
                            vehicle.stockAgeWarningLevel == 2 ? Icons.error : Icons.warning,
                            size: 16,
                            color: vehicle.stockAgeWarningLevel == 2 ? Colors.red : Colors.orange,
                          ),
                        ],
                      ],
                    ),
                  ] else ...[
                    Text(
                      _formatDate(vehicle.alisTarihi),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  
                  if (vehicle.masraflar.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${vehicle.masraflar.length} masraf',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              
              // Photos indicator
              if (vehicle.fotograflar.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.photo_library,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${vehicle.fotograflar.length} fotoğraf',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStockAgeColor(int stockAge) {
    if (stockAge > 90) return Colors.red;
    if (stockAge > 60) return Colors.orange;
    if (stockAge > 30) return Colors.blue;
    return Colors.green;
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}

class _StatusChip extends StatelessWidget {
  final VehicleStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    Color backgroundColor;
    Color textColor;
    String text;
    
    switch (status) {
      case VehicleStatus.stokta:
        backgroundColor = Colors.blue.withOpacity(0.1);
        textColor = Colors.blue;
        text = 'Stokta';
        break;
      case VehicleStatus.rezerve:
        backgroundColor = Colors.orange.withOpacity(0.1);
        textColor = Colors.orange;
        text = 'Rezerve';
        break;
      case VehicleStatus.satildi:
        backgroundColor = Colors.green.withOpacity(0.1);
        textColor = Colors.green;
        text = 'Satıldı';
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: color,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}