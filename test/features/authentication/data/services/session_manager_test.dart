import 'package:flutter_test/flutter_test.dart';
import 'package:galeri_pro/features/authentication/data/services/session_manager.dart';

void main() {
  group('SessionManager', () {
    group('SessionInfo', () {
      test('should calculate time until expiration correctly', () {
        final now = DateTime.now();
        final expiresAt = now.add(const Duration(minutes: 30));
        
        final sessionInfo = SessionInfo(
          userId: 'test-user',
          phoneNumber: '+905551234567',
          isValid: true,
          lastRefresh: now,
          expiresAt: expiresAt,
        );

        final timeUntilExpiration = sessionInfo.timeUntilExpiration;
        expect(timeUntilExpiration.inMinutes, greaterThan(25));
        expect(timeUntilExpiration.inMinutes, lessThanOrEqualTo(30));
      });

      test('should detect when session will expire soon', () {
        final now = DateTime.now();
        final expiresAt = now.add(const Duration(minutes: 3));
        
        final sessionInfo = SessionInfo(
          userId: 'test-user',
          phoneNumber: '+905551234567',
          isValid: true,
          lastRefresh: now,
          expiresAt: expiresAt,
        );

        expect(sessionInfo.willExpireSoon, isTrue);
      });

      test('should return zero duration for expired session', () {
        final now = DateTime.now();
        final expiresAt = now.subtract(const Duration(minutes: 10));
        
        final sessionInfo = SessionInfo(
          userId: 'test-user',
          phoneNumber: '+905551234567',
          isValid: false,
          lastRefresh: now,
          expiresAt: expiresAt,
        );

        expect(sessionInfo.timeUntilExpiration, equals(Duration.zero));
      });

      test('should not expire soon when more than 5 minutes remaining', () {
        final now = DateTime.now();
        final expiresAt = now.add(const Duration(minutes: 10));
        
        final sessionInfo = SessionInfo(
          userId: 'test-user',
          phoneNumber: '+905551234567',
          isValid: true,
          lastRefresh: now,
          expiresAt: expiresAt,
        );

        expect(sessionInfo.willExpireSoon, isFalse);
      });
    });
  });
}