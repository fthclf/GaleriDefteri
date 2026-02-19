import 'package:flutter_test/flutter_test.dart';

import 'dashboard_performance_test.dart' as dashboard_tests;
import 'search_performance_test.dart' as search_tests;
import 'memory_usage_test.dart' as memory_tests;

void main() {
  group('Galeri Pro Performance Test Suite', () {
    group('Dashboard Performance', () {
      dashboard_tests.main();
    });

    group('Search Performance', () {
      search_tests.main();
    });

    group('Memory Usage and Battery Impact', () {
      memory_tests.main();
    });
  });

  // Performance summary
  setUpAll(() {
    print('=== GALERI PRO PERFORMANCE TEST SUITE ===');
    print('Testing Requirements:');
    print('- 10.1: Dashboard loads within 2 seconds on 4G');
    print('- 10.2: Search returns results within 1 second for up to 100 vehicles');
    print('- 10.3: Support concurrent usage by up to 5 users per gallery');
    print('- 10.4: Image compression to maximum 1MB');
    print('- 10.5: Cache frequently accessed data');
    print('==========================================');
  });

  tearDownAll(() {
    print('=== PERFORMANCE TEST RESULTS SUMMARY ===');
    print('All performance tests completed.');
    print('Check individual test outputs for timing details.');
    print('==========================================');
  });
}