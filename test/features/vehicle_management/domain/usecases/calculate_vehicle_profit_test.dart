import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:galeri_pro/features/vehicle_management/domain/entities/vehicle.dart';
import 'package:galeri_pro/features/vehicle_management/domain/repositories/vehicle_repository.dart';
import 'package:galeri_pro/features/vehicle_management/domain/usecases/calculate_vehicle_profit.dart';

import 'calculate_vehicle_profit_test.mocks.dart';

@GenerateMocks([VehicleRepository])
void main() {
  late CalculateVehicleProfit usecase;
  late MockVehicleRepository mockRepository;

  setUp(() {
    mockRepository = MockVehicleRepository();
    usecase = CalculateVehicleProfit(mockRepository);
  });

  group('CalculateVehicleProfit', () {
    const vehicleId = 'test-vehicle-id';
    final testVehicle = Vehicle(
      id: vehicleId,
      plaka: '34ABC123',
      marka: 'Toyota',
      model: 'Corolla',
      modelYili: 2020,
      alisFiyati: 100000.0,
      satisFiyati: 120000.0,
      masraflar: [
        Expense(
          id: 'expense1',
          vehicleId: vehicleId,
          aciklama: 'Ekspertiz',
          amount: 5000.0,
          tarih: DateTime.now(),
          tur: ExpenseType.ekspertiz,
        ),
      ],
      alisTarihi: DateTime.now().subtract(const Duration(days: 30)),
      durum: VehicleStatus.satildi,
      notlar: null,
      fotograflar: [],
      galleryId: 'gallery1',
    );

    test('should calculate profit correctly for profitable vehicle', () async {
      // arrange
      when(mockRepository.getById(vehicleId))
          .thenAnswer((_) async => Right(testVehicle));

      // act
      final result = await usecase(vehicleId);

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Expected success but got failure'),
        (profitResult) {
          expect(profitResult.totalCost, 105000.0); // 100000 + 5000
          expect(profitResult.netProfit, 15000.0); // 120000 - 105000
          expect(profitResult.isProfitable, true);
          expect(profitResult.isLoss, false);
          expect(profitResult.canCalculateProfit, true);
          expect(profitResult.formattedProfitDisplay, 'Kar: 15000.00 TL');
        },
      );
    });

    test('should handle loss correctly for vehicle with loss', () async {
      // arrange
      final lossVehicle = testVehicle.copyWith(
        satisFiyati: 90000.0, // Less than total cost of 105000
      );
      when(mockRepository.getById(vehicleId))
          .thenAnswer((_) async => Right(lossVehicle));

      // act
      final result = await usecase(vehicleId);

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Expected success but got failure'),
        (profitResult) {
          expect(profitResult.totalCost, 105000.0);
          expect(profitResult.netProfit, -15000.0); // 90000 - 105000
          expect(profitResult.isProfitable, false);
          expect(profitResult.isLoss, true);
          expect(profitResult.formattedProfitDisplay, 'Zarar: 15000.00 TL');
        },
      );
    });

    test('should handle vehicle without sale price', () async {
      // arrange
      final unsoldVehicle = Vehicle(
        id: vehicleId,
        plaka: '34ABC123',
        marka: 'Toyota',
        model: 'Corolla',
        modelYili: 2020,
        alisFiyati: 100000.0,
        satisFiyati: null, // Explicitly null
        masraflar: [
          Expense(
            id: 'expense1',
            vehicleId: vehicleId,
            aciklama: 'Ekspertiz',
            amount: 5000.0,
            tarih: DateTime.now(),
            tur: ExpenseType.ekspertiz,
          ),
        ],
        alisTarihi: DateTime.now().subtract(const Duration(days: 30)),
        durum: VehicleStatus.stokta,
        notlar: null,
        fotograflar: [],
        galleryId: 'gallery1',
      );
      when(mockRepository.getById(vehicleId))
          .thenAnswer((_) async => Right(unsoldVehicle));

      // act
      final result = await usecase(vehicleId);

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Expected success but got failure'),
        (profitResult) {
          expect(profitResult.totalCost, 105000.0);
          expect(profitResult.netProfit, null);
          expect(profitResult.canCalculateProfit, false);
          expect(profitResult.formattedProfitDisplay, 'Satış fiyatı girilmemiş');
        },
      );
    });

    test('should calculate profit margin correctly', () async {
      // arrange
      when(mockRepository.getById(vehicleId))
          .thenAnswer((_) async => Right(testVehicle));

      // act
      final result = await usecase(vehicleId);

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Expected success but got failure'),
        (profitResult) {
          // Profit margin = (15000 / 120000) * 100 = 12.5%
          expect(profitResult.profitMargin, closeTo(12.5, 0.1));
          expect(profitResult.formattedProfitMarginDisplay, 'Kar Marjı: %12.5');
        },
      );
    });
  });
}