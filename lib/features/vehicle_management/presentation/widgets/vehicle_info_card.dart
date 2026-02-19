import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/vehicle.dart';

class VehicleInfoCard extends StatelessWidget {
  final Vehicle vehicle;

  const VehicleInfoCard({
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
              'Araç Bilgileri',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Vehicle details grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 12,
              children: [
                _InfoItem(
                  label: 'Plaka',
                  value: vehicle.plaka,
                  icon: Icons.confirmation_number,
                ),
                _InfoItem(
                  label: 'Marka',
                  value: vehicle.marka,
                  icon: Icons.branding_watermark,
                ),
                _InfoItem(
                  label: 'Model',
                  value: vehicle.model,
                  icon: Icons.directions_car,
                ),
                _InfoItem(
                  label: 'Model Yılı',
                  value: vehicle.modelYili.toString(),
                  icon: Icons.calendar_today,
                ),
                _InfoItem(
                  label: 'Alış Tarihi',
                  value: DateFormat('dd/MM/yyyy').format(vehicle.alisTarihi),
                  icon: Icons.event,
                ),
                _InfoItem(
                  label: 'Galeri ID',
                  value: vehicle.galleryId.substring(0, 8) + '...',
                  icon: Icons.store,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}