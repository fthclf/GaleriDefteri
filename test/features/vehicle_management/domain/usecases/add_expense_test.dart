import 'package:flutter_test/flutter_test.dart';
import 'package:dartz/dartz.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:galeri_pro/core/errors/failures.dart';
import 'package:galeri_pro/features/vehicle_management/domain/entities/vehicle.dart';
import 'package:galeri_pro/features/vehicle_management/domain/repositories/vehicle_repository.dart';
import 'package:galeri_pro/features/vehicle_management/domain/usecases/add_expense.dart';

import 'add_expense_test.mocks.dart';

@GenerateMocks([VehicleRepository])
void main() {
  late AddExpense usecase;
  late MockVehicleRepository mockRepository;

  setUp(() {
    mockRepository = MockVehicleRepository();
    usecase = AddExpense(mockRepository);
  });

  group('AddExpense', () {
    const tVehicleId = 'test-vehicle-id';
    const tExpenseId = 'test-expense-id';
    const tAciklama = 'Ekspertiz ücreti';
    const tAmount = 500.0;
    const tTur = ExpenseType.ekspertiz;

    final tExpense = Expense(
      id: tExpenseId,
      vehicleId: tVehicleId,
      aciklama: tAciklama,
      amount: tAmount,
      tarih: DateTime.now(),
      tur: tTur,
    );

    final tVehicle = Vehicle(
      id: tVehicleId,
      plaka: '34ABC123',
      marka: 'Toyota',
      model: 'Corolla',
      modelYili: 2020,
      alisFiyati: 150000.0,
      masraflar: [tExpense],
      alisTarihi: DateTime.now(),
      durum: VehicleStatus.stokta,
      fotograflar: const [],
      galleryId: 'test-gallery-id',
    );

    final tParams = AddExpenseParams(
      expenseId: tExpenseId,
      vehicleId: tVehicleId,
      aciklama: tAciklama,
      amount: tAmount,
      tur: tTur,
    );

    test('should add expense to vehicle when valid data is provided', () async {
      // arrange
      when(mockRepository.addExpense(tVehicleId, any))
          .thenAnswer((_) async => Right(tVehicle));

      // act
      final result = await usecase(tParams);

      // assert
      expect(result, isA<Right<Failure, Vehicle>>());
      result.fold(
        (failure) => fail('Expected Right but got Left'),
        (vehicle) {
          expect(vehicle.masraflar, isNotEmpty);
          expect(vehicle.masraflar.first.aciklama, tAciklama);
          expect(vehicle.masraflar.first.amount, tAmount);
          expect(vehicle.masraflar.first.tur, tTur);
        },
      );
      verify(mockRepository.addExpense(tVehicleId, any));
    });

    test('should return ValidationFailure when aciklama is empty', () async {
      // arrange
      final invalidParams = AddExpenseParams(
        expenseId: tExpenseId,
        vehicleId: tVehicleId,
        aciklama: '', // Empty description
        amount: tAmount,
        tur: tTur,
      );

      // act
      final result = await usecase(invalidParams);

      // assert
      expect(result, isA<Left<Failure, Vehicle>>());
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (vehicle) => fail('Expected Left but got Right'),
      );
      verifyNever(mockRepository.addExpense(any, any));
    });

    test('should return ValidationFailure when amount is zero or negative', () async {
      // arrange
      final invalidParams = AddExpenseParams(
        expenseId: tExpenseId,
        vehicleId: tVehicleId,
        aciklama: tAciklama,
        amount: 0.0, // Invalid amount
        tur: tTur,
      );

      // act
      final result = await usecase(invalidParams);

      // assert
      expect(result, isA<Left<Failure, Vehicle>>());
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (vehicle) => fail('Expected Left but got Right'),
      );
      verifyNever(mockRepository.addExpense(any, any));
    });

    test('should return ValidationFailure when vehicleId is empty', () async {
      // arrange
      final invalidParams = AddExpenseParams(
        expenseId: tExpenseId,
        vehicleId: '', // Empty vehicle ID
        aciklama: tAciklama,
        amount: tAmount,
        tur: tTur,
      );

      // act
      final result = await usecase(invalidParams);

      // assert
      expect(result, isA<Left<Failure, Vehicle>>());
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (vehicle) => fail('Expected Left but got Right'),
      );
      verifyNever(mockRepository.addExpense(any, any));
    });

    test('should return failure when repository fails', () async {
      // arrange
      when(mockRepository.addExpense(tVehicleId, any))
          .thenAnswer((_) async => Left(ServerFailure()));

      // act
      final result = await usecase(tParams);

      // assert
      expect(result, isA<Left<Failure, Vehicle>>());
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (vehicle) => fail('Expected Left but got Right'),
      );
      verify(mockRepository.addExpense(tVehicleId, any));
    });

    test('should create expense with current timestamp', () async {
      // arrange
      when(mockRepository.addExpense(tVehicleId, any))
          .thenAnswer((_) async => Right(tVehicle));

      // act
      final result = await usecase(tParams);

      // assert
      expect(result, isA<Right<Failure, Vehicle>>());
      
      // Verify that addExpense was called with an expense that has a recent timestamp
      final captured = verify(mockRepository.addExpense(tVehicleId, captureAny)).captured;
      final capturedExpense = captured.first as Expense;
      
      final now = DateTime.now();
      final timeDifference = now.difference(capturedExpense.tarih).inSeconds;
      expect(timeDifference, lessThan(5)); // Should be created within 5 seconds
    });
  });
}