import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:galeri_pro/core/errors/failures.dart';
import 'package:galeri_pro/features/customer_management/domain/entities/customer.dart';
import 'package:galeri_pro/features/customer_management/domain/repositories/meeting_repository.dart';
import 'package:galeri_pro/features/customer_management/domain/usecases/create_meeting.dart';

import 'create_meeting_test.mocks.dart';

@GenerateMocks([MeetingRepository])
void main() {
  late CreateMeeting usecase;
  late MockMeetingRepository mockRepository;

  setUp(() {
    mockRepository = MockMeetingRepository();
    usecase = CreateMeeting(mockRepository);
  });

  group('CreateMeeting', () {
    const tCustomerId = 'customer123';
    const tVehicleId = 'vehicle123';
    const tNotlar = 'Müşteri araçla ilgileniyor';
    const tPazarlikBilgisi = '150.000 TL teklif etti';

    test('should create meeting successfully with valid data', () async {
      // arrange
      final tMeeting = Meeting(
        id: 'meeting123',
        customerId: tCustomerId,
        vehicleId: tVehicleId,
        gorusmeTarihi: DateTime.now(),
        notlar: tNotlar,
        pazarlikBilgisi: tPazarlikBilgisi,
        galleryId: 'gallery123',
      );

      when(mockRepository.createWithAutoTimestamp(
        customerId: anyNamed('customerId'),
        vehicleId: anyNamed('vehicleId'),
        notlar: anyNamed('notlar'),
        pazarlikBilgisi: anyNamed('pazarlikBilgisi'),
      )).thenAnswer((_) async => Right(tMeeting));

      // act
      final result = await usecase(
        customerId: tCustomerId,
        vehicleId: tVehicleId,
        notlar: tNotlar,
        pazarlikBilgisi: tPazarlikBilgisi,
      );

      // assert
      expect(result, isA<Right<Failure, Meeting>>());
      result.fold(
        (failure) => fail('Expected Right but got Left'),
        (meeting) {
          expect(meeting.customerId, equals(tCustomerId));
          expect(meeting.vehicleId, equals(tVehicleId));
          expect(meeting.notlar, equals(tNotlar));
          expect(meeting.pazarlikBilgisi, equals(tPazarlikBilgisi));
        },
      );
      verify(mockRepository.createWithAutoTimestamp(
        customerId: tCustomerId,
        vehicleId: tVehicleId,
        notlar: tNotlar,
        pazarlikBilgisi: tPazarlikBilgisi,
      )).called(1);
    });

    test('should trim whitespace from notlar and pazarlikBilgisi', () async {
      // arrange
      const tNotlarWithSpaces = '  Müşteri araçla ilgileniyor  ';
      const tPazarlikBilgisiWithSpaces = '  150.000 TL teklif etti  ';
      
      final tMeeting = Meeting(
        id: 'meeting123',
        customerId: tCustomerId,
        vehicleId: tVehicleId,
        gorusmeTarihi: DateTime.now(),
        notlar: tNotlar,
        pazarlikBilgisi: tPazarlikBilgisi,
        galleryId: 'gallery123',
      );

      when(mockRepository.createWithAutoTimestamp(
        customerId: anyNamed('customerId'),
        vehicleId: anyNamed('vehicleId'),
        notlar: anyNamed('notlar'),
        pazarlikBilgisi: anyNamed('pazarlikBilgisi'),
      )).thenAnswer((_) async => Right(tMeeting));

      // act
      final result = await usecase(
        customerId: tCustomerId,
        vehicleId: tVehicleId,
        notlar: tNotlarWithSpaces,
        pazarlikBilgisi: tPazarlikBilgisiWithSpaces,
      );

      // assert
      expect(result, isA<Right<Failure, Meeting>>());
      verify(mockRepository.createWithAutoTimestamp(
        customerId: tCustomerId,
        vehicleId: tVehicleId,
        notlar: tNotlar,
        pazarlikBilgisi: tPazarlikBilgisi,
      )).called(1);
    });

    test('should create meeting without pazarlikBilgisi', () async {
      // arrange
      final tMeeting = Meeting(
        id: 'meeting123',
        customerId: tCustomerId,
        vehicleId: tVehicleId,
        gorusmeTarihi: DateTime.now(),
        notlar: tNotlar,
        pazarlikBilgisi: null,
        galleryId: 'gallery123',
      );

      when(mockRepository.createWithAutoTimestamp(
        customerId: anyNamed('customerId'),
        vehicleId: anyNamed('vehicleId'),
        notlar: anyNamed('notlar'),
        pazarlikBilgisi: anyNamed('pazarlikBilgisi'),
      )).thenAnswer((_) async => Right(tMeeting));

      // act
      final result = await usecase(
        customerId: tCustomerId,
        vehicleId: tVehicleId,
        notlar: tNotlar,
      );

      // assert
      expect(result, isA<Right<Failure, Meeting>>());
      verify(mockRepository.createWithAutoTimestamp(
        customerId: tCustomerId,
        vehicleId: tVehicleId,
        notlar: tNotlar,
        pazarlikBilgisi: null,
      )).called(1);
    });

    test('should return failure when repository fails', () async {
      // arrange
      when(mockRepository.createWithAutoTimestamp(
        customerId: anyNamed('customerId'),
        vehicleId: anyNamed('vehicleId'),
        notlar: anyNamed('notlar'),
        pazarlikBilgisi: anyNamed('pazarlikBilgisi'),
      )).thenAnswer((_) async => Left(ServerFailure()));

      // act
      final result = await usecase(
        customerId: tCustomerId,
        vehicleId: tVehicleId,
        notlar: tNotlar,
      );

      // assert
      expect(result, isA<Left<Failure, Meeting>>());
      verify(mockRepository.createWithAutoTimestamp(
        customerId: tCustomerId,
        vehicleId: tVehicleId,
        notlar: tNotlar,
        pazarlikBilgisi: null,
      )).called(1);
    });
  });
}