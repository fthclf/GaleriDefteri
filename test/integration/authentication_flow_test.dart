import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:galeri_pro/main.dart';
import 'package:galeri_pro/features/authentication/data/datasources/firebase_auth_datasource.dart';
import 'package:galeri_pro/features/authentication/presentation/providers/auth_providers.dart';
import 'package:galeri_pro/features/authentication/domain/entities/user.dart' as app_user;

// Create mock classes manually to avoid build_runner issues
class MockFirebaseAuthDataSource extends Mock implements FirebaseAuthDataSource {}
class MockUser extends Mock implements User {}
class MockUserCredential extends Mock implements UserCredential {}
void main() {
  group('Authentication Flow Integration Tests', () {
    late MockFirebaseAuthDataSource mockAuthDataSource;
    late MockUser mockFirebaseUser;
    late MockUserCredential mockUserCredential;

    setUp(() {
      mockAuthDataSource = MockFirebaseAuthDataSource();
      mockFirebaseUser = MockUser();
      mockUserCredential = MockUserCredential();
    });

    testWidgets('Complete authentication flow - phone input to dashboard', (tester) async {
      // Setup mock responses
      when(mockFirebaseUser.uid).thenReturn('test-user-id');
      when(mockFirebaseUser.phoneNumber).thenReturn('+905551234567');
      when(mockUserCredential.user).thenReturn(mockFirebaseUser);
      
      when(mockAuthDataSource.sendOTP(any)).thenAnswer((_) async {});
      when(mockAuthDataSource.verifyOTP(any, any)).thenAnswer((_) async => mockUserCredential);
      when(mockAuthDataSource.getCurrentUser()).thenAnswer((_) async => app_user.User(
        id: 'test-user-id',
        phoneNumber: '+905551234567',
        galleryId: 'test-gallery-id',
        createdAt: DateTime.now(),
      ));

      // Create app with mocked auth provider
      final app = ProviderScope(
        overrides: [
          authDataSourceProvider.overrideWithValue(mockAuthDataSource),
        ],
        child: const GaleriProApp(),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify phone input screen is shown
      expect(find.text('Telefon Numaranızı Girin'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);

      // Enter phone number
      await tester.enterText(find.byType(TextFormField), '5551234567');
      await tester.tap(find.text('OTP Gönder'));
      await tester.pumpAndSettle();

      // Verify OTP was sent
      verify(mockAuthDataSource.sendOTP('+905551234567')).called(1);

      // Verify OTP verification screen is shown
      expect(find.text('Doğrulama Kodu'), findsOneWidget);

      // Enter OTP code
      final otpFields = find.byType(TextFormField);
      expect(otpFields, findsNWidgets(6)); // 6 OTP input fields

      // Simulate entering OTP digits
      for (int i = 0; i < 6; i++) {
        await tester.enterText(otpFields.at(i), '${i + 1}');
      }
      
      await tester.tap(find.text('Doğrula'));
      await tester.pumpAndSettle();

      // Verify OTP verification was called
      verify(mockAuthDataSource.verifyOTP('+905551234567', '123456')).called(1);

      // Verify dashboard is shown after successful authentication
      expect(find.text('Ana Sayfa'), findsOneWidget);
      expect(find.text('Araçlar'), findsOneWidget);
      expect(find.text('Müşteriler'), findsOneWidget);
      expect(find.text('Raporlar'), findsOneWidget);
    });

    testWidgets('Authentication failure handling', (tester) async {
      // Setup mock to throw exception
      when(mockAuthDataSource.sendOTP(any)).thenThrow(Exception('SMS gönderimi başarısız'));

      final app = ProviderScope(
        overrides: [
          authDataSourceProvider.overrideWithValue(mockAuthDataSource),
        ],
        child: const GaleriProApp(),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Enter phone number
      await tester.enterText(find.byType(TextFormField), '5551234567');
      await tester.tap(find.text('OTP Gönder'));
      await tester.pumpAndSettle();

      // Verify error message is shown
      expect(find.textContaining('hata'), findsOneWidget);
      expect(find.text('Tekrar Dene'), findsOneWidget);
    });

    testWidgets('Invalid OTP handling with rate limiting', (tester) async {
      // Setup mocks
      when(mockAuthDataSource.sendOTP(any)).thenAnswer((_) async {});
      when(mockAuthDataSource.verifyOTP(any, any))
          .thenThrow(Exception('Geçersiz kod'));

      final app = ProviderScope(
        overrides: [
          authDataSourceProvider.overrideWithValue(mockAuthDataSource),
        ],
        child: const GaleriProApp(),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Navigate to OTP screen
      await tester.enterText(find.byType(TextFormField), '5551234567');
      await tester.tap(find.text('OTP Gönder'));
      await tester.pumpAndSettle();

      // Try invalid OTP 3 times
      for (int attempt = 0; attempt < 3; attempt++) {
        final otpFields = find.byType(TextFormField);
        for (int i = 0; i < 6; i++) {
          await tester.enterText(otpFields.at(i), '0');
        }
        
        await tester.tap(find.text('Doğrula'));
        await tester.pumpAndSettle();

        if (attempt < 2) {
          expect(find.textContaining('Geçersiz'), findsOneWidget);
        }
      }

      // After 3 attempts, should show rate limiting message
      expect(find.textContaining('15 dakika'), findsOneWidget);
    });

    testWidgets('Session expiration handling', (tester) async {
      // Setup initial successful auth
      when(mockFirebaseUser.uid).thenReturn('test-user-id');
      when(mockFirebaseUser.phoneNumber).thenReturn('+905551234567');
      when(mockUserCredential.user).thenReturn(mockFirebaseUser);
      
      when(mockAuthDataSource.getCurrentUser()).thenAnswer((_) async => app_user.User(
        id: 'test-user-id',
        phoneNumber: '+905551234567',
        galleryId: 'test-gallery-id',
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now().subtract(const Duration(hours: 25)), // Expired session
      ));

      final app = ProviderScope(
        overrides: [
          authDataSourceProvider.overrideWithValue(mockAuthDataSource),
        ],
        child: const GaleriProApp(),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Should redirect to phone input due to expired session
      expect(find.text('Telefon Numaranızı Girin'), findsOneWidget);
    });
  });
}