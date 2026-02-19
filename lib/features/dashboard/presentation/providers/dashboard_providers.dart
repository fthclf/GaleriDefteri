import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../reporting/domain/entities/dashboard_metrics.dart';
import '../../../reporting/domain/usecases/get_dashboard_metrics.dart';
import '../../../reporting/presentation/providers/reporting_providers.dart';
import '../../../vehicle_management/domain/entities/vehicle.dart';
import '../../../vehicle_management/presentation/providers/vehicle_providers.dart';
import '../../../customer_management/domain/entities/customer.dart';
import '../../../customer_management/presentation/providers/customer_providers.dart';

// Dashboard metrics provider
final dashboardMetricsProvider = FutureProvider<DashboardMetrics>((ref) async {
  final getDashboardMetrics = ref.watch(getDashboardMetricsProvider);
  final result = await getDashboardMetrics();
  
  return result.fold(
    (failure) => throw Exception('Dashboard verisi yüklenirken hata oluştu'),
    (metrics) => metrics,
  );
});

// Recent vehicles provider (last 5 added)
final recentVehiclesProvider = Provider<List<Vehicle>>((ref) {
  final vehiclesAsync = ref.watch(vehiclesProvider);
  
  return vehiclesAsync.when(
    data: (vehicles) {
      final sortedVehicles = List<Vehicle>.from(vehicles)
        ..sort((a, b) => b.alisTarihi.compareTo(a.alisTarihi));
      return sortedVehicles.take(5).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Stock age summary provider
final stockAgeSummaryProvider = Provider<Map<String, int>>((ref) {
  final vehiclesAsync = ref.watch(vehiclesProvider);
  
  return vehiclesAsync.when(
    data: (vehicles) {
      final stockVehicles = vehicles.where((v) => v.durum == VehicleStatus.stokta);
      
      int under30 = 0;
      int between30And60 = 0;
      int between60And90 = 0;
      int over90 = 0;
      
      for (final vehicle in stockVehicles) {
        final stockAge = vehicle.stokYasi;
        if (stockAge < 30) {
          under30++;
        } else if (stockAge < 60) {
          between30And60++;
        } else if (stockAge < 90) {
          between60And90++;
        } else {
          over90++;
        }
      }
      
      return {
        'under30': under30,
        'between30And60': between30And60,
        'between60And90': between60And90,
        'over90': over90,
      };
    },
    loading: () => {
      'under30': 0,
      'between30And60': 0,
      'between60And90': 0,
      'over90': 0,
    },
    error: (_, __) => {
      'under30': 0,
      'between30And60': 0,
      'between60And90': 0,
      'over90': 0,
    },
  );
});

// Recent customers provider (last 5 added)
final recentCustomersProvider = Provider<List<Customer>>((ref) {
  final customersAsync = ref.watch(customersProvider);
  
  return customersAsync.when(
    data: (customers) {
      final sortedCustomers = List<Customer>.from(customers)
        ..sort((a, b) => b.olusturmaTarihi.compareTo(a.olusturmaTarihi));
      return sortedCustomers.take(5).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Critical stock alerts provider (vehicles over 90 days)
final criticalStockAlertsProvider = Provider<List<Vehicle>>((ref) {
  final vehiclesAsync = ref.watch(vehiclesProvider);
  
  return vehiclesAsync.when(
    data: (vehicles) {
      return vehicles
          .where((v) => v.durum == VehicleStatus.stokta && v.stokYasi > 90)
          .toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Warning stock alerts provider (vehicles between 60-90 days)
final warningStockAlertsProvider = Provider<List<Vehicle>>((ref) {
  final vehiclesAsync = ref.watch(vehiclesProvider);
  
  return vehiclesAsync.when(
    data: (vehicles) {
      return vehicles
          .where((v) => v.durum == VehicleStatus.stokta && v.stokYasi >= 60 && v.stokYasi <= 90)
          .toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});