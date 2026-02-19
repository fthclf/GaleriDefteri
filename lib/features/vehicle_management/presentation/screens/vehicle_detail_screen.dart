import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/vehicle_providers.dart';
import '../widgets/vehicle_photo_gallery.dart';
import '../widgets/vehicle_info_card.dart';
import '../widgets/vehicle_financial_card.dart';
import '../widgets/vehicle_expenses_card.dart';
import '../widgets/vehicle_status_card.dart';
import '../../domain/entities/vehicle.dart';
import 'edit_vehicle_screen.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';

class VehicleDetailScreen extends ConsumerWidget {
  final String vehicleId;

  const VehicleDetailScreen({
    super.key,
    required this.vehicleId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final vehiclesAsync = ref.watch(vehiclesProvider);
    
    return vehiclesAsync.when(
      data: (vehicles) {
        final vehicle = vehicles.firstWhere(
          (v) => v.id == vehicleId,
          orElse: () => throw Exception('Vehicle not found'),
        );
        
        return Scaffold(
          backgroundColor: theme.colorScheme.surface,
          appBar: AppBar(
            title: Text(
              vehicle.plaka,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => EditVehicleScreen(vehicle: vehicle),
                    ),
                  );
                },
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'delete':
                      _showDeleteConfirmation(context, ref, vehicle);
                      break;
                    case 'share':
                      _shareVehicle(context, vehicle);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'share',
                    child: Row(
                      children: [
                        Icon(Icons.share),
                        SizedBox(width: 8),
                        Text('Paylaş'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Sil', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(vehiclesProvider);
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Photo gallery
                  if (vehicle.fotograflar.isNotEmpty)
                    VehiclePhotoGallery(photos: vehicle.fotograflar),
                  
                  const SizedBox(height: 16),
                  
                  // Vehicle info card
                  VehicleInfoCard(vehicle: vehicle),
                  
                  const SizedBox(height: 16),
                  
                  // Status card
                  VehicleStatusCard(vehicle: vehicle),
                  
                  const SizedBox(height: 16),
                  
                  // Financial card
                  VehicleFinancialCard(vehicle: vehicle),
                  
                  const SizedBox(height: 16),
                  
                  // Expenses card
                  VehicleExpensesCard(vehicle: vehicle),
                  
                  // Notes section
                  if (vehicle.notlar != null && vehicle.notlar!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notlar',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              vehicle.notlar!,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 100), // Space for FAB
                ],
              ),
            ),
          ),
          floatingActionButton: vehicle.durum != VehicleStatus.satildi
              ? FloatingActionButton.extended(
                  onPressed: () {
                    _showQuickActions(context, ref, vehicle);
                  },
                  icon: const Icon(Icons.flash_on),
                  label: const Text('Hızlı İşlem'),
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: theme.colorScheme.onSecondary,
                )
              : null,
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(
          title: const Text('Araç Detayı'),
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
        ),
        body: const Center(child: LoadingWidget()),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(
          title: const Text('Hata'),
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
        ),
        body: ErrorDisplayWidget(
          message: 'Araç bilgileri yüklenirken hata oluştu',
          onRetry: () => ref.invalidate(vehiclesProvider),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, Vehicle vehicle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aracı Sil'),
        content: Text(
          '${vehicle.plaka} plakalı aracı silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await ref.read(vehicleNotifierProvider.notifier).deleteVehicle(vehicle.id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Araç başarıyla silindi'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Hata: ${e.toString()}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  void _shareVehicle(BuildContext context, Vehicle vehicle) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '₺',
      decimalDigits: 0,
    );
    
    final shareText = '''
${vehicle.marka} ${vehicle.model} (${vehicle.modelYili})
Plaka: ${vehicle.plaka}
Durum: ${_getStatusText(vehicle.durum)}
Alış Fiyatı: ${currencyFormatter.format(vehicle.alisFiyati)}
${vehicle.satisFiyati != null ? 'Satış Fiyatı: ${currencyFormatter.format(vehicle.satisFiyati!)}' : ''}
${vehicle.netKar != null ? 'Kar/Zarar: ${currencyFormatter.format(vehicle.netKar!)}' : ''}
${vehicle.durum == VehicleStatus.stokta ? 'Stok Yaşı: ${vehicle.stokYasi} gün' : ''}

Galeri Pro ile paylaşıldı
    ''';
    
    // TODO: Implement actual sharing
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Paylaşım özelliği yakında eklenecek'),
      ),
    );
  }

  void _showQuickActions(BuildContext context, WidgetRef ref, Vehicle vehicle) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Hızlı İşlemler',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            if (vehicle.durum == VehicleStatus.stokta) ...[
              ListTile(
                leading: const Icon(Icons.bookmark, color: Colors.orange),
                title: const Text('Rezerve Et'),
                onTap: () {
                  Navigator.pop(context);
                  _updateVehicleStatus(context, ref, vehicle, VehicleStatus.rezerve);
                },
              ),
              ListTile(
                leading: const Icon(Icons.sell, color: Colors.green),
                title: const Text('Satıldı Olarak İşaretle'),
                onTap: () {
                  Navigator.pop(context);
                  _showSellDialog(context, ref, vehicle);
                },
              ),
            ],
            
            if (vehicle.durum == VehicleStatus.rezerve) ...[
              ListTile(
                leading: const Icon(Icons.inventory, color: Colors.blue),
                title: const Text('Stoka Geri Al'),
                onTap: () {
                  Navigator.pop(context);
                  _updateVehicleStatus(context, ref, vehicle, VehicleStatus.stokta);
                },
              ),
              ListTile(
                leading: const Icon(Icons.sell, color: Colors.green),
                title: const Text('Satıldı Olarak İşaretle'),
                onTap: () {
                  Navigator.pop(context);
                  _showSellDialog(context, ref, vehicle);
                },
              ),
            ],
            
            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text('Masraf Ekle'),
              onTap: () {
                Navigator.pop(context);
                _showAddExpenseDialog(context, ref, vehicle);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSellDialog(BuildContext context, WidgetRef ref, Vehicle vehicle) {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Satış Fiyatı'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${vehicle.plaka} plakalı araç için satış fiyatını giriniz:'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Satış Fiyatı (₺)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              final price = double.tryParse(controller.text);
              if (price != null && price > 0) {
                Navigator.of(context).pop();
                _sellVehicle(context, ref, vehicle, price);
              }
            },
            child: const Text('Satıldı İşaretle'),
          ),
        ],
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context, WidgetRef ref, Vehicle vehicle) {
    // TODO: Implement add expense dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Masraf ekleme özelliği yakında eklenecek'),
      ),
    );
  }

  Future<void> _updateVehicleStatus(BuildContext context, WidgetRef ref, Vehicle vehicle, VehicleStatus newStatus) async {
    try {
      final updatedVehicle = vehicle.copyWith(durum: newStatus);
      await ref.read(vehicleNotifierProvider.notifier).updateVehicle(updatedVehicle);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Araç durumu ${_getStatusText(newStatus)} olarak güncellendi'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hata: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _sellVehicle(BuildContext context, WidgetRef ref, Vehicle vehicle, double salePrice) async {
    try {
      final updatedVehicle = vehicle.copyWith(
        durum: VehicleStatus.satildi,
        satisFiyati: salePrice,
      );
      await ref.read(vehicleNotifierProvider.notifier).updateVehicle(updatedVehicle);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Araç satıldı olarak işaretlendi'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hata: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getStatusText(VehicleStatus status) {
    switch (status) {
      case VehicleStatus.stokta:
        return 'Stokta';
      case VehicleStatus.rezerve:
        return 'Rezerve';
      case VehicleStatus.satildi:
        return 'Satıldı';
    }
  }
}