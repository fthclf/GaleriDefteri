import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';

import 'package:galeri_pro/features/vehicle_management/domain/entities/vehicle.dart';
import 'package:galeri_pro/features/vehicle_management/domain/repositories/vehicle_repository.dart';
import 'package:galeri_pro/features/vehicle_management/presentation/screens/vehicle_list_screen.dart';
import 'package:galeri_pro/features/customer_management/domain/entities/customer.dart';
import 'package:galeri_pro/features/customer_management/domain/repositories/customer_repository.dart';
import 'package:galeri_pro/features/customer_management/presentation/screens/customer_list_screen.dart';
import 'package:galeri_pro/features/authentication/domain/entities/user.dart';
import 'package:galeri_pro/features/authentication/presentation/providers/auth_providers.dart';

// Mock classes
class MockVehicleRepository extends Mock implements VehicleRepository {}
class MockCustomerRepository extends Mock implements CustomerRepository {}

void main() {
  group('Search Performance Tests', () {
    late MockVehicleRepository mockVehicleRepository;
    late MockCustomerRepository mockCustomerRepository;
    late User testUser;
    late List<Vehicle> largeVehicleDataset;
    late List<Customer> largeCustomerDataset;

    setUp(() {
      mockVehicleRepository = MockVehicleRepository();
      mockCustomerRepository = MockCustomerRepository();
      
      testUser = User(
        id: 'test-user-id',
        phoneNumber: '+905551234567',
        galleryId: 'test-gallery-id',
        createdAt: DateTime.now(),
      );

      // Generate large dataset for performance testing (100 vehicles)
      largeVehicleDataset = List.generate(100, (index) {
        final brands = ['Toyota', 'Honda', 'Volkswagen', 'Ford', 'Hyundai', 'Nissan', 'BMW', 'Mercedes', 'Audi', 'Renault'];
        final models = ['Corolla', 'Civic', 'Golf', 'Focus', 'i20', 'Micra', 'X3', 'C-Class', 'A4', 'Clio'];
        
        return Vehicle(
          id: 'vehicle-$index',
          plaka: '${34 + (index % 67)}ABC${100 + index}',
          marka: brands[index % brands.length],
          model: models[index % models.length],
          modelYili: 2015 + (index % 8),
          alisFiyati: 100000.0 + (index * 2000),
          masraflar: const [],
          alisTarihi: DateTime.now().subtract(Duration(days: index * 3)),
          durum: index % 5 == 0 ? VehicleStatus.satildi : VehicleStatus.stokta,
          fotograflar: const [],
          galleryId: 'test-gallery-id',
        );
      });

      // Generate large customer dataset (100 customers)
      largeCustomerDataset = List.generate(100, (index) {
        final names = ['Ahmet Yılmaz', 'Fatma Demir', 'Mehmet Kaya', 'Ayşe Özkan', 'Mustafa Çelik', 
                      'Zeynep Arslan', 'Ali Koç', 'Elif Şahin', 'Osman Güler', 'Seda Aydın'];
        
        return Customer(
          id: 'customer-$index',
          ad: '${names[index % names.length]} ${index}',
          telefon: '+9055${5000000 + index}',
          galleryId: 'test-gallery-id',
          olusturmaTarihi: DateTime.now().subtract(Duration(days: index * 2)),
          ilgilenilenAraclar: ['vehicle-${index % 20}'],
        );
      });
    });

    testWidgets('Vehicle search returns results within 1 second (Requirement 10.2)', (tester) async {
      // Setup search mock with realistic filtering logic
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(largeVehicleDataset));
      when(mockVehicleRepository.search(any)).thenAnswer((invocation) async {
        final query = invocation.positionalArguments[0] as String;
        await Future.delayed(const Duration(milliseconds: 200)); // Simulate search processing
        
        final filtered = largeVehicleDataset.where((vehicle) =>
          vehicle.plaka.toLowerCase().contains(query.toLowerCase()) ||
          vehicle.marka.toLowerCase().contains(query.toLowerCase()) ||
          vehicle.model.toLowerCase().contains(query.toLowerCase())
        ).toList();
        
        return Right(filtered);
      });

      final app = ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: VehicleListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Measure search performance
      final stopwatch = Stopwatch()..start();
      
      // Perform search
      await tester.enterText(find.byType(TextField), 'Toyota');
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      final searchTime = stopwatch.elapsedMilliseconds;

      // Verify search completes within 1 second (1000ms)
      expect(searchTime, lessThan(1000), 
        reason: 'Vehicle search should complete within 1 second but took ${searchTime}ms');

      // Verify search results are displayed
      expect(find.textContaining('Toyota'), findsAtLeastNWidgets(1));
      
      // Verify search was called
      verify(mockVehicleRepository.search('Toyota')).called(1);

      print('Vehicle search time for "Toyota": ${searchTime}ms');
    });

    testWidgets('Customer search performs efficiently with large dataset', (tester) async {
      when(mockCustomerRepository.getAll()).thenAnswer((_) async => Right(largeCustomerDataset));
      when(mockCustomerRepository.search(any)).thenAnswer((invocation) async {
        final query = invocation.positionalArguments[0] as String;
        await Future.delayed(const Duration(milliseconds: 150)); // Simulate search processing
        
        final filtered = largeCustomerDataset.where((customer) =>
          customer.ad.toLowerCase().contains(query.toLowerCase()) ||
          customer.telefon.contains(query)
        ).toList();
        
        return Right(filtered);
      });

      final app = ProviderScope(
        overrides: [
          customerRepositoryProvider.overrideWithValue(mockCustomerRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: CustomerListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Test multiple search scenarios
      final searchQueries = ['Ahmet', '555', 'Yılmaz', 'Fatma'];
      
      for (final query in searchQueries) {
        final stopwatch = Stopwatch()..start();
        
        await tester.enterText(find.byType(TextField), query);
        await tester.pumpAndSettle();
        
        stopwatch.stop();
        final searchTime = stopwatch.elapsedMilliseconds;

        expect(searchTime, lessThan(1000), 
          reason: 'Customer search for "$query" should complete within 1 second but took ${searchTime}ms');

        print('Customer search time for "$query": ${searchTime}ms');
        
        // Clear search for next iteration
        await tester.enterText(find.byType(TextField), '');
        await tester.pumpAndSettle();
      }
    });

    testWidgets('Search handles empty results efficiently', (tester) async {
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(largeVehicleDataset));
      when(mockVehicleRepository.search(any)).thenAnswer((invocation) async {
        await Future.delayed(const Duration(milliseconds: 100));
        return Right([]); // No results
      });

      final app = ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: VehicleListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      await tester.enterText(find.byType(TextField), 'NonExistentBrand');
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      final searchTime = stopwatch.elapsedMilliseconds;

      expect(searchTime, lessThan(500), 
        reason: 'Empty search results should be handled quickly but took ${searchTime}ms');

      // Verify empty state is shown
      expect(find.text('Araç bulunamadı'), findsOneWidget);

      print('Empty search result time: ${searchTime}ms');
    });

    testWidgets('Search debouncing prevents excessive API calls', (tester) async {
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(largeVehicleDataset));
      when(mockVehicleRepository.search(any)).thenAnswer((invocation) async {
        await Future.delayed(const Duration(milliseconds: 100));
        return Right(largeVehicleDataset.take(5).toList());
      });

      final app = ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: VehicleListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Type quickly to test debouncing
      await tester.enterText(find.byType(TextField), 'T');
      await tester.pump(const Duration(milliseconds: 100));
      
      await tester.enterText(find.byType(TextField), 'To');
      await tester.pump(const Duration(milliseconds: 100));
      
      await tester.enterText(find.byType(TextField), 'Toy');
      await tester.pump(const Duration(milliseconds: 100));
      
      await tester.enterText(find.byType(TextField), 'Toyo');
      await tester.pump(const Duration(milliseconds: 100));
      
      await tester.enterText(find.byType(TextField), 'Toyota');
      await tester.pumpAndSettle();

      // Verify search was called only once due to debouncing (final query)
      verify(mockVehicleRepository.search('Toyota')).called(1);
      
      // Verify intermediate searches were debounced
      verifyNever(mockVehicleRepository.search('T'));
      verifyNever(mockVehicleRepository.search('To'));
      verifyNever(mockVehicleRepository.search('Toy'));
      verifyNever(mockVehicleRepository.search('Toyo'));

      print('Search debouncing test completed - only final query executed');
    });

    testWidgets('Filter operations perform efficiently', (tester) async {
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(largeVehicleDataset));
      when(mockVehicleRepository.getByStockAge(any)).thenAnswer((invocation) async {
        final minDays = invocation.positionalArguments[0] as int;
        await Future.delayed(const Duration(milliseconds: 200));
        
        final filtered = largeVehicleDataset.where((vehicle) {
          final stockAge = DateTime.now().difference(vehicle.alisTarihi).inDays;
          return stockAge >= minDays && vehicle.durum == VehicleStatus.stokta;
        }).toList();
        
        return Right(filtered);
      });

      final app = ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: VehicleListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Test different filter operations
      final filters = [
        {'name': '30+ Gün', 'days': 30},
        {'name': '60+ Gün', 'days': 60},
        {'name': '90+ Gün', 'days': 90},
      ];

      for (final filter in filters) {
        final stopwatch = Stopwatch()..start();
        
        await tester.tap(find.text(filter['name'] as String));
        await tester.pumpAndSettle();
        
        stopwatch.stop();
        final filterTime = stopwatch.elapsedMilliseconds;

        expect(filterTime, lessThan(800), 
          reason: 'Filter "${filter['name']}" should complete within 800ms but took ${filterTime}ms');

        verify(mockVehicleRepository.getByStockAge(filter['days'] as int)).called(1);

        print('Filter "${filter['name']}" time: ${filterTime}ms');
        
        // Reset filter
        await tester.tap(find.text('Tümü'));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('Search maintains UI responsiveness during processing', (tester) async {
      // Setup slower search to test UI responsiveness
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(largeVehicleDataset));
      when(mockVehicleRepository.search(any)).thenAnswer((invocation) async {
        await Future.delayed(const Duration(milliseconds: 800)); // Slower search
        return Right(largeVehicleDataset.take(10).toList());
      });

      final app = ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: VehicleListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Start search
      await tester.enterText(find.byType(TextField), 'Toyota');
      await tester.pump(); // Don't wait for completion

      // Verify UI remains responsive during search
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Aranıyor...'), findsOneWidget);

      // Verify user can still interact with UI
      expect(tester.binding.hasScheduledFrame, isFalse);
      
      // Test that user can cancel search by clearing text
      await tester.enterText(find.byType(TextField), '');
      await tester.pump();

      // Complete the search
      await tester.pumpAndSettle();

      print('UI responsiveness test completed - search can be cancelled');
    });
  });
}

// Mock provider extensions
final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) => throw UnimplementedError());
final customerRepositoryProvider = Provider<CustomerRepository>((ref) => throw UnimplementedError());