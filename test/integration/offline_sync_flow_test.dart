import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';

import 'package:galeri_pro/core/sync/sync_manager.dart';
import 'package:galeri_pro/core/network/network_info.dart';
import 'package:galeri_pro/core/local_storage/local_storage_service.dart';
import 'package:galeri_pro/features/vehicle_management/domain/entities/vehicle.dart';
import 'package:galeri_pro/features/vehicle_management/domain/repositories/vehicle_repository.dart';
import 'package:galeri_pro/features/vehicle_management/presentation/screens/vehicle_list_screen.dart';
import 'package:galeri_pro/features/authentication/domain/entities/user.dart';
import 'package:galeri_pro/features/authentication/presentation/providers/auth_providers.dart';
import 'package:galeri_pro/shared/widgets/sync_status_widget.dart';

// Create mock classes manually to avoid build_runner issues
class MockSyncManager extends Mock implements SyncManager {}
class MockNetworkInfo extends Mock implements NetworkInfo {}
class MockLocalStorageService extends Mock implements LocalStorageService {}
class MockVehicleRepository extends Mock implements VehicleRepository {}
void main() {
  group('Offline-Online Sync Flow Integration Tests', () {
    late MockSyncManager mockSyncManager;
    late MockNetworkInfo mockNetworkInfo;
    late MockLocalStorageService mockLocalStorage;
    late MockVehicleRepository mockVehicleRepository;
    late User testUser;
    late List<Vehicle> testVehicles;

    setUp(() {
      mockSyncManager = MockSyncManager();
      mockNetworkInfo = MockNetworkInfo();
      mockLocalStorage = MockLocalStorageService();
      mockVehicleRepository = MockVehicleRepository();
      
      testUser = User(
        id: 'test-user-id',
        phoneNumber: '+905551234567',
        galleryId: 'test-gallery-id',
        createdAt: DateTime.now(),
      );

      testVehicles = [
        Vehicle(
          id: 'vehicle-1',
          plaka: '34ABC123',
          marka: 'Toyota',
          model: 'Corolla',
          modelYili: 2020,
          alisFiyati: 150000.0,
          masraflar: const [],
          alisTarihi: DateTime.now().subtract(const Duration(days: 30)),
          durum: VehicleStatus.stokta,
          fotograflar: const [],
          galleryId: 'test-gallery-id',
        ),
      ];
    });

    testWidgets('Offline data access and editing', (tester) async {
      // Setup offline scenario
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(mockLocalStorage.getVehicles()).thenAnswer((_) async => testVehicles);
      when(mockLocalStorage.saveVehicle(any)).thenAnswer((_) async {});
      when(mockSyncManager.queueForSync(any)).thenAnswer((_) async {});
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(testVehicles));
      when(mockVehicleRepository.update(any)).thenAnswer((invocation) async {
        final vehicle = invocation.positionalArguments[0] as Vehicle;
        return Right(vehicle);
      });

      final app = ProviderScope(
        overrides: [
          networkInfoProvider.overrideWithValue(mockNetworkInfo),
          localStorageProvider.overrideWithValue(mockLocalStorage),
          syncManagerProvider.overrideWithValue(mockSyncManager),
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: VehicleListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify offline indicator is shown
      expect(find.byType(SyncStatusWidget), findsOneWidget);
      expect(find.textContaining('Çevrimdışı'), findsOneWidget);

      // Verify data is loaded from local storage
      expect(find.text('34ABC123'), findsOneWidget);
      expect(find.text('Toyota Corolla'), findsOneWidget);

      // Test editing vehicle while offline
      await tester.tap(find.text('34ABC123'));
      await tester.pumpAndSettle();

      // Edit vehicle details
      await tester.tap(find.byIcon(Icons.edit));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Notlar'), 'Offline düzenleme');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();

      // Verify changes are saved locally and queued for sync
      verify(mockLocalStorage.saveVehicle(any)).called(1);
      verify(mockSyncManager.queueForSync(any)).called(1);

      // Verify sync pending indicator
      expect(find.textContaining('Senkronizasyon bekleniyor'), findsOneWidget);
    });

    testWidgets('Automatic sync when connection restored', (tester) async {
      // Start offline
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(mockLocalStorage.getVehicles()).thenAnswer((_) async => testVehicles);
      when(mockSyncManager.hasPendingChanges()).thenAnswer((_) async => true);
      when(mockSyncManager.syncPendingChanges()).thenAnswer((_) async => true);
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(testVehicles));

      final app = ProviderScope(
        overrides: [
          networkInfoProvider.overrideWithValue(mockNetworkInfo),
          localStorageProvider.overrideWithValue(mockLocalStorage),
          syncManagerProvider.overrideWithValue(mockSyncManager),
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: VehicleListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify offline status
      expect(find.textContaining('Çevrimdışı'), findsOneWidget);

      // Simulate connection restored
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      
      // Trigger network status check (simulated)
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/connectivity',
        null,
        (data) {},
      );
      await tester.pumpAndSettle();

      // Verify automatic sync is triggered
      verify(mockSyncManager.syncPendingChanges()).called(1);

      // Verify online status is shown
      expect(find.textContaining('Çevrimiçi'), findsOneWidget);
      expect(find.textContaining('Senkronize edildi'), findsOneWidget);
    });

    testWidgets('Conflict resolution with timestamp priority', (tester) async {
      final localVehicle = testVehicles[0].copyWith(
        notlar: 'Local değişiklik',
        // Simulate local modification timestamp
      );
      
      final serverVehicle = testVehicles[0].copyWith(
        notlar: 'Server değişiklik',
        // Simulate server modification timestamp (newer)
      );

      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(mockSyncManager.hasPendingChanges()).thenAnswer((_) async => true);
      when(mockSyncManager.syncPendingChanges()).thenAnswer((_) async => false); // Conflict detected
      when(mockSyncManager.getConflicts()).thenAnswer((_) async => [
        SyncConflict(
          localData: localVehicle,
          serverData: serverVehicle,
          conflictType: ConflictType.vehicle,
        ),
      ]);
      when(mockSyncManager.resolveConflict(any, any)).thenAnswer((_) async {});
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right([serverVehicle]));

      final app = ProviderScope(
        overrides: [
          networkInfoProvider.overrideWithValue(mockNetworkInfo),
          syncManagerProvider.overrideWithValue(mockSyncManager),
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: VehicleListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify conflict resolution dialog is shown
      expect(find.text('Veri Çakışması'), findsOneWidget);
      expect(find.text('Local değişiklik'), findsOneWidget);
      expect(find.text('Server değişiklik'), findsOneWidget);

      // Choose server version (newer timestamp)
      await tester.tap(find.text('Server Versiyonunu Kullan'));
      await tester.pumpAndSettle();

      // Verify conflict is resolved
      verify(mockSyncManager.resolveConflict(any, ConflictResolution.useServer)).called(1);

      // Verify server data is displayed
      expect(find.text('Server değişiklik'), findsOneWidget);
    });

    testWidgets('Sync status indicators and progress', (tester) async {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(mockSyncManager.hasPendingChanges()).thenAnswer((_) async => true);
      when(mockSyncManager.getSyncProgress()).thenAnswer((_) => Stream.fromIterable([
        SyncProgress(current: 1, total: 3, operation: 'Araçlar senkronize ediliyor...'),
        SyncProgress(current: 2, total: 3, operation: 'Müşteriler senkronize ediliyor...'),
        SyncProgress(current: 3, total: 3, operation: 'Tamamlandı'),
      ]));
      when(mockSyncManager.syncPendingChanges()).thenAnswer((_) async => true);
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(testVehicles));

      final app = ProviderScope(
        overrides: [
          networkInfoProvider.overrideWithValue(mockNetworkInfo),
          syncManagerProvider.overrideWithValue(mockSyncManager),
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: VehicleListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Trigger manual sync
      await tester.tap(find.byIcon(Icons.sync));
      await tester.pumpAndSettle();

      // Verify sync progress is shown
      expect(find.textContaining('Araçlar senkronize ediliyor'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      // Wait for sync completion
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify completion message
      expect(find.textContaining('Tamamlandı'), findsOneWidget);
    });

    testWidgets('Data integrity during sync failures', (tester) async {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(mockSyncManager.hasPendingChanges()).thenAnswer((_) async => true);
      when(mockSyncManager.syncPendingChanges()).thenThrow(Exception('Sync failed'));
      when(mockLocalStorage.getVehicles()).thenAnswer((_) async => testVehicles);
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(testVehicles));

      final app = ProviderScope(
        overrides: [
          networkInfoProvider.overrideWithValue(mockNetworkInfo),
          syncManagerProvider.overrideWithValue(mockSyncManager),
          localStorageProvider.overrideWithValue(mockLocalStorage),
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: VehicleListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Trigger sync
      await tester.tap(find.byIcon(Icons.sync));
      await tester.pumpAndSettle();

      // Verify error handling
      expect(find.textContaining('Senkronizasyon hatası'), findsOneWidget);
      expect(find.text('Tekrar Dene'), findsOneWidget);

      // Verify local data is still available
      expect(find.text('34ABC123'), findsOneWidget);
      expect(find.text('Toyota Corolla'), findsOneWidget);

      // Verify data integrity is maintained
      verify(mockLocalStorage.getVehicles()).called(1);
    });

    testWidgets('Batch sync operations for efficiency', (tester) async {
      final multipleVehicles = List.generate(10, (index) => Vehicle(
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

      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(mockSyncManager.hasPendingChanges()).thenAnswer((_) async => true);
      when(mockSyncManager.getPendingChanges()).thenAnswer((_) async => multipleVehicles);
      when(mockSyncManager.syncBatch(any)).thenAnswer((_) async => true);
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(multipleVehicles));

      final app = ProviderScope(
        overrides: [
          networkInfoProvider.overrideWithValue(mockNetworkInfo),
          syncManagerProvider.overrideWithValue(mockSyncManager),
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: VehicleListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Trigger sync
      await tester.tap(find.byIcon(Icons.sync));
      await tester.pumpAndSettle();

      // Verify batch sync is used for efficiency
      verify(mockSyncManager.syncBatch(any)).called(1);

      // Verify all vehicles are displayed after sync
      for (int i = 0; i < 10; i++) {
        expect(find.text('34ABC${100 + i}'), findsOneWidget);
      }
    });
  });
}

// Mock classes for sync-related entities
class SyncConflict {
  final dynamic localData;
  final dynamic serverData;
  final ConflictType conflictType;

  SyncConflict({
    required this.localData,
    required this.serverData,
    required this.conflictType,
  });
}

enum ConflictType { vehicle, customer, meeting }
enum ConflictResolution { useLocal, useServer, merge }

class SyncProgress {
  final int current;
  final int total;
  final String operation;

  SyncProgress({
    required this.current,
    required this.total,
    required this.operation,
  });
}

// Mock provider extensions
final networkInfoProvider = Provider<NetworkInfo>((ref) => throw UnimplementedError());
final localStorageProvider = Provider<LocalStorageService>((ref) => throw UnimplementedError());
final syncManagerProvider = Provider<SyncManager>((ref) => throw UnimplementedError());