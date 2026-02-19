import 'package:flutter_test/flutter_test.dart';
import 'package:galeri_pro/features/authentication/domain/entities/user.dart';

void main() {
  group('User Entity', () {
    group('validatePhoneNumber', () {
      test('should accept valid Turkish mobile number with country code', () {
        expect(() => User.validatePhoneNumber('+905551234567'), returnsNormally);
      });

      test('should accept valid Turkish mobile number without country code', () {
        expect(() => User.validatePhoneNumber('5551234567'), returnsNormally);
      });

      test('should throw ArgumentError for empty phone number', () {
        expect(
          () => User.validatePhoneNumber(''),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('should throw ArgumentError for invalid length', () {
        expect(
          () => User.validatePhoneNumber('123'),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('should throw ArgumentError for non-mobile number', () {
        expect(
          () => User.validatePhoneNumber('2123456789'),
          throwsA(isA<ArgumentError>()),
        );
      });
    });

    group('formatPhoneNumber', () {
      test('should format 10-digit number correctly', () {
        final result = User.formatPhoneNumber('5551234567');
        expect(result, equals('+905551234567'));
      });

      test('should format 11-digit number with leading 0', () {
        final result = User.formatPhoneNumber('05551234567');
        expect(result, equals('+905551234567'));
      });

      test('should format 11-digit number with country code', () {
        final result = User.formatPhoneNumber('905551234567');
        expect(result, equals('+905551234567'));
      });

      test('should handle already formatted number', () {
        final result = User.formatPhoneNumber('+905551234567');
        expect(result, equals('+905551234567'));
      });
    });

    group('User creation', () {
      test('should create user with all required fields', () {
        final user = User(
          id: 'test-id',
          phoneNumber: '+905551234567',
          galleryId: 'gallery-123',
          createdAt: DateTime.now(),
        );

        expect(user.id, equals('test-id'));
        expect(user.phoneNumber, equals('+905551234567'));
        expect(user.galleryId, equals('gallery-123'));
        expect(user.lastLoginAt, isNull);
      });

      test('should support copyWith method', () {
        final originalUser = User(
          id: 'test-id',
          phoneNumber: '+905551234567',
          galleryId: 'gallery-123',
          createdAt: DateTime.now(),
        );

        final updatedUser = originalUser.copyWith(
          lastLoginAt: DateTime.now(),
        );

        expect(updatedUser.id, equals(originalUser.id));
        expect(updatedUser.phoneNumber, equals(originalUser.phoneNumber));
        expect(updatedUser.galleryId, equals(originalUser.galleryId));
        expect(updatedUser.lastLoginAt, isNotNull);
      });
    });
  });
}