import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';

import 'package:galeri_pro/features/vehicle_management/domain/entities/vehicle.dart';
import 'package:galeri_pro/features/vehicle_management/domain/repositories/vehicle_repository.dart';
import 'package:galeri_pro/features/vehicle_management/presentation/providers/vehicle_providers.dart';
import 'package:galeri_pro/features/vehicle_management/presentation/screens/vehicle_list_screen.dart';
import 'package:galeri_pro/features/vehicle_management/presentation/screens/add_vehicle_screen.dart';
import 'package:galeri_pro/features/vehicle_management/presentation/screens/vehicle_detail_screen.dart';
import 'package:galeri_pro/features/authentication/domain/entities/user.dart';
import 'package:galeri_pro/features/authentication/presentation/providers/auth_providers.dart';

// Create mock classes manually to avoid build_runner issues
class MockVehicleRepository extends Mock implements VehicleRepository {}
void main() {
  group('Vehicle Management Flow Integration Tests', () {
    late MockVehicleRepository mockVehicleRepository;
    late User testUser;
    late List<Vehicle> testVehicles;

    setUp(() {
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
        Vehicle(
          id: 'vehicle-2',
          plaka: '06XYZ789',
          marka: 'Honda',
          model: 'Civic',
          modelYili: 2019,
          alisFiyati: 140000.0,
          satisFiyati: 160000.0,
          masraflar: const [],
          alisTarihi: DateTime.now().subtract(const Duration(days: 70)),
          durum: VehicleStatus.satildi,
          fotograflar: const [],
          galleryId: 'test-gallery-id',
        ),
      ];
    });

    testWidgets('Complete vehicle management flow - list to add to detail', (tester) async {
      // Setup mocks
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(testVehicles));
      when(mockVehicleRepository.create(any)).thenAnswer((invocation) async {
        final vehicle = invocation.positionalArguments[0] as Vehicle;
        return Right(vehicle.copyWith(id: 'new-vehicle-id'));
      });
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
            '/add-vehicle': (context) => const AddVehicleScreen(),
            '/vehicle-detail': (context) => VehicleDetailScreen(
              vehicleId: ModalRoute.of(context)!.settings.arguments as String,
            ),
          },
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify vehicle list is displayed
      expect(find.text('Araçlar'), findsOneWidget);
      expect(find.text('34ABC123'), findsOneWidget);
      expect(find.text('06XYZ789'), findsOneWidget);
      expect(find.text('Toyota Corolla'), findsOneWidget);
      expect(find.text('Honda Civic'), findsOneWidget);

      // Verify stock age indicators
      expect(find.textContaining('30 gün'), findsOneWidget); // Stock age for first vehicle
      expect(find.textContaining('Satıldı'), findsOneWidget); // Status for second vehicle

      // Test adding new vehicle
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // Verify add vehicle screen
      expect(find.text('Yeni Araç Ekle'), findsOneWidget);
      expect(find.text('Plaka'), findsOneWidget);
      expect(find.text('Marka'), findsOneWidget);
      expect(find.text('Model'), findsOneWidget);

      // Fill vehicle form
      await tester.enterText(find.widgetWithText(TextFormField, 'Plaka'), '35DEF456');
      await tester.enterText(find.widgetWithText(TextFormField, 'Marka'), 'Volkswagen');
      await tester.enterText(find.widgetWithText(TextFormField, 'Model'), 'Golf');
      await tester.enterText(find.widgetWithText(TextFormField, 'Model Yılı'), '2021');
      await tester.enterText(find.widgetWithText(TextFormField, 'Alış Fiyatı'), '180000');

      // Submit form
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();

      // Verify vehicle was created
      verify(mockVehicleRepository.create(any)).called(1);

      // Navigate back to list (simulated)
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Test vehicle detail view
      await tester.tap(find.text('34ABC123'));
      await tester.pumpAndSettle();

      // Verify vehicle detail screen
      expect(find.text('Araç Detayı'), findsOneWidget);
      expect(find.text('34ABC123'), findsOneWidget);
      expect(find.text('Toyota Corolla'), findsOneWidget);
      expect(find.text('150.000 ₺'), findsOneWidget); // Purchase price
      expect(find.textContaining('30 gün'), findsOneWidget); // Stock age
    });

    testWidgets('Vehicle search and filtering functionality', (tester) async {
      when(mockVehicleRepository.getAll()).thenAnswer((_) async => Right(testVehicles));
      when(mockVehicleRepository.search(any)).thenAnswer((invocation) async {
        final query = invocation.positionalArguments[0] as String;
        final filtered = testVehicles.where((v) => 
          v.plaka.toLowerCase().contains(query.toLowerCase()) ||
          v.marka.toLowerCase().contains(query.toLowerCase()) ||
          v.model.toLowerCase().contains(query.toLowerCase())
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

      // Test search functionality
      await tester.enterText(find.byType(TextField), 'Toyota');
      await tester.pumpAndSettle();

      // Verify search results
      expect(find.text('Toyota Corolla'), findsOneWidget);
      expect(find.text('Honda Civic'), findsNothing);

      // Clear search
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();

      // Test stock age filtering
      await tester.tap(find.text('60+ Gün'));
      await tester.pumpAndSettle();

      // Should show only vehicles older than 60 days
      expect(find.text('Honda Civic'), findsOneWidget); // 70 days old
      expect(find.text('Toyota Corolla'), findsNothing); // 30 days old
    });

    testWidgets('Vehicle status transition flow', (tester) async {
      final vehicle = testVehicles[0]; // Toyota Corolla in stock
      
      when(mockVehicleRepository.getById('vehicle-1')).thenAnswer((_) async => Right(vehicle));
      when(mockVehicleRepository.update(any)).thenAnswer((invocation) async {
        final updatedVehicle = invocation.positionalArguments[0] as Vehicle;
        return Right(updatedVehicle);
      });

      final app = ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: MaterialApp(
          home: VehicleDetailScreen(vehicleId: 'vehicle-1'),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify initial status
      expect(find.text('Stokta'), findsOneWidget);

      // Change status to reserved
      await tester.tap(find.text('Durumu Değiştir'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Rezerve'));
      await tester.pumpAndSettle();

      // Verify status update was called
      verify(mockVehicleRepository.update(any)).called(1);

      // Test selling vehicle
      await tester.tap(find.text('Durumu Değiştir'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Satıldı'));
      await tester.pumpAndSettle();

      // Should prompt for sale price
      expect(find.text('Satış Fiyatı'), findsOneWidget);
      
      await tester.enterText(find.widgetWithText(TextFormField, 'Satış Fiyatı'), '170000');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();

      // Verify profit calculation is shown
      expect(find.textContaining('Kar:'), findsOneWidget);
      expect(find.text('20.000 ₺'), findsOneWidget); // 170000 - 150000
    });

    testWidgets('Expense management flow', (tester) async {
      final vehicle = testVehicles[0];
      
      when(mockVehicleRepository.getById('vehicle-1')).thenAnswer((_) async => Right(vehicle));
      when(mockVehicleRepository.addExpense(any, any)).thenAnswer((invocation) async {
        final vehicleId = invocation.positionalArguments[0] as String;
        final expense = invocation.positionalArguments[1];
        final updatedVehicle = vehicle.copyWith(
          masraflar: [...vehicle.masraflar, expense],
        );
        return Right(updatedVehicle);
      });

      final app = ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(mockVehicleRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: MaterialApp(
          home: VehicleDetailScreen(vehicleId: 'vehicle-1'),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Add expense
      await tester.tap(find.text('Masraf Ekle'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Açıklama'), 'Ekspertiz');
      await tester.enterText(find.widgetWithText(TextFormField, 'Tutar'), '500');
      
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();

      // Verify expense was added
      verify(mockVehicleRepository.addExpense('vehicle-1', any)).called(1);

      // Verify total cost is updated
      expect(find.text('150.500 ₺'), findsOneWidget); // 150000 + 500
    });
  });
}