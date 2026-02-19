import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/vehicle_providers.dart';
import '../widgets/vehicle_list_item.dart';
import '../widgets/vehicle_search_bar.dart';
import '../widgets/vehicle_filter_chips.dart';
import '../../domain/entities/vehicle.dart';
import 'add_vehicle_screen.dart';
import 'vehicle_detail_screen.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../core/services/lazy_loading_service.dart';
import '../../../../core/services/cache_service.dart';

class VehicleListScreen extends ConsumerStatefulWidget {
  const VehicleListScreen({super.key});

  @override
  ConsumerState<VehicleListScreen> createState() => _VehicleListScreenState();
}

class _VehicleListScreenState extends ConsumerState<VehicleListScreen> {
  String _searchQuery = '';
  VehicleStatus? _statusFilter;
  int? _stockAgeFilter; // null, 30, 60, 90
  String _sortBy = 'alisTarihi'; // alisTarihi, marka, stokYasi, kar
  bool _sortAscending = false;
  
  late LazyLoadingService<Vehicle> _lazyLoadingService;
  late ScrollController _scrollController;
  
  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _initializeLazyLoading();
    
    // Add scroll listener for lazy loading
    _scrollController.addListener(_onScroll);
  }
  
  void _initializeLazyLoading() {
    _lazyLoadingService = LazyLoadingService<Vehicle>(
      loadData: (page, pageSize) async {
        // Load from repository
        final vehiclesAsync = ref.read(vehiclesProvider);
        return vehiclesAsync.when(
          data: (allVehicles) {
            final filteredVehicles = _filterAndSortVehicles(allVehicles);
            final startIndex = page * pageSize;
            final endIndex = (startIndex + pageSize).clamp(0, filteredVehicles.length);
            
            if (startIndex >= filteredVehicles.length) {
              return <Vehicle>[];
            }
            
            final pageData = filteredVehicles.sublist(startIndex, endIndex);
            return pageData;
          },
          loading: () => <Vehicle>[],
          error: (_, __) => <Vehicle>[],
        );
      },
      pageSize: 20,
    );
    
    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _lazyLoadingService.loadInitial();
    });
  }
  
  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      _lazyLoadingService.loadMore();
    }
  }
  
  @override
  void dispose() {
    _scrollController.dispose();
    _lazyLoadingService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vehiclesAsync = ref.watch(vehiclesProvider);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text(
          'Araçlar',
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
                  builder: (context) => const AddVehicleScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filters
          Container(
            color: theme.colorScheme.primary,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: VehicleSearchBar(
                    onSearchChanged: (query) {
                      setState(() {
                        _searchQuery = query;
                      });
                    },
                  ),
                ),
                VehicleFilterChips(
                  statusFilter: _statusFilter,
                  stockAgeFilter: _stockAgeFilter,
                  onStatusFilterChanged: (status) {
                    setState(() {
                      _statusFilter = status;
                    });
                  },
                  onStockAgeFilterChanged: (days) {
                    setState(() {
                      _stockAgeFilter = days;
                    });
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          
          // Vehicle list with lazy loading
          Expanded(
            child: StreamBuilder<LazyLoadingState<Vehicle>>(
              stream: _lazyLoadingService.stateStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: LoadingWidget());
                }
                
                final state = snapshot.data!;
                
                if (state.hasError && state.items.isEmpty) {
                  return ErrorDisplayWidget(
                    message: 'Araçlar yüklenirken hata oluştu',
                    onRetry: () => _lazyLoadingService.refresh(),
                  );
                }
                
                if (state.isEmpty) {
                  return _buildEmptyState();
                }
                
                return RefreshIndicator(
                  onRefresh: () async {
                    await _lazyLoadingService.refresh();
                    ref.invalidate(vehiclesProvider);
                  },
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: state.items.length + (state.hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Show loading indicator at the end
                      if (index == state.items.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      
                      final vehicle = state.items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: VehicleListItem(
                          vehicle: vehicle,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => VehicleDetailScreen(
                                  vehicleId: vehicle.id,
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
            ),
          ),
        ],
      ),
    );
  }

  List<Vehicle> _filterAndSortVehicles(List<Vehicle> vehicles) {
    var filtered = vehicles.where((vehicle) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!vehicle.plaka.toLowerCase().contains(query) &&
            !vehicle.marka.toLowerCase().contains(query) &&
            !vehicle.model.toLowerCase().contains(query)) {
          return false;
        }
      }
      
      // Status filter
      if (_statusFilter != null && vehicle.durum != _statusFilter) {
        return false;
      }
      
      // Stock age filter
      if (_stockAgeFilter != null) {
        if (vehicle.durum != VehicleStatus.stokta) {
          return false;
        }
        if (vehicle.stokYasi <= _stockAgeFilter!) {
          return false;
        }
      }
      
      return true;
    }).toList();
    
    // Sort
    filtered.sort((a, b) {
      int comparison = 0;
      
      switch (_sortBy) {
        case 'alisTarihi':
          comparison = a.alisTarihi.compareTo(b.alisTarihi);
          break;
        case 'marka':
          comparison = a.marka.compareTo(b.marka);
          break;
        case 'stokYasi':
          comparison = a.stokYasi.compareTo(b.stokYasi);
          break;
        case 'kar':
          final aKar = a.netKar ?? 0;
          final bKar = b.netKar ?? 0;
          comparison = aKar.compareTo(bKar);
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
            Icons.directions_car_outlined,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty || _statusFilter != null || _stockAgeFilter != null
                ? 'Arama kriterlerine uygun araç bulunamadı'
                : 'Henüz araç eklenmemiş',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty || _statusFilter != null || _stockAgeFilter != null
                ? 'Filtreleri temizleyerek tekrar deneyin'
                : 'İlk aracınızı eklemek için + butonuna tıklayın',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (_searchQuery.isNotEmpty || _statusFilter != null || _stockAgeFilter != null) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _searchQuery = '';
                  _statusFilter = null;
                  _stockAgeFilter = null;
                });
                _lazyLoadingService.refresh();
              },
              child: const Text('Filtreleri Temizle'),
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
              title: 'Alış Tarihi',
              value: 'alisTarihi',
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
              title: 'Marka',
              value: 'marka',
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
              title: 'Stok Yaşı',
              value: 'stokYasi',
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
              title: 'Kar/Zarar',
              value: 'kar',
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
  
  /// Helper method to map Vehicle to Map for caching
  Map<String, dynamic> _vehicleToMap(Vehicle vehicle) {
    return {
      'id': vehicle.id,
      'plaka': vehicle.plaka,
      'marka': vehicle.marka,
      'model': vehicle.model,
      'modelYili': vehicle.modelYili,
      'alisFiyati': vehicle.alisFiyati,
      'satisFiyati': vehicle.satisFiyati,
      'masraflar': vehicle.masraflar.map((e) => {
        'id': e.id,
        'vehicleId': e.vehicleId,
        'aciklama': e.aciklama,
        'amount': e.amount,
        'tarih': e.tarih.toIso8601String(),
        'tur': e.tur.name,
      }).toList(),
      'alisTarihi': vehicle.alisTarihi.toIso8601String(),
      'durum': vehicle.durum.name,
      'notlar': vehicle.notlar,
      'fotograflar': vehicle.fotograflar,
      'galleryId': vehicle.galleryId,
    };
  }
  
  /// Helper method to map Map to Vehicle for caching
  Vehicle _mapToVehicle(Map<String, dynamic> data) {
    return Vehicle(
      id: data['id'] as String,
      plaka: data['plaka'] as String,
      marka: data['marka'] as String,
      model: data['model'] as String,
      modelYili: data['modelYili'] as int,
      alisFiyati: (data['alisFiyati'] as num).toDouble(),
      satisFiyati: data['satisFiyati'] != null ? (data['satisFiyati'] as num).toDouble() : null,
      masraflar: (data['masraflar'] as List<dynamic>).map((e) => Expense(
        id: e['id'] as String,
        vehicleId: e['vehicleId'] as String,
        aciklama: e['aciklama'] as String,
        amount: (e['amount'] as num).toDouble(),
        tarih: DateTime.parse(e['tarih'] as String),
        tur: ExpenseType.values.firstWhere((type) => type.name == e['tur']),
      )).toList(),
      alisTarihi: DateTime.parse(data['alisTarihi'] as String),
      durum: VehicleStatus.values.firstWhere((status) => status.name == data['durum']),
      notlar: data['notlar'] as String?,
      fotograflar: List<String>.from(data['fotograflar'] ?? []),
      galleryId: data['galleryId'] as String,
    );
  }
}