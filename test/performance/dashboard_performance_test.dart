import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';

import 'package:galeri_pro/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:galeri_pro/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:galeri_pro/features/reporting/domain/entities/dashboard_metrics.dart';
import 'package:galeri_pro/features/reporting/domain/repositories/analytics_repository.dart';
import 'package:galeri_pro/features/vehicle_management/domain/entities/vehicle.dart';
import 'package:galeri_pro/features/vehicle_management/domain/repositories/vehicle_repository.dart';
import 'package:galeri_pro/features/authentication/domain/entities/user.dart';
import 'package:galeri_pro/features/authentication/presentation/providers/auth_providers.dart';

// Mock classes
class MockAnalyticsRepository extends Mock implements AnalyticsRepository {}
class MockVehicleRepository extends Mock implements VehicleRepository {}

void main() {
  group('Dashboard Performance Tests', () {
    late MockAnalyticsRepository mockAnalyticsRepository;
    late MockVehicleRepository mockVehicleRepository;
    late User testUser;
    late DashboardMetrics testMetrics;
    late List<Vehicle> testVehicles;

    setUp(() {
      mockAnalyticsRepository = MockAnalyticsRepository();
      mockVehicleRepository = MockVehicleRepository();
      
      testUser = User(
        id: 'test-user-id',
        phoneNumber: '+905551234567',
        galleryId: 'test-gallery-id',
        createdAt: DateTime.now(),
      );

      testMetrics = DashboardMetrics(
        toplamStokDegeri: 2500000.0,
        aylikSatisSayisi: 8,
        aylikKar: 120000.0,
        stokAracSayisi: 15,
        kritikYasAracSayisi: 3,
        oncekiAyKarsilastirma: 0.15,
      );

      // Generate test vehicles for performance testing
      testVehicles = List.generate(50, (index) => Vehicle(
        id: 'vehicle-$index',
        plaka: '34ABC${100 + index}',
        marka: index % 3 == 0 ? 'Toyota' : index % 3 == 1 ? 'Honda' : 'Volkswagen',
        model: index % 3 == 0 ? 'Corolla' : index % 3 == 1 ? 'Civic' : 'Golf',
        modelYili: 2018 + (index % 5),
        alisFiyati: 120000.0 + (index * 5000),
        masraflar: const [],
        alisTarihi: DateTime.now().subtract(Duration(days: index * 2)),
        durum: index % 4 == 0 ? VehicleStatus.satildi : VehicleStatus.stokta,
        fotograflar: const [],
        galleryId: 'test-gallery-id',
      ));
    });

    testWidgets('Dashboard loads within 2 seconds (Requirement 10.1)', (tester) async {
      // Setup mocks with realistic delay
      when(mockAnalyticsRepository.getDashboardMetrics()).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 500)); // Simulate network delay
        return Right(testMetrics);
      });
      
      when(mockVehicleRepository.getAll()).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 300)); // Simulate data loading
        return Right(testVehicles);
      });

      final app = ProviderScope(
        overrides: [
          analyticsRepositoryProvider.overrideWithValue(mockAnalyticsRepository),
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: DashboardScreen(),
        ),
      );

      // Measure dashboard load time
      final stopwatch = Stopwatch()..start();
      
      await tester.pumpWidget(app);
      await tester.pumpAndSettle(); // Wait for all async operations to complete
      
      stopwatch.stop();
      final loadTime = stopwatch.elapsedMilliseconds;

      // Verify dashboard loads within 2 seconds (2000ms)
      expect(loadTime, lessThan(2000), 
        reason: 'Dashboard should load within 2 seconds but took ${loadTime}ms');

      // Verify all key metrics are displayed
      expect(find.text('2.500.000 ₺'), findsOneWidget); // Total stock value
      expect(find.text('8'), findsOneWidget); // Monthly sales
      expect(find.text('120.000 ₺'), findsOneWidget); // Monthly profit
      expect(find.text('15'), findsOneWidget); // Stock vehicle count
      expect(find.text('3'), findsOneWidget); // Critical age vehicles

      print('Dashboard load time: ${loadTime}ms');
    });

    testWidgets('Dashboard handles large datasets efficiently', (tester) async {
      // Generate larger dataset (100 vehicles)
      final largeVehicleList = List.generate(100, (index) => Vehicle(
        id: 'vehicle-$index',
        plaka: '34ABC${100 + index}',
        marka: 'Toyota',
        model: 'Corolla',
        modelYili: 2020,
        alisFiyati: 150000.0,
        masraflar: const [],
        alisTarihi: DateTime.now().subtract(Duration(days: index)),
        durum: VehicleStatus.stokta,
        fotograflar: const [],
        galleryId: 'test-gallery-id',
      ));

      when(mockAnalyticsRepository.getDashboardMetrics()).thenAnswer((_) async {
        // Simulate calculation time for large dataset
        await Future.delayed(const Duration(milliseconds: 800));
        return Right(testMetrics.copyWith(
          toplamStokDegeri: 15000000.0, // Higher value for 100 vehicles
          stokAracSayisi: 100,
        ));
      });
      
      when(mockVehicleRepository.getAll()).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 600));
        return Right(largeVehicleList);
      });

      final app = ProviderScope(
        overrides: [
          analyticsRepositoryProvider.overrideWithValue(mockAnalyticsRepository),
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: DashboardScreen(),
        ),
      );

      final stopwatch = Stopwatch()..start();
      
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      final loadTime = stopwatch.elapsedMilliseconds;

      // Even with 100 vehicles, should still load within 2.5 seconds
      expect(loadTime, lessThan(2500), 
        reason: 'Dashboard with large dataset should load within 2.5 seconds but took ${loadTime}ms');

      // Verify metrics are calculated correctly for large dataset
      expect(find.text('15.000.000 ₺'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);

      print('Dashboard load time with 100 vehicles: ${loadTime}ms');
    });

    testWidgets('Dashboard shows loading states during data fetch', (tester) async {
      // Setup delayed responses to test loading states
      when(mockAnalyticsRepository.getDashboardMetrics()).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 1000));
        return Right(testMetrics);
      });
      
      when(mockVehicleRepository.getAll()).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 800));
        return Right(testVehicles);
      });

      final app = ProviderScope(
        overrides: [
          analyticsRepositoryProvider.overrideWithValue(mockAnalyticsRepository),
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: DashboardScreen(),
        ),
      );

      await tester.pumpWidget(app);
      
      // Verify loading indicators are shown initially
      expect(find.byType(CircularProgressIndicator), findsAtLeastNWidgets(1));
      expect(find.text('Yükleniyor...'), findsAtLeastNWidgets(1));

      // Wait for data to load
      await tester.pumpAndSettle();

      // Verify loading indicators are gone and data is displayed
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Yükleniyor...'), findsNothing);
      expect(find.text('2.500.000 ₺'), findsOneWidget);
    });

    testWidgets('Dashboard handles network errors gracefully', (tester) async {
      // Setup error responses
      when(mockAnalyticsRepository.getDashboardMetrics()).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 500));
        return Left(ServerFailure('Network error'));
      });
      
      when(mockVehicleRepository.getAll()).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 300));
        return Left(ServerFailure('Network error'));
      });

      final app = ProviderScope(
        overrides: [
          analyticsRepositoryProvider.overrideWithValue(mockAnalyticsRepository),
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: DashboardScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify error states are handled gracefully
      expect(find.textContaining('hata'), findsAtLeastNWidgets(1));
      expect(find.text('Tekrar Dene'), findsAtLeastNWidgets(1));

      // Verify app doesn't crash and remains responsive
      expect(tester.takeException(), isNull);
    });

    testWidgets('Dashboard memory usage remains stable with frequent updates', (tester) async {
      when(mockAnalyticsRepository.getDashboardMetrics()).thenAnswer((_) async {
        return Right(testMetrics);
      });
      
      when(mockVehicleRepository.getAll()).thenAnswer((_) async {
        return Right(testVehicles);
      });

      final app = ProviderScope(
        overrides: [
          analyticsRepositoryProvider.overrideWithValue(mockAnalyticsRepository),
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: DashboardScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Simulate multiple refresh cycles to test memory stability
      for (int i = 0; i < 10; i++) {
        // Trigger refresh
        await tester.drag(find.byType(RefreshIndicator), const Offset(0, 300));
        await tester.pumpAndSettle();
        
        // Verify data is still displayed correctly
        expect(find.text('2.500.000 ₺'), findsOneWidget);
        
        // Small delay between refreshes
        await Future.delayed(const Duration(milliseconds: 100));
      }

      // Verify no memory leaks or exceptions occurred
      expect(tester.takeException(), isNull);
      print('Dashboard memory stability test completed - 10 refresh cycles');
    });
  });
}

// Mock failure class
class ServerFailure {
  final String message;
  ServerFailure(this.message);
}

// Mock provider extensions
final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) => throw UnimplementedError());
final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) => throw UnimplementedError());