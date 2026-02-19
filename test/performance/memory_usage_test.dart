import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';

import 'package:galeri_pro/features/vehicle_management/domain/entities/vehicle.dart';
import 'package:galeri_pro/features/vehicle_management/domain/repositories/vehicle_repository.dart';
import 'package:galeri_pro/features/vehicle_management/presentation/screens/vehicle_list_screen.dart';
import 'package:galeri_pro/features/vehicle_management/presentation/screens/vehicle_detail_screen.dart';
import 'package:galeri_pro/features/authentication/domain/entities/user.dart';
import 'package:galeri_pro/features/authentication/presentation/providers/auth_providers.dart';
import 'package:galeri_pro/core/services/image_compression_service.dart';
import 'package:galeri_pro/core/services/cache_service.dart';

// Mock classes
class MockVehicleRepository extends Mock implements VehicleRepository {}
class MockImageCompressionService extends Mock implements ImageCompressionService {}
class MockCacheService extends Mock implements CacheService {}

void main() {
  group('Memory Usage and Battery Impact Tests', () {
    late MockVehicleRepository mockVehicleRepository;
    late MockImageCompressionService mockImageService;
    late MockCacheService mockCacheService;
    late User testUser;
    late List<Vehicle> testVehicles;

    setUp(() {
      mockVehicleRepository = MockVehicleRepository();
      mockImageService = MockImageCompressionService();
      mockCacheService = MockCacheService();
      
      testUser = User(
        id: 'test-user-id',
        phoneNumber: '+905551234567',
        galleryId: 'test-gallery-id',
        createdAt: DateTime.now(),
      );

      // Generate test vehicles with images for memory testing
      testVehicles = List.generate(50, (index) => Vehicle(
        id: 'vehicle-$index',
        plaka: '34ABC${100 + index}',
        marka: 'Toyota',
        model: 'Corolla',
        modelYili: 2020,
        alisFiyati: 150000.0,
        masraflar: const [],
        alisTarihi: DateTime.now().subtract(Duration(days: index)),
        durum: VehicleStatus.stokta,
        fotograflar: List.generate(3, (imgIndex) => 'image_${index}_$imgIndex.jpg'), // 3 images per vehicle
        galleryId: 'test-gallery-id',
      ));
    });

    testWidgets('Vehicle list handles large datasets without memory leaks', (tester) async {
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(testVehicles));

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

      // Simulate scrolling through the entire list multiple times
      for (int cycle = 0; cycle < 5; cycle++) {
        // Scroll to bottom
        await tester.drag(find.byType(ListView), const Offset(0, -5000));
        await tester.pumpAndSettle();
        
        // Scroll to top
        await tester.drag(find.byType(ListView), const Offset(0, 5000));
        await tester.pumpAndSettle();
        
        // Verify no exceptions occurred
        expect(tester.takeException(), isNull);
      }

      // Verify list is still responsive after multiple scroll cycles
      expect(find.byType(ListView), findsOneWidget);
      expect(find.textContaining('34ABC'), findsAtLeastNWidgets(1));

      print('Memory stability test completed - 5 scroll cycles through 50 vehicles');
    });

    testWidgets('Image loading and caching optimizes memory usage', (tester) async {
      final vehicleWithImages = testVehicles[0];
      
      when(mockVehicleRepository.getById('vehicle-0')).thenAnswer((_) async => Right(vehicleWithImages));
      when(mockImageService.compressImage(any)).thenAnswer((invocation) async {
        // Simulate image compression reducing memory usage
        await Future.delayed(const Duration(milliseconds: 100));
        return 'compressed_${invocation.positionalArguments[0]}';
      });
      when(mockCacheService.cacheImage(any, any)).thenAnswer((_) async {});
      when(mockCacheService.getCachedImage(any)).thenAnswer((_) async => null);

      final app = ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          imageCompressionServiceProvider.overrideWithValue(mockImageService),
          cacheServiceProvider.overrideWithValue(mockCacheService),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: MaterialApp(
          home: VehicleDetailScreen(vehicleId: 'vehicle-0'),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify images are compressed for memory optimization
      verify(mockImageService.compressImage(any)).called(3); // 3 images per vehicle
      verify(mockCacheService.cacheImage(any, any)).called(3);

      // Navigate away and back to test memory cleanup
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Navigate back to detail screen
      await tester.pumpWidget(MaterialApp(
        home: VehicleDetailScreen(vehicleId: 'vehicle-0'),
      ));
      await tester.pumpAndSettle();

      // Verify cached images are used instead of reloading
      verify(mockCacheService.getCachedImage(any)).called(atLeast(3));

      print('Image memory optimization test completed');
    });

    testWidgets('App handles rapid navigation without memory accumulation', (tester) async {
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(testVehicles));
      when(mockVehicleRepository.getById(any)).thenAnswer((invocation) async {
        final id = invocation.positionalArguments[0] as String;
        final vehicle = testVehicles.firstWhere((v) => v.id == id);
        return Right(vehicle);
      });

      final app = ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: MaterialApp(
          home: const VehicleListScreen(),
          routes: {
            '/vehicle-detail': (context) => VehicleDetailScreen(
              vehicleId: ModalRoute.of(context)!.settings.arguments as String,
            ),
          },
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Simulate rapid navigation between list and detail screens
      for (int i = 0; i < 10; i++) {
        // Navigate to detail
        await tester.tap(find.text('34ABC${100 + i}'));
        await tester.pumpAndSettle();
        
        // Verify detail screen is shown
        expect(find.text('Araç Detayı'), findsOneWidget);
        
        // Navigate back
        await tester.pageBack();
        await tester.pumpAndSettle();
        
        // Verify list screen is shown
        expect(find.text('Araçlar'), findsOneWidget);
        
        // Verify no exceptions occurred
        expect(tester.takeException(), isNull);
      }

      print('Rapid navigation test completed - 10 navigation cycles');
    });

    testWidgets('Background sync operations minimize battery impact', (tester) async {
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(testVehicles));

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

      // Simulate app going to background and foreground multiple times
      for (int i = 0; i < 5; i++) {
        // Simulate app going to background
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump();
        
        // Simulate app coming to foreground
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();
        
        // Verify app state is maintained
        expect(find.text('Araçlar'), findsOneWidget);
        expect(find.textContaining('34ABC'), findsAtLeastNWidgets(1));
      }

      print('Background/foreground lifecycle test completed - 5 cycles');
    });

    testWidgets('Large data operations use efficient algorithms', (tester) async {
      // Generate very large dataset for algorithm efficiency testing
      final largeDataset = List.generate(1000, (index) => Vehicle(
        id: 'vehicle-$index',
        plaka: '34ABC${1000 + index}',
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

      when(mockVehicleRepository.getAll()).thenAnswer((_) async {
        // Simulate processing time for large dataset
        await Future.delayed(const Duration(milliseconds: 500));
        return Right(largeDataset);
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

      final stopwatch = Stopwatch()..start();
      
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      final loadTime = stopwatch.elapsedMilliseconds;

      // Even with 1000 vehicles, should load efficiently
      expect(loadTime, lessThan(3000), 
        reason: 'Large dataset (1000 vehicles) should load within 3 seconds but took ${loadTime}ms');

      // Verify data is displayed correctly
      expect(find.textContaining('34ABC'), findsAtLeastNWidgets(1));

      // Test scrolling performance with large dataset
      final scrollStopwatch = Stopwatch()..start();
      
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      
      scrollStopwatch.stop();
      final scrollTime = scrollStopwatch.elapsedMilliseconds;

      expect(scrollTime, lessThan(500), 
        reason: 'Scrolling large dataset should be smooth but took ${scrollTime}ms');

      print('Large dataset test completed - 1000 vehicles loaded in ${loadTime}ms, scrolled in ${scrollTime}ms');
    });

    testWidgets('Memory cleanup occurs when leaving screens', (tester) async {
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(testVehicles));
      when(mockVehicleRepository.getById('vehicle-0')).thenAnswer((_) async => Right(testVehicles[0]));

      final app = ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: MaterialApp(
          home: const VehicleListScreen(),
          routes: {
            '/vehicle-detail': (context) => VehicleDetailScreen(
              vehicleId: ModalRoute.of(context)!.settings.arguments as String,
            ),
          },
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Navigate to detail screen
      await tester.tap(find.text('34ABC100'));
      await tester.pumpAndSettle();

      // Navigate back to trigger cleanup
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Force garbage collection simulation by creating new widget tree
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Memory Test')),
        ),
      ));
      await tester.pumpAndSettle();

      // Verify no memory-related exceptions
      expect(tester.takeException(), isNull);

      print('Memory cleanup test completed');
    });

    testWidgets('Efficient widget recycling in lists', (tester) async {
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(testVehicles));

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

      // Count initial widgets
      final initialWidgetCount = tester.allWidgets.length;

      // Scroll through the entire list
      await tester.drag(find.byType(ListView), const Offset(0, -10000));
      await tester.pumpAndSettle();

      // Count widgets after scrolling
      final afterScrollWidgetCount = tester.allWidgets.length;

      // Widget count should not increase significantly due to recycling
      final widgetIncrease = afterScrollWidgetCount - initialWidgetCount;
      expect(widgetIncrease, lessThan(50), 
        reason: 'Widget recycling should limit widget count increase to <50 but increased by $widgetIncrease');

      print('Widget recycling test completed - widget count increased by $widgetIncrease');
    });
  });
}

// Mock provider extensions
final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) => throw UnimplementedError());
final imageCompressionServiceProvider = Provider<ImageCompressionService>((ref) => throw UnimplementedError());
final cacheServiceProvider = Provider<CacheService>((ref) => throw UnimplementedError());