import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/usecases/get_dashboard_metrics.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../../data/repositories/firebase_analytics_repository.dart';
import '../../../vehicle_management/presentation/providers/vehicle_providers.dart';

// Repository provider
final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  final vehicleRepository = ref.watch(vehicleRepositoryProvider);
  return FirebaseAnalyticsRepository(vehicleRepository: vehicleRepository);
});

// Use case providers
final getDashboardMetricsProvider = Provider<GetDashboardMetrics>((ref) {
  final repository = ref.watch(analyticsRepositoryProvider);
  return GetDashboardMetrics(repository);
});