import 'package:flutter_test/flutter_test.dart';
import 'package:dartz/dartz.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:galeri_pro/core/errors/failures.dart';
import 'package:galeri_pro/features/vehicle_management/domain/entities/vehicle.dart';
import 'package:galeri_pro/features/vehicle_management/domain/repositories/vehicle_repository.dart';
import 'package:galeri_pro/features/vehicle_management/domain/usecases/update_vehicle_status.dart';

import 'update_vehicle_status_test.mocks.dart';

@GenerateMocks([VehicleRepository])
void main() {
  late UpdateVehicleStatus usecase;
  late MockVehicleRepository mockRepository;

  setUp(() {
    mockRepository = MockVehicleRepository();
    usecase = UpdateVehicleStatus(mockRepository);
  });

  group('UpdateVehicleStatus', () {
    const tVehicleId = 'test-vehicle-id';
    const tSatisFiyati = 180000.0;

    final tVehicle = Vehicle(
      id: tVehicleId,
      plaka: '34ABC123',
      marka: 'Toyota',
      model: 'Corolla',
      modelYili: 2020,
      alisFiyati: 150000.0,
      satisFiyati: tSatisFiyati,
      masraflar: const [],
      alisTarihi: DateTime.now(),
      durum: VehicleStatus.satildi,
      fotograflar: const [],
      galleryId: 'test-gallery-id',
    );

    test('should update vehicle status to sold when valid sale price is provided', () async {
      // arrange
      final params = UpdateVehicleStatusParams(
        vehicleId: tVehicleId,
        newStatus: VehicleStatus.satildi,
        satisFiyati: tSatisFiyati,
      );

      when(mockRepository.canTransitionStatus(tVehicleId, VehicleStatus.satildi))
          .thenAnswer((_) async => const Right(true));
      when(mockRepository.updateStatus(tVehicleId, VehicleStatus.satildi, satisFiyati: tSatisFiyati))
          .thenAnswer((_) async => Right(tVehicle));

      // act
      final result = await usecase(params);

      // assert
      expect(result, isA<Right<Failure, Vehicle>>());
      result.fold(
        (failure) => fail('Expected Right but got Left'),
        (vehicle) {
          expect(vehicle.durum, VehicleStatus.satildi);
          expect(vehicle.satisFiyati, tSatisFiyati);
        },
      );
      verify(mockRepository.canTransitionStatus(tVehicleId, VehicleStatus.satildi));
      verify(mockRepository.updateStatus(tVehicleId, VehicleStatus.satildi, satisFiyati: tSatisFiyati));
    });

    test('should return ValidationFailure when transitioning to sold without sale price', () async {
      // arrange
      final params = UpdateVehicleStatusParams(
        vehicleId: tVehicleId,
        newStatus: VehicleStatus.satildi,
        // No satisFiyati provided
      );

      when(mockRepository.canTransitionStatus(tVehicleId, VehicleStatus.satildi))
          .thenAnswer((_) async => const Right(true));

      // act
      final result = await usecase(params);

      // assert
      expect(result, isA<Left<Failure, Vehicle>>());
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (vehicle) => fail('Expected Left but got Right'),
      );
      verify(mockRepository.canTransitionStatus(tVehicleId, VehicleStatus.satildi));
      verifyNever(mockRepository.updateStatus(any, any, satisFiyati: anyNamed('satisFiyati')));
    });

    test('should return ValidationFailure when transitioning to sold with invalid sale price', () async {
      // arrange
      final params = UpdateVehicleStatusParams(
        vehicleId: tVehicleId,
        newStatus: VehicleStatus.satildi,
        satisFiyati: 0.0, // Invalid price
      );

      when(mockRepository.canTransitionStatus(tVehicleId, VehicleStatus.satildi))
          .thenAnswer((_) async => const Right(true));

      // act
      final result = await usecase(params);

      // assert
      expect(result, isA<Left<Failure, Vehicle>>());
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (vehicle) => fail('Expected Left but got Right'),
      );
      verify(mockRepository.canTransitionStatus(tVehicleId, VehicleStatus.satildi));
      verifyNever(mockRepository.updateStatus(any, any, satisFiyati: anyNamed('satisFiyati')));
    });

    test('should return ValidationFailure when status transition is not allowed', () async {
      // arrange
      final params = UpdateVehicleStatusParams(
        vehicleId: tVehicleId,
        newStatus: VehicleStatus.stokta,
      );

      when(mockRepository.canTransitionStatus(tVehicleId, VehicleStatus.stokta))
          .thenAnswer((_) async => const Right(false)); // Transition not allowed

      // act
      final result = await usecase(params);

      // assert
      expect(result, isA<Left<Failure, Vehicle>>());
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (vehicle) => fail('Expected Left but got Right'),
      );
      verify(mockRepository.canTransitionStatus(tVehicleId, VehicleStatus.stokta));
      verifyNever(mockRepository.updateStatus(any, any, satisFiyati: anyNamed('satisFiyati')));
    });

    test('should update status to rezerve without requiring sale price', () async {
      // arrange
      final params = UpdateVehicleStatusParams(
        vehicleId: tVehicleId,
        newStatus: VehicleStatus.rezerve,
      );

      final reservedVehicle = tVehicle.copyWith(durum: VehicleStatus.rezerve);

      when(mockRepository.canTransitionStatus(tVehicleId, VehicleStatus.rezerve))
          .thenAnswer((_) async => const Right(true));
      when(mockRepository.updateStatus(tVehicleId, VehicleStatus.rezerve))
          .thenAnswer((_) async => Right(reservedVehicle));

      // act
      final result = await usecase(params);

      // assert
      expect(result, isA<Right<Failure, Vehicle>>());
      result.fold(
        (failure) => fail('Expected Right but got Left'),
        (vehicle) => expect(vehicle.durum, VehicleStatus.rezerve),
      );
      verify(mockRepository.canTransitionStatus(tVehicleId, VehicleStatus.rezerve));
      verify(mockRepository.updateStatus(tVehicleId, VehicleStatus.rezerve));
    });
  });
}