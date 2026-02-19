import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../widgets/reports_dashboard_card.dart';
import '../widgets/monthly_summary_card.dart';
import '../widgets/export_data_card.dart';
import '../widgets/date_range_selector.dart';
import '../providers/reporting_providers.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  String _selectedPeriod = 'last30'; // last30, last90, thisMonth, lastMonth, custom

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dashboardMetrics = ref.watch(getDashboardMetricsProvider);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text(
          'Raporlar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(getDashboardMetricsProvider);
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'export_all':
                  _exportAllData();
                  break;
                case 'share':
                  _shareReport();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export_all',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Tüm Verileri Dışa Aktar'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share),
                    SizedBox(width: 8),
                    Text('Raporu Paylaş'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(getDashboardMetricsProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Date range selector
              DateRangeSelector(
                startDate: _startDate,
                endDate: _endDate,
                selectedPeriod: _selectedPeriod,
                onDateRangeChanged: (start, end, period) {
                  setState(() {
                    _startDate = start;
                    _endDate = end;
                    _selectedPeriod = period;
                  });
                  // Refresh data with new date range
                  ref.invalidate(getDashboardMetricsProvider);
                },
              ),
              
              const SizedBox(height: 16),
              
              // Dashboard metrics
              FutureBuilder(
                future: dashboardMetrics(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                      height: 200,
                      child: Center(child: LoadingWidget()),
                    );
                  }
                  
                  return snapshot.data?.fold(
                    (failure) => ErrorDisplayWidget(
                      message: 'Veriler yüklenirken hata oluştu',
                      onRetry: () => ref.invalidate(getDashboardMetricsProvider),
                    ),
                    (metrics) => ReportsDashboardCard(
                      metrics: metrics,
                      startDate: _startDate,
                      endDate: _endDate,
                    ),
                  ) ?? const SizedBox.shrink();
                },
              ),
              
              const SizedBox(height: 16),
              
              // Monthly summary
              MonthlySummaryCard(
                startDate: _startDate,
                endDate: _endDate,
              ),
              
              const SizedBox(height: 16),
              
              // Export data card
              ExportDataCard(
                startDate: _startDate,
                endDate: _endDate,
              ),
              
              const SizedBox(height: 16),
              
              // Quick stats cards
              Row(
                children: [
                  Expanded(
                    child: _QuickStatCard(
                      title: 'Toplam Araç',
                      value: '0', // TODO: Get from data
                      icon: Icons.directions_car,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickStatCard(
                      title: 'Toplam Müşteri',
                      value: '0', // TODO: Get from data
                      icon: Icons.people,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: _QuickStatCard(
                      title: 'Ortalama Kar',
                      value: '₺0', // TODO: Get from data
                      icon: Icons.trending_up,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickStatCard(
                      title: 'Ortalama Stok Yaşı',
                      value: '0 gün', // TODO: Get from data
                      icon: Icons.schedule,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Info card
              Card(
                color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Rapor Bilgileri',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '• Raporlar seçilen tarih aralığına göre hesaplanır\n'
                        '• Veriler gerçek zamanlı olarak güncellenir\n'
                        '• Excel formatında dışa aktarım yapabilirsiniz\n'
                        '• Raporları WhatsApp veya e-posta ile paylaşabilirsiniz',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _exportAllData() {
    // TODO: Implement export all data functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Veri dışa aktarma özelliği yakında eklenecek'),
      ),
    );
  }

  void _shareReport() {
    // TODO: Implement share report functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Rapor paylaşma özelliği yakında eklenecek'),
      ),
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _QuickStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}