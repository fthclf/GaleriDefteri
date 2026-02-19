import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:galeri_pro/core/errors/failures.dart';
import 'package:galeri_pro/features/customer_management/domain/entities/customer.dart';
import 'package:galeri_pro/features/customer_management/domain/repositories/customer_repository.dart';
import 'package:galeri_pro/features/customer_management/domain/usecases/create_customer.dart';

import 'create_customer_test.mocks.dart';

@GenerateMocks([CustomerRepository])
void main() {
  late CreateCustomer usecase;
  late MockCustomerRepository mockRepository;

  setUp(() {
    mockRepository = MockCustomerRepository();
    usecase = CreateCustomer(mockRepository);
  });

  group('CreateCustomer', () {
    const tAd = 'Ahmet Yılmaz';
    const tTelefon = '05551234567';
    const tGalleryId = 'gallery123';
    const tIlgilenilenAraclar = <String>[];

    test('should create customer successfully with valid data', () async {
      // arrange
      final tCustomer = Customer(
        id: 'customer123',
        ad: tAd,
        telefon: tTelefon,
        galleryId: tGalleryId,
        olusturmaTarihi: DateTime.now(),
        ilgilenilenAraclar: tIlgilenilenAraclar,
      );

      when(mockRepository.create(any))
          .thenAnswer((_) async => Right(tCustomer));

      // act
      final result = await usecase(
        ad: tAd,
        telefon: tTelefon,
        galleryId: tGalleryId,
        ilgilenilenAraclar: tIlgilenilenAraclar,
      );

      // assert
      expect(result, isA<Right<Failure, Customer>>());
      result.fold(
        (failure) => fail('Expected Right but got Left'),
        (customer) {
          expect(customer.ad, equals(tAd));
          expect(customer.telefon, equals(tTelefon));
          expect(customer.galleryId, equals(tGalleryId));
        },
      );
      verify(mockRepository.create(any)).called(1);
    });

    test('should trim whitespace from ad and telefon', () async {
      // arrange
      const tAdWithSpaces = '  Ahmet Yılmaz  ';
      const tTelefonWithSpaces = '  05551234567  ';
      
      final tCustomer = Customer(
        id: 'customer123',
        ad: tAd,
        telefon: tTelefon,
        galleryId: tGalleryId,
        olusturmaTarihi: DateTime.now(),
        ilgilenilenAraclar: tIlgilenilenAraclar,
      );

      when(mockRepository.create(any))
          .thenAnswer((_) async => Right(tCustomer));

      // act
      final result = await usecase(
        ad: tAdWithSpaces,
        telefon: tTelefonWithSpaces,
        galleryId: tGalleryId,
      );

      // assert
      expect(result, isA<Right<Failure, Customer>>());
      verify(mockRepository.create(argThat(predicate<Customer>((customer) =>
          customer.ad == tAd && customer.telefon == tTelefon)))).called(1);
    });

    test('should return failure when repository fails', () async {
      // arrange
      when(mockRepository.create(any))
          .thenAnswer((_) async => Left(ServerFailure()));

      // act
      final result = await usecase(
        ad: tAd,
        telefon: tTelefon,
        galleryId: tGalleryId,
      );

      // assert
      expect(result, isA<Left<Failure, Customer>>());
      verify(mockRepository.create(any)).called(1);
    });
  });
}