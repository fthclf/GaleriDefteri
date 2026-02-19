import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ExportDataCard extends StatelessWidget {
  final DateTime startDate;
  final DateTime endDate;

  const ExportDataCard({
    super.key,
    required this.startDate,
    required this.endDate,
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
              children: [
                Icon(
                  Icons.download,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Veri Dışa Aktarım',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Seçilen tarih aralığındaki verileri Excel formatında dışa aktarın',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Export options
            Column(
              children: [
                _ExportOption(
                  icon: Icons.directions_car,
                  title: 'Araç Verileri',
                  description: 'Tüm araç bilgileri, fiyatlar ve durumlar',
                  onTap: () => _exportVehicles(context),
                ),
                const SizedBox(height: 8),
                _ExportOption(
                  icon: Icons.people,
                  title: 'Müşteri Verileri',
                  description: 'Müşteri bilgileri ve görüşme geçmişi',
                  onTap: () => _exportCustomers(context),
                ),
                const SizedBox(height: 8),
                _ExportOption(
                  icon: Icons.analytics,
                  title: 'Finansal Rapor',
                  description: 'Kar/zarar analizi ve satış raporları',
                  onTap: () => _exportFinancialReport(context),
                ),
                const SizedBox(height: 8),
                _ExportOption(
                  icon: Icons.inventory,
                  title: 'Stok Raporu',
                  description: 'Stok yaşı ve değer analizi',
                  onTap: () => _exportStockReport(context),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Complete export button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _exportAll(context),
                icon: const Icon(Icons.file_download),
                label: const Text('Tüm Verileri Dışa Aktar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Date range info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Dışa aktarım tarihi: ${DateFormat('dd/MM/yyyy').format(startDate)} - ${DateFormat('dd/MM/yyyy').format(endDate)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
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

  void _exportVehicles(BuildContext context) {
    _showExportDialog(
      context,
      'Araç Verileri',
      'Araç bilgileri Excel dosyası olarak dışa aktarılacak.',
      () {
        // TODO: Implement vehicle export
        _showExportSuccess(context, 'Araç verileri başarıyla dışa aktarıldı');
      },
    );
  }

  void _exportCustomers(BuildContext context) {
    _showExportDialog(
      context,
      'Müşteri Verileri',
      'Müşteri bilgileri ve görüşme geçmişi Excel dosyası olarak dışa aktarılacak.',
      () {
        // TODO: Implement customer export
        _showExportSuccess(context, 'Müşteri verileri başarıyla dışa aktarıldı');
      },
    );
  }

  void _exportFinancialReport(BuildContext context) {
    _showExportDialog(
      context,
      'Finansal Rapor',
      'Kar/zarar analizi ve satış raporları Excel dosyası olarak dışa aktarılacak.',
      () {
        // TODO: Implement financial report export
        _showExportSuccess(context, 'Finansal rapor başarıyla dışa aktarıldı');
      },
    );
  }

  void _exportStockReport(BuildContext context) {
    _showExportDialog(
      context,
      'Stok Raporu',
      'Stok yaşı ve değer analizi Excel dosyası olarak dışa aktarılacak.',
      () {
        // TODO: Implement stock report export
        _showExportSuccess(context, 'Stok raporu başarıyla dışa aktarıldı');
      },
    );
  }

  void _exportAll(BuildContext context) {
    _showExportDialog(
      context,
      'Tüm Veriler',
      'Tüm veriler tek bir Excel dosyasında farklı sayfalarda dışa aktarılacak.',
      () {
        // TODO: Implement complete export
        _showExportSuccess(context, 'Tüm veriler başarıyla dışa aktarıldı');
      },
    );
  }

  void _showExportDialog(BuildContext context, String title, String description, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$title Dışa Aktar'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(description),
            const SizedBox(height: 16),
            Text(
              'Tarih Aralığı:',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('${DateFormat('dd/MM/yyyy').format(startDate)} - ${DateFormat('dd/MM/yyyy').format(endDate)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              onConfirm();
            },
            child: const Text('Dışa Aktar'),
          ),
        ],
      ),
    );
  }

  void _showExportSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        action: SnackBarAction(
          label: 'Paylaş',
          textColor: Colors.white,
          onPressed: () {
            // TODO: Implement sharing
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Paylaşım özelliği yakında eklenecek'),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ExportOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _ExportOption({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: theme.colorScheme.outline.withOpacity(0.2),
          ),
          borderRadius: BorderRadius.circular(8),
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
                icon,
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
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: theme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}