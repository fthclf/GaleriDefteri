import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/customer_providers.dart';
import '../widgets/customer_info_card.dart';
import '../widgets/customer_meetings_card.dart';
import '../widgets/customer_interested_vehicles_card.dart';
import '../../domain/entities/customer.dart';
import 'edit_customer_screen.dart';
import 'add_meeting_screen.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';

class CustomerDetailScreen extends ConsumerWidget {
  final String customerId;

  const CustomerDetailScreen({
    super.key,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final customersAsync = ref.watch(customersProvider);
    
    return customersAsync.when(
      data: (customers) {
        final customer = customers.firstWhere(
          (c) => c.id == customerId,
          orElse: () => throw Exception('Customer not found'),
        );
        
        return Scaffold(
          backgroundColor: theme.colorScheme.surface,
          appBar: AppBar(
            title: Text(
              customer.ad,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.call),
                onPressed: () => _callCustomer(context, customer.telefon),
              ),
              IconButton(
                icon: const Icon(Icons.message),
                onPressed: () => _messageCustomer(context, customer.telefon),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => EditCustomerScreen(customer: customer),
                    ),
                  );
                },
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'delete':
                      _showDeleteConfirmation(context, ref, customer);
                      break;
                    case 'share':
                      _shareCustomer(context, customer);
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
              ref.invalidate(customersProvider);
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Customer info card
                  CustomerInfoCard(customer: customer),
                  
                  const SizedBox(height: 16),
                  
                  // Interested vehicles card
                  CustomerInterestedVehiclesCard(customer: customer),
                  
                  const SizedBox(height: 16),
                  
                  // Meetings card
                  CustomerMeetingsCard(customer: customer),
                  
                  const SizedBox(height: 100), // Space for FAB
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => AddMeetingScreen(customer: customer),
                ),
              );
            },
            icon: const Icon(Icons.add_comment),
            label: const Text('Görüşme Ekle'),
            backgroundColor: theme.colorScheme.secondary,
            foregroundColor: theme.colorScheme.onSecondary,
          ),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(
          title: const Text('Müşteri Detayı'),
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
          message: 'Müşteri bilgileri yüklenirken hata oluştu',
          onRetry: () => ref.invalidate(customersProvider),
        ),
      ),
    );
  }

  void _callCustomer(BuildContext context, String phoneNumber) {
    // TODO: Implement phone call functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Arama özelliği yakında eklenecek'),
      ),
    );
  }

  void _messageCustomer(BuildContext context, String phoneNumber) {
    // TODO: Implement SMS functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mesaj özelliği yakında eklenecek'),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, Customer customer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Müşteriyi Sil'),
        content: Text(
          '${customer.ad} adlı müşteriyi silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.',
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
                await ref.read(customerNotifierProvider.notifier).deleteCustomer(customer.id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Müşteri başarıyla silindi'),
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

  void _shareCustomer(BuildContext context, Customer customer) {
    final shareText = '''
Müşteri: ${customer.ad}
Telefon: ${customer.telefon}
Kayıt Tarihi: ${DateFormat('dd/MM/yyyy').format(customer.olusturmaTarihi)}
${customer.ilgilenilenAraclar.isNotEmpty ? 'İlgilendiği Araç Sayısı: ${customer.ilgilenilenAraclar.length}' : ''}

Galeri Pro ile paylaşıldı
    ''';
    
    // TODO: Implement actual sharing
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Paylaşım özelliği yakında eklenecek'),
      ),
    );
  }
}