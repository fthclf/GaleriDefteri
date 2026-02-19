import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:galeri_pro/features/vehicle_management/domain/entities/vehicle.dart';
import 'package:galeri_pro/features/vehicle_management/domain/repositories/vehicle_repository.dart';
import 'package:galeri_pro/features/vehicle_management/domain/usecases/track_stock_age.dart';

import 'track_stock_age_test.mocks.dart';

@GenerateMocks([VehicleRepository])
void main() {
  late TrackStockAge usecase;
  late MockVehicleRepository mockRepository;

  setUp(() {
    mockRepository = MockVehicleRepository();
    usecase = TrackStockAge(mockRepository);
  });

  group('TrackStockAge', () {
    final testVehicles = [
      // Fresh vehicle (10 days old)
      Vehicle(
        id: 'vehicle1',
        plaka: '34ABC123',
        marka: 'Toyota',
        model: 'Corolla',
        modelYili: 2020,
        alisFiyati: 100000.0,
        satisFiyati: null,
        masraflar: [],
        alisTarihi: DateTime.now().subtract(const Duration(days: 10)),
        durum: VehicleStatus.stokta,
        notlar: null,
        fotograflar: [],
        galleryId: 'gallery1',
      ),
      // Aging vehicle (45 days old)
      Vehicle(
        id: 'vehicle2',
        plaka: '34DEF456',
        marka: 'Honda',
        model: 'Civic',
        modelYili: 2019,
        alisFiyati: 90000.0,
        satisFiyati: null,
        masraflar: [],
        alisTarihi: DateTime.now().subtract(const Duration(days: 45)),
        durum: VehicleStatus.stokta,
        notlar: null,
        fotograflar: [],
        galleryId: 'gallery1',
      ),
      // Warning vehicle (75 days old)
      Vehicle(
        id: 'vehicle3',
        plaka: '34GHI789',
        marka: 'Ford',
        model: 'Focus',
        modelYili: 2018,
        alisFiyati: 80000.0,
        satisFiyati: null,
        masraflar: [],
        alisTarihi: DateTime.now().subtract(const Duration(days: 75)),
        durum: VehicleStatus.stokta,
        notlar: null,
        fotograflar: [],
        galleryId: 'gallery1',
      ),
      // Critical vehicle (100 days old)
      Vehicle(
        id: 'vehicle4',
        plaka: '34JKL012',
        marka: 'Volkswagen',
        model: 'Golf',
        modelYili: 2017,
        alisFiyati: 70000.0,
        satisFiyati: null,
        masraflar: [],
        alisTarihi: DateTime.now().subtract(const Duration(days: 100)),
        durum: VehicleStatus.stokta,
        notlar: null,
        fotograflar: [],
        galleryId: 'gallery1',
      ),
    ];

    test('should analyze stock age correctly', () async {
      // arrange
      when(mockRepository.getByStatus(VehicleStatus.stokta))
          .thenAnswer((_) async => Right(testVehicles));

      // act
      final result = await usecase();

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Expected success but got failure'),
        (tracking) {
          expect(tracking.totalVehicles, 4);
          expect(tracking.freshVehicles, 1);    // 0-29 days
          expect(tracking.agingVehicles, 1);    // 30-59 days
          expect(tracking.warningVehicles, 1);  // 60-89 days
          expect(tracking.criticalVehicles, 1); // 90+ days
          
          // Check percentages
          expect(tracking.freshPercentage, 25.0);
          expect(tracking.agingPercentage, 25.0);
          expect(tracking.warningPercentage, 25.0);
          expect(tracking.criticalPercentage, 25.0);
          
          // Check stock health score (should be moderate due to mix)
          expect(tracking.stockHealthScore, greaterThan(0));
          expect(tracking.stockHealthScore, lessThan(100));
        },
      );
    });

    test('should generate stock age alerts correctly', () async {
      // arrange
      when(mockRepository.getByStatus(VehicleStatus.stokta))
          .thenAnswer((_) async => Right(testVehicles));

      // act
      final result = await usecase.getStockAgeAlerts();

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Expected success but got failure'),
        (alerts) {
          expect(alerts.length, 2); // Warning and critical vehicles
          
          // Critical alert should be first (highest priority)
          expect(alerts[0].alertType, StockAgeAlertType.critical);
          expect(alerts[0].priority, AlertPriority.high);
          expect(alerts[0].vehicle.plaka, '34JKL012');
          
          // Warning alert should be second
          expect(alerts[1].alertType, StockAgeAlertType.warning);
          expect(alerts[1].priority, AlertPriority.medium);
          expect(alerts[1].vehicle.plaka, '34GHI789');
        },
      );
    });

    test('should filter vehicles by age correctly', () async {
      // arrange
      when(mockRepository.getByStatus(VehicleStatus.stokta))
          .thenAnswer((_) async => Right(testVehicles));
      when(mockRepository.getOlderThan(90))
          .thenAnswer((_) async => Right([testVehicles[3]])); // Critical vehicle

      // act - get critical vehicles
      final result = await usecase.getVehiclesByAgeFilter(StockAgeFilter.critical);

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Expected success but got failure'),
        (vehicles) {
          expect(vehicles.length, 1);
          expect(vehicles[0].plaka, '34JKL012');
          expect(vehicles[0].stokYasi, greaterThanOrEqualTo(90));
        },
      );
    });
  });
}