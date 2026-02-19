import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/customer_providers.dart';
import '../widgets/customer_list_item.dart';
import '../widgets/customer_search_bar.dart';
import '../../domain/entities/customer.dart';
import 'add_customer_screen.dart';
import 'customer_detail_screen.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';

class CustomerListScreen extends ConsumerStatefulWidget {
  const CustomerListScreen({super.key});

  @override
  ConsumerState<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends ConsumerState<CustomerListScreen> {
  String _searchQuery = '';
  String _sortBy = 'olusturmaTarihi'; // olusturmaTarihi, ad
  bool _sortAscending = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customersAsync = ref.watch(customersProvider);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text(
          'Müşteriler',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: _showSortOptions,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AddCustomerScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: theme.colorScheme.primary,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: CustomerSearchBar(
                onSearchChanged: (query) {
                  setState(() {
                    _searchQuery = query;
                  });
                },
              ),
            ),
          ),
          
          // Customer list
          Expanded(
            child: customersAsync.when(
              data: (customers) {
                final filteredCustomers = _filterAndSortCustomers(customers);
                
                if (filteredCustomers.isEmpty) {
                  return _buildEmptyState();
                }
                
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(customersProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredCustomers.length,
                    itemBuilder: (context, index) {
                      final customer = filteredCustomers[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: CustomerListItem(
                          customer: customer,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => CustomerDetailScreen(
                                  customerId: customer.id,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: LoadingWidget()),
              error: (error, stackTrace) => ErrorDisplayWidget(
                message: 'Müşteriler yüklenirken hata oluştu',
                onRetry: () => ref.invalidate(customersProvider),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddCustomerScreen(),
            ),
          );
        },
        icon: const Icon(Icons.person_add),
        label: const Text(
          'Müşteri Ekle',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: theme.colorScheme.secondary,
        foregroundColor: theme.colorScheme.onSecondary,
      ),
    );
  }

  List<Customer> _filterAndSortCustomers(List<Customer> customers) {
    var filtered = customers.where((customer) {
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!customer.ad.toLowerCase().contains(query) &&
            !customer.telefon.toLowerCase().contains(query)) {
          return false;
        }
      }
      return true;
    }).toList();
    
    // Sort
    filtered.sort((a, b) {
      int comparison = 0;
      
      switch (_sortBy) {
        case 'olusturmaTarihi':
          comparison = a.olusturmaTarihi.compareTo(b.olusturmaTarihi);
          break;
        case 'ad':
          comparison = a.ad.compareTo(b.ad);
          break;
      }
      
      return _sortAscending ? comparison : -comparison;
    });
    
    return filtered;
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty
                ? 'Arama kriterlerine uygun müşteri bulunamadı'
                : 'Henüz müşteri eklenmemiş',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? 'Arama terimini değiştirerek tekrar deneyin'
                : 'İlk müşterinizi eklemek için + butonuna tıklayın',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (_searchQuery.isNotEmpty) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _searchQuery = '';
                });
              },
              child: const Text('Aramayı Temizle'),
            ),
          ],
        ],
      ),
    );
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sıralama',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _SortOption(
              title: 'Ekleme Tarihi',
              value: 'olusturmaTarihi',
              currentSort: _sortBy,
              ascending: _sortAscending,
              onTap: (value, ascending) {
                setState(() {
                  _sortBy = value;
                  _sortAscending = ascending;
                });
                Navigator.pop(context);
              },
            ),
            _SortOption(
              title: 'İsim',
              value: 'ad',
              currentSort: _sortBy,
              ascending: _sortAscending,
              onTap: (value, ascending) {
                setState(() {
                  _sortBy = value;
                  _sortAscending = ascending;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SortOption extends StatelessWidget {
  final String title;
  final String value;
  final String currentSort;
  final bool ascending;
  final Function(String, bool) onTap;

  const _SortOption({
    required this.title,
    required this.value,
    required this.currentSort,
    required this.ascending,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = currentSort == value;
    
    return ListTile(
      title: Text(title),
      trailing: isSelected
          ? Icon(ascending ? Icons.arrow_upward : Icons.arrow_downward)
          : null,
      selected: isSelected,
      onTap: () {
        if (isSelected) {
          onTap(value, !ascending);
        } else {
          onTap(value, false);
        }
      },
    );
  }
}