// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:galeri_pro/core/constants/app_constants.dart';

void main() {
  group('App Constants Tests', () {
    test('should have correct app name', () {
      expect(AppConstants.appName, 'GaleriDefteri');
    });

    test('should have correct OTP configuration', () {
      expect(AppConstants.otpLength, 6);
      expect(AppConstants.maxOtpAttempts, 3);
      expect(AppConstants.otpBlockDurationMinutes, 15);
    });

    test('should have correct stock age thresholds', () {
      expect(AppConstants.stockAgeWarningDays, 60);
      expect(AppConstants.stockAgeCriticalDays, 90);
    });
  });
}
