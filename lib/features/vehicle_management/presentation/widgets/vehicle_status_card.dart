import 'package:flutter/material.dart';
import '../../domain/entities/vehicle.dart';

class VehicleStatusCard extends StatelessWidget {
  final Vehicle vehicle;

  const VehicleStatusCard({
    super.key,
    required this.vehicle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Durum Bilgileri',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Status indicator
            Row(
              children: [
                _StatusIndicator(status: vehicle.durum),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getStatusTitle(vehicle.durum),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _getStatusDescription(vehicle.durum),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Stock age for vehicles in stock
            if (vehicle.durum == VehicleStatus.stokta) ...[
              const Divider(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    color: _getStockAgeColor(vehicle.stokYasi),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Stok Yaşı: ${vehicle.formattedStockAgeDisplay}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _getStockAgeColor(vehicle.stokYasi),
                    ),
                  ),
                  if (vehicle.stockAgeWarningLevel > 0) ...[
                    const SizedBox(width: 8),
                    Icon(
                      vehicle.stockAgeWarningLevel == 2 ? Icons.error : Icons.warning,
                      color: vehicle.stockAgeWarningLevel == 2 ? Colors.red : Colors.orange,
                      size: 20,
                    ),
                  ],
                ],
              ),
              
              // Stock age warning message
              if (vehicle.stockAgeWarningLevel > 0) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (vehicle.stockAgeWarningLevel == 2 ? Colors.red : Colors.orange)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: vehicle.stockAgeWarningLevel == 2 ? Colors.red : Colors.orange,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        vehicle.stockAgeWarningLevel == 2 ? Icons.error_outline : Icons.warning_outlined,
                        color: vehicle.stockAgeWarningLevel == 2 ? Colors.red : Colors.orange,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          vehicle.stockAgeWarningLevel == 2
                              ? 'Bu araç 90 günden fazla stokta bekliyor. Fiyat revizyonu düşünülebilir.'
                              : 'Bu araç 60 günden fazla stokta bekliyor. Takip edilmesi önerilir.',
                          style: TextStyle(
                            color: vehicle.stockAgeWarningLevel == 2 ? Colors.red : Colors.orange,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
            
            // Possible status transitions
            if (vehicle.durum != VehicleStatus.satildi) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                'Mümkün Durum Değişiklikleri',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _getPossibleTransitions(vehicle.durum)
                    .map((status) => Chip(
                          label: Text(
                            _getStatusTitle(status),
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: _getStatusColor(status).withOpacity(0.1),
                          side: BorderSide(color: _getStatusColor(status)),
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getStatusTitle(VehicleStatus status) {
    switch (status) {
      case VehicleStatus.stokta:
        return 'Stokta';
      case VehicleStatus.rezerve:
        return 'Rezerve';
      case VehicleStatus.satildi:
        return 'Satıldı';
    }
  }

  String _getStatusDescription(VehicleStatus status) {
    switch (status) {
      case VehicleStatus.stokta:
        return 'Araç satışa hazır durumda';
      case VehicleStatus.rezerve:
        return 'Araç müşteri tarafından rezerve edildi';
      case VehicleStatus.satildi:
        return 'Araç satış işlemi tamamlandı';
    }
  }

  Color _getStatusColor(VehicleStatus status) {
    switch (status) {
      case VehicleStatus.stokta:
        return Colors.blue;
      case VehicleStatus.rezerve:
        return Colors.orange;
      case VehicleStatus.satildi:
        return Colors.green;
    }
  }

  Color _getStockAgeColor(int stockAge) {
    if (stockAge > 90) return Colors.red;
    if (stockAge > 60) return Colors.orange;
    if (stockAge > 30) return Colors.blue;
    return Colors.green;
  }

  List<VehicleStatus> _getPossibleTransitions(VehicleStatus currentStatus) {
    switch (currentStatus) {
      case VehicleStatus.stokta:
        return [VehicleStatus.rezerve, VehicleStatus.satildi];
      case VehicleStatus.rezerve:
        return [VehicleStatus.stokta, VehicleStatus.satildi];
      case VehicleStatus.satildi:
        return [];
    }
  }
}

class _StatusIndicator extends StatelessWidget {
  final VehicleStatus status;

  const _StatusIndicator({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;
    
    switch (status) {
      case VehicleStatus.stokta:
        color = Colors.blue;
        icon = Icons.inventory;
        break;
      case VehicleStatus.rezerve:
        color = Colors.orange;
        icon = Icons.bookmark;
        break;
      case VehicleStatus.satildi:
        color = Colors.green;
        icon = Icons.check_circle;
        break;
    }
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Icon(
        icon,
        color: color,
        size: 24,
      ),
    );
  }
}