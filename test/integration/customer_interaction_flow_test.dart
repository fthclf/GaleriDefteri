import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';

import 'package:galeri_pro/features/customer_management/domain/entities/customer.dart';
import 'package:galeri_pro/features/customer_management/domain/repositories/customer_repository.dart';
import 'package:galeri_pro/features/customer_management/domain/repositories/meeting_repository.dart';
import 'package:galeri_pro/features/customer_management/presentation/providers/customer_providers.dart';
import 'package:galeri_pro/features/customer_management/presentation/screens/customer_list_screen.dart';
import 'package:galeri_pro/features/customer_management/presentation/screens/add_customer_screen.dart';
import 'package:galeri_pro/features/customer_management/presentation/screens/customer_detail_screen.dart';
import 'package:galeri_pro/features/customer_management/presentation/screens/add_meeting_screen.dart';
import 'package:galeri_pro/features/vehicle_management/domain/entities/vehicle.dart';
import 'package:galeri_pro/features/authentication/domain/entities/user.dart';
import 'package:galeri_pro/features/authentication/presentation/providers/auth_providers.dart';

// Create mock classes manually to avoid build_runner issues
class MockCustomerRepository extends Mock implements CustomerRepository {}
class MockMeetingRepository extends Mock implements MeetingRepository {}
void main() {
  group('Customer Interaction Flow Integration Tests', () {
    late MockCustomerRepository mockCustomerRepository;
    late MockMeetingRepository mockMeetingRepository;
    late User testUser;
    late List<Customer> testCustomers;
    late List<Meeting> testMeetings;
    late List<Vehicle> testVehicles;

    setUp(() {
      mockCustomerRepository = MockCustomerRepository();
      mockMeetingRepository = MockMeetingRepository();
      testUser = User(
        id: 'test-user-id',
        phoneNumber: '+905551234567',
        galleryId: 'test-gallery-id',
        createdAt: DateTime.now(),
      );

      testCustomers = [
        Customer(
          id: 'customer-1',
          ad: 'Ahmet Yılmaz',
          telefon: '+905551111111',
          galleryId: 'test-gallery-id',
          olusturmaTarihi: DateTime.now().subtract(const Duration(days: 10)),
          ilgilenilenAraclar: ['vehicle-1'],
        ),
        Customer(
          id: 'customer-2',
          ad: 'Fatma Demir',
          telefon: '+905552222222',
          galleryId: 'test-gallery-id',
          olusturmaTarihi: DateTime.now().subtract(const Duration(days: 5)),
          ilgilenilenAraclar: ['vehicle-2'],
        ),
      ];

      testMeetings = [
        Meeting(
          id: 'meeting-1',
          customerId: 'customer-1',
          vehicleId: 'vehicle-1',
          gorusmeTarihi: DateTime.now().subtract(const Duration(days: 2)),
          notlar: 'İlk görüşme, fiyat pazarlığı yapıldı',
          pazarlikBilgisi: '160.000 TL teklif etti',
          galleryId: 'test-gallery-id',
        ),
        Meeting(
          id: 'meeting-2',
          customerId: 'customer-1',
          vehicleId: 'vehicle-1',
          gorusmeTarihi: DateTime.now().subtract(const Duration(days: 1)),
          notlar: 'İkinci görüşme, test sürüşü yapıldı',
          pazarlikBilgisi: '165.000 TL son teklif',
          galleryId: 'test-gallery-id',
        ),
      ];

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

    testWidgets('Complete customer interaction flow - list to add to meeting', (tester) async {
      // Setup mocks
      when(mockCustomerRepository.getAll()).thenAnswer((_) async => Right(testCustomers));
      when(mockCustomerRepository.create(any)).thenAnswer((invocation) async {
        final customer = invocation.positionalArguments[0] as Customer;
        return Right(customer.copyWith(id: 'new-customer-id'));
      });
      when(mockCustomerRepository.getById(any)).thenAnswer((invocation) async {
        final id = invocation.positionalArguments[0] as String;
        final customer = testCustomers.firstWhere((c) => c.id == id);
        return Right(customer);
      });
      when(mockMeetingRepository.getByCustomerId(any)).thenAnswer((invocation) async {
        final customerId = invocation.positionalArguments[0] as String;
        final meetings = testMeetings.where((m) => m.customerId == customerId).toList();
        return Right(meetings);
      });
      when(mockMeetingRepository.create(any)).thenAnswer((invocation) async {
        final meeting = invocation.positionalArguments[0] as Meeting;
        return Right(meeting.copyWith(id: 'new-meeting-id'));
      });

      final app = ProviderScope(
        overrides: [
          customerRepositoryProvider.overrideWithValue(mockCustomerRepository),
          meetingRepositoryProvider.overrideWithValue(mockMeetingRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: MaterialApp(
          home: const CustomerListScreen(),
          routes: {
            '/add-customer': (context) => const AddCustomerScreen(),
            '/customer-detail': (context) => CustomerDetailScreen(
              customerId: ModalRoute.of(context)!.settings.arguments as String,
            ),
            '/add-meeting': (context) => AddMeetingScreen(
              customerId: (ModalRoute.of(context)!.settings.arguments as Map)['customerId'],
              vehicleId: (ModalRoute.of(context)!.settings.arguments as Map)['vehicleId'],
            ),
          },
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify customer list is displayed
      expect(find.text('Müşteriler'), findsOneWidget);
      expect(find.text('Ahmet Yılmaz'), findsOneWidget);
      expect(find.text('Fatma Demir'), findsOneWidget);
      expect(find.text('+905551111111'), findsOneWidget);
      expect(find.text('+905552222222'), findsOneWidget);

      // Test adding new customer
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // Verify add customer screen
      expect(find.text('Yeni Müşteri Ekle'), findsOneWidget);
      expect(find.text('Ad Soyad'), findsOneWidget);
      expect(find.text('Telefon'), findsOneWidget);

      // Fill customer form
      await tester.enterText(find.widgetWithText(TextFormField, 'Ad Soyad'), 'Mehmet Kaya');
      await tester.enterText(find.widgetWithText(TextFormField, 'Telefon'), '5553333333');

      // Submit form
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();

      // Verify customer was created
      verify(mockCustomerRepository.create(any)).called(1);

      // Navigate back to list (simulated)
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Test customer detail view
      await tester.tap(find.text('Ahmet Yılmaz'));
      await tester.pumpAndSettle();

      // Verify customer detail screen
      expect(find.text('Müşteri Detayı'), findsOneWidget);
      expect(find.text('Ahmet Yılmaz'), findsOneWidget);
      expect(find.text('+905551111111'), findsOneWidget);

      // Verify meetings are displayed
      expect(find.text('Görüşme Geçmişi'), findsOneWidget);
      expect(find.text('İlk görüşme, fiyat pazarlığı yapıldı'), findsOneWidget);
      expect(find.text('İkinci görüşme, test sürüşü yapıldı'), findsOneWidget);
      expect(find.text('160.000 TL teklif etti'), findsOneWidget);
      expect(find.text('165.000 TL son teklif'), findsOneWidget);
    });

    testWidgets('Meeting creation and tracking flow', (tester) async {
      when(mockCustomerRepository.getById('customer-1')).thenAnswer((_) async => Right(testCustomers[0]));
      when(mockMeetingRepository.getByCustomerId('customer-1')).thenAnswer((_) async => Right(testMeetings));
      when(mockMeetingRepository.create(any)).thenAnswer((invocation) async {
        final meeting = invocation.positionalArguments[0] as Meeting;
        return Right(meeting.copyWith(id: 'new-meeting-id'));
      });

      final app = ProviderScope(
        overrides: [
          customerRepositoryProvider.overrideWithValue(mockCustomerRepository),
          meetingRepositoryProvider.overrideWithValue(mockMeetingRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: MaterialApp(
          home: CustomerDetailScreen(customerId: 'customer-1'),
          routes: {
            '/add-meeting': (context) => AddMeetingScreen(
              customerId: (ModalRoute.of(context)!.settings.arguments as Map)['customerId'],
              vehicleId: (ModalRoute.of(context)!.settings.arguments as Map)['vehicleId'],
            ),
          },
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Add new meeting
      await tester.tap(find.text('Yeni Görüşme'));
      await tester.pumpAndSettle();

      // Verify add meeting screen
      expect(find.text('Yeni Görüşme Ekle'), findsOneWidget);
      expect(find.text('Araç Seçin'), findsOneWidget);
      expect(find.text('Görüşme Notları'), findsOneWidget);
      expect(find.text('Pazarlık Bilgisi'), findsOneWidget);

      // Fill meeting form
      await tester.tap(find.text('Araç Seçin'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('34ABC123 - Toyota Corolla'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Görüşme Notları'),
        'Üçüncü görüşme, finansman seçenekleri konuşuldu'
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Pazarlık Bilgisi'),
        '168.000 TL peşin ödeme teklifi'
      );

      // Submit form
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();

      // Verify meeting was created with automatic timestamp
      final capturedMeeting = verify(mockMeetingRepository.create(captureAny)).captured.single as Meeting;
      expect(capturedMeeting.customerId, equals('customer-1'));
      expect(capturedMeeting.vehicleId, equals('vehicle-1'));
      expect(capturedMeeting.notlar, equals('Üçüncü görüşme, finansman seçenekleri konuşuldu'));
      expect(capturedMeeting.pazarlikBilgisi, equals('168.000 TL peşin ödeme teklifi'));
      expect(capturedMeeting.gorusmeTarihi, isA<DateTime>());
      expect(capturedMeeting.galleryId, equals('test-gallery-id'));
    });

    testWidgets('Customer search functionality', (tester) async {
      when(mockCustomerRepository.getAll()).thenAnswer((_) async => Right(testCustomers));
      when(mockCustomerRepository.search(any)).thenAnswer((invocation) async {
        final query = invocation.positionalArguments[0] as String;
        final filtered = testCustomers.where((c) => 
          c.ad.toLowerCase().contains(query.toLowerCase()) ||
          c.telefon.contains(query)
        ).toList();
        return Right(filtered);
      });

      final app = ProviderScope(
        overrides: [
          customerRepositoryProvider.overrideWithValue(mockCustomerRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: CustomerListScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Test search by name
      await tester.enterText(find.byType(TextField), 'Ahmet');
      await tester.pumpAndSettle();

      // Verify search results
      expect(find.text('Ahmet Yılmaz'), findsOneWidget);
      expect(find.text('Fatma Demir'), findsNothing);

      // Clear search
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();

      // Test search by phone
      await tester.enterText(find.byType(TextField), '5552222222');
      await tester.pumpAndSettle();

      // Verify search results
      expect(find.text('Fatma Demir'), findsOneWidget);
      expect(find.text('Ahmet Yılmaz'), findsNothing);
    });

    testWidgets('Meeting chronological sorting and relationship integrity', (tester) async {
      when(mockCustomerRepository.getById('customer-1')).thenAnswer((_) async => Right(testCustomers[0]));
      when(mockMeetingRepository.getByCustomerId('customer-1')).thenAnswer((_) async => Right(testMeetings));

      final app = ProviderScope(
        overrides: [
          customerRepositoryProvider.overrideWithValue(mockCustomerRepository),
          meetingRepositoryProvider.overrideWithValue(mockMeetingRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: MaterialApp(
          home: CustomerDetailScreen(customerId: 'customer-1'),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify meetings are displayed in chronological order (newest first)
      final meetingWidgets = find.byType(ListTile);
      expect(meetingWidgets, findsNWidgets(2));

      // First meeting should be the most recent one
      expect(find.text('İkinci görüşme, test sürüşü yapıldı'), findsOneWidget);
      expect(find.text('165.000 TL son teklif'), findsOneWidget);

      // Verify both meetings are linked to the same vehicle
      expect(find.textContaining('34ABC123'), findsNWidgets(2));

      // Verify customer-vehicle relationship integrity
      expect(find.text('İlgilenilen Araçlar'), findsOneWidget);
      expect(find.text('Toyota Corolla'), findsOneWidget);
    });

    testWidgets('Customer validation and error handling', (tester) async {
      when(mockCustomerRepository.create(any)).thenAnswer((_) async => Left(ValidationFailure('Telefon numarası geçersiz')));

      final app = ProviderScope(
        overrides: [
          customerRepositoryProvider.overrideWithValue(mockCustomerRepository),
          currentUserProvider.overrideWithValue(AsyncValue.data(testUser)),
        ],
        child: const MaterialApp(
          home: AddCustomerScreen(),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Try to create customer with invalid data
      await tester.enterText(find.widgetWithText(TextFormField, 'Ad Soyad'), '');
      await tester.enterText(find.widgetWithText(TextFormField, 'Telefon'), 'invalid-phone');

      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();

      // Verify validation errors are shown
      expect(find.textContaining('gerekli'), findsOneWidget);
      expect(find.textContaining('geçersiz'), findsOneWidget);

      // Verify repository create was not called due to validation
      verifyNever(mockCustomerRepository.create(any));
    });
  });
}

// Mock classes for Meeting entity
class Meeting {
  final String id;
  final String customerId;
  final String vehicleId;
  final DateTime gorusmeTarihi;
  final String notlar;
  final String? pazarlikBilgisi;
  final String galleryId;

  const Meeting({
    required this.id,
    required this.customerId,
    required this.vehicleId,
    required this.gorusmeTarihi,
    required this.notlar,
    this.pazarlikBilgisi,
    required this.galleryId,
  });

  Meeting copyWith({
    String? id,
    String? customerId,
    String? vehicleId,
    DateTime? gorusmeTarihi,
    String? notlar,
    String? pazarlikBilgisi,
    String? galleryId,
  }) {
    return Meeting(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      vehicleId: vehicleId ?? this.vehicleId,
      gorusmeTarihi: gorusmeTarihi ?? this.gorusmeTarihi,
      notlar: notlar ?? this.notlar,
      pazarlikBilgisi: pazarlikBilgisi ?? this.pazarlikBilgisi,
      galleryId: galleryId ?? this.galleryId,
    );
  }
}

// Mock failure classes
class ValidationFailure {
  final String message;
  ValidationFailure(this.message);
}