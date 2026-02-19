import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateRangeSelector extends StatelessWidget {
  final DateTime startDate;
  final DateTime endDate;
  final String selectedPeriod;
  final Function(DateTime, DateTime, String) onDateRangeChanged;

  const DateRangeSelector({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.selectedPeriod,
    required this.onDateRangeChanged,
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
              'Tarih Aralığı',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Quick period buttons
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _PeriodChip(
                  label: 'Son 30 Gün',
                  value: 'last30',
                  isSelected: selectedPeriod == 'last30',
                  onTap: () => _selectPeriod('last30'),
                ),
                _PeriodChip(
                  label: 'Son 90 Gün',
                  value: 'last90',
                  isSelected: selectedPeriod == 'last90',
                  onTap: () => _selectPeriod('last90'),
                ),
                _PeriodChip(
                  label: 'Bu Ay',
                  value: 'thisMonth',
                  isSelected: selectedPeriod == 'thisMonth',
                  onTap: () => _selectPeriod('thisMonth'),
                ),
                _PeriodChip(
                  label: 'Geçen Ay',
                  value: 'lastMonth',
                  isSelected: selectedPeriod == 'lastMonth',
                  onTap: () => _selectPeriod('lastMonth'),
                ),
                _PeriodChip(
                  label: 'Özel Aralık',
                  value: 'custom',
                  isSelected: selectedPeriod == 'custom',
                  onTap: () => _selectCustomRange(context),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Selected date range display
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.colorScheme.primary.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.date_range,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${DateFormat('dd/MM/yyyy').format(startDate)} - ${DateFormat('dd/MM/yyyy').format(endDate)}',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${endDate.difference(startDate).inDays + 1} gün',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectPeriod(String period) {
    final now = DateTime.now();
    DateTime start, end;
    
    switch (period) {
      case 'last30':
        start = now.subtract(const Duration(days: 30));
        end = now;
        break;
      case 'last90':
        start = now.subtract(const Duration(days: 90));
        end = now;
        break;
      case 'thisMonth':
        start = DateTime(now.year, now.month, 1);
        end = now;
        break;
      case 'lastMonth':
        final lastMonth = DateTime(now.year, now.month - 1, 1);
        start = lastMonth;
        end = DateTime(now.year, now.month, 0); // Last day of previous month
        break;
      default:
        return;
    }
    
    onDateRangeChanged(start, end, period);
  }

  Future<void> _selectCustomRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: startDate, end: endDate),
    );
    
    if (picked != null) {
      onDateRangeChanged(picked.start, picked.end, 'custom');
    }
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final String value;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.value,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected 
              ? theme.colorScheme.primary 
              : theme.colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected 
                ? theme.colorScheme.primary 
                : theme.colorScheme.outline.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected 
                ? theme.colorScheme.onPrimary 
                : theme.colorScheme.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}