import 'package:flutter/material.dart';
import '../../domain/entities/customer.dart';

class CustomerInterestedVehiclesCard extends StatelessWidget {
  final Customer customer;

  const CustomerInterestedVehiclesCard({
    super.key,
    required this.customer,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'İlgilendiği Araçlar',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (customer.ilgilenilenAraclar.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${customer.ilgilenilenAraclar.length} adet',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            if (customer.ilgilenilenAraclar.isEmpty) ...[
              // Empty state
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.directions_car_outlined,
                      size: 48,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Henüz ilgilendiği araç yok',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Müşterinin ilgilendiği araçları buradan takip edebilirsiniz',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Interested vehicles list
              ...customer.ilgilenilenAraclar.map((vehicleId) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _VehicleItem(vehicleId: vehicleId),
              )),
            ],
            
            const SizedBox(height: 16),
            
            // Add vehicle button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  _showAddVehicleDialog(context);
                },
                icon: const Icon(Icons.add),
                label: const Text('Araç İlgisi Ekle'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddVehicleDialog(BuildContext context) {
    // TODO: Implement add vehicle interest dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Araç ilgisi ekleme özelliği yakında eklenecek'),
      ),
    );
  }
}

class _VehicleItem extends StatelessWidget {
  final String vehicleId;

  const _VehicleItem({required this.vehicleId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // TODO: Fetch actual vehicle data
    // For now, showing placeholder
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.directions_car,
              color: theme.colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Araç ID: ${vehicleId.substring(0, 8)}...',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Araç detayları yükleniyor...',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            color: Colors.red,
            onPressed: () {
              _removeVehicleInterest(context, vehicleId);
            },
          ),
        ],
      ),
    );
  }

  void _removeVehicleInterest(BuildContext context, String vehicleId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('İlgiyi Kaldır'),
        content: const Text('Bu aracı müşterinin ilgi listesinden kaldırmak istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implement remove vehicle interest
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('İlgi kaldırma özelliği yakında eklenecek'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Kaldır'),
          ),
        ],
      ),
    );
  }
}