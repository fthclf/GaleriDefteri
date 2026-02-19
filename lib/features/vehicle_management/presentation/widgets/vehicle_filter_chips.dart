import 'package:flutter/material.dart';
import '../../domain/entities/vehicle.dart';

class VehicleFilterChips extends StatelessWidget {
  final VehicleStatus? statusFilter;
  final int? stockAgeFilter;
  final Function(VehicleStatus?) onStatusFilterChanged;
  final Function(int?) onStockAgeFilterChanged;

  const VehicleFilterChips({
    super.key,
    required this.statusFilter,
    required this.stockAgeFilter,
    required this.onStatusFilterChanged,
    required this.onStockAgeFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          // Status filters
          _FilterChip(
            label: 'Tümü',
            isSelected: statusFilter == null,
            onTap: () => onStatusFilterChanged(null),
            color: theme.colorScheme.onPrimary,
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Stokta',
            isSelected: statusFilter == VehicleStatus.stokta,
            onTap: () => onStatusFilterChanged(VehicleStatus.stokta),
            color: Colors.blue,
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Rezerve',
            isSelected: statusFilter == VehicleStatus.rezerve,
            onTap: () => onStatusFilterChanged(VehicleStatus.rezerve),
            color: Colors.orange,
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Satıldı',
            isSelected: statusFilter == VehicleStatus.satildi,
            onTap: () => onStatusFilterChanged(VehicleStatus.satildi),
            color: Colors.green,
          ),
          
          const SizedBox(width: 16),
          Container(
            width: 1,
            color: theme.colorScheme.onPrimary.withOpacity(0.3),
          ),
          const SizedBox(width: 16),
          
          // Stock age filters
          _FilterChip(
            label: '30+ gün',
            isSelected: stockAgeFilter == 30,
            onTap: () => onStockAgeFilterChanged(stockAgeFilter == 30 ? null : 30),
            color: Colors.blue,
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: '60+ gün',
            isSelected: stockAgeFilter == 60,
            onTap: () => onStockAgeFilterChanged(stockAgeFilter == 60 ? null : 60),
            color: Colors.orange,
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: '90+ gün',
            isSelected: stockAgeFilter == 90,
            onTap: () => onStockAgeFilterChanged(stockAgeFilter == 90 ? null : 90),
            color: Colors.red,
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}