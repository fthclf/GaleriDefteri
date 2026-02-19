import 'package:flutter_test/flutter_test.dart';
import 'package:dartz/dartz.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:galeri_pro/core/errors/failures.dart';
import 'package:galeri_pro/features/vehicle_management/domain/entities/vehicle.dart';
import 'package:galeri_pro/features/vehicle_management/domain/repositories/vehicle_repository.dart';
import 'package:galeri_pro/features/vehicle_management/domain/usecases/create_vehicle.dart';

import 'create_vehicle_test.mocks.dart';

@GenerateMocks([VehicleRepository])
void main() {
  late CreateVehicle usecase;
  late MockVehicleRepository mockRepository;

  setUp(() {
    mockRepository = MockVehicleRepository();
    usecase = CreateVehicle(mockRepository);
  });

  group('CreateVehicle', () {
    const tVehicleId = 'test-vehicle-id';
    const tPlaka = '34ABC123';
    const tMarka = 'Toyota';
    const tModel = 'Corolla';
    const tModelYili = 2020;
    const tAlisFiyati = 150000.0;
    const tGalleryId = 'test-gallery-id';

    final tVehicle = Vehicle(
      id: tVehicleId,
      plaka: tPlaka,
      marka: tMarka,
      model: tModel,
      modelYili: tModelYili,
      alisFiyati: tAlisFiyati,
      masraflar: const [],
      alisTarihi: DateTime.now(),
      durum: VehicleStatus.stokta,
      fotograflar: const [],
      galleryId: tGalleryId,
    );

    final tParams = CreateVehicleParams(
      id: tVehicleId,
      plaka: tPlaka,
      marka: tMarka,
      model: tModel,
      modelYili: tModelYili,
      alisFiyati: tAlisFiyati,
      galleryId: tGalleryId,
    );

    test('should create vehicle with default values when valid data is provided', () async {
      // arrange
      when(mockRepository.create(any)).thenAnswer((_) async => Right(tVehicle));

      // act
      final result = await usecase(tParams);

      // assert
      expect(result, isA<Right<Failure, Vehicle>>());
      result.fold(
        (failure) => fail('Expected Right but got Left'),
        (vehicle) {
          expect(vehicle.durum, VehicleStatus.stokta);
          expect(vehicle.masraflar, isEmpty);
          expect(vehicle.fotograflar, isEmpty);
        },
      );
      verify(mockRepository.create(any));
    });

    test('should return ValidationFailure when plaka is empty', () async {
      // arrange
      final invalidParams = CreateVehicleParams(
        id: tVehicleId,
        plaka: '', // Empty plaka
        marka: tMarka,
        model: tModel,
        modelYili: tModelYili,
        alisFiyati: tAlisFiyati,
        galleryId: tGalleryId,
      );

      // act
      final result = await usecase(invalidParams);

      // assert
      expect(result, isA<Left<Failure, Vehicle>>());
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (vehicle) => fail('Expected Left but got Right'),
      );
      verifyNever(mockRepository.create(any));
    });

    test('should return ValidationFailure when marka is empty', () async {
      // arrange
      final invalidParams = CreateVehicleParams(
        id: tVehicleId,
        plaka: tPlaka,
        marka: '', // Empty marka
        model: tModel,
        modelYili: tModelYili,
        alisFiyati: tAlisFiyati,
        galleryId: tGalleryId,
      );

      // act
      final result = await usecase(invalidParams);

      // assert
      expect(result, isA<Left<Failure, Vehicle>>());
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (vehicle) => fail('Expected Left but got Right'),
      );
      verifyNever(mockRepository.create(any));
    });

    test('should return ValidationFailure when alisFiyati is zero or negative', () async {
      // arrange
      final invalidParams = CreateVehicleParams(
        id: tVehicleId,
        plaka: tPlaka,
        marka: tMarka,
        model: tModel,
        modelYili: tModelYili,
        alisFiyati: 0.0, // Invalid price
        galleryId: tGalleryId,
      );

      // act
      final result = await usecase(invalidParams);

      // assert
      expect(result, isA<Left<Failure, Vehicle>>());
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (vehicle) => fail('Expected Left but got Right'),
      );
      verifyNever(mockRepository.create(any));
    });

    test('should return ValidationFailure when modelYili is invalid', () async {
      // arrange
      final invalidParams = CreateVehicleParams(
        id: tVehicleId,
        plaka: tPlaka,
        marka: tMarka,
        model: tModel,
        modelYili: 1800, // Invalid year
        alisFiyati: tAlisFiyati,
        galleryId: tGalleryId,
      );

      // act
      final result = await usecase(invalidParams);

      // assert
      expect(result, isA<Left<Failure, Vehicle>>());
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (vehicle) => fail('Expected Left but got Right'),
      );
      verifyNever(mockRepository.create(any));
    });

    test('should return failure when repository fails', () async {
      // arrange
      when(mockRepository.create(any)).thenAnswer((_) async => Left(ServerFailure()));

      // act
      final result = await usecase(tParams);

      // assert
      expect(result, isA<Left<Failure, Vehicle>>());
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (vehicle) => fail('Expected Left but got Right'),
      );
      verify(mockRepository.create(any));
    });
  });
}