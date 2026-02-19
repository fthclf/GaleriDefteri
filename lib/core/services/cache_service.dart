import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class CacheService {
  static const String _cacheBoxName = 'app_cache';
  static const Duration _defaultTtl = Duration(hours: 1);
  static const int _maxCacheSize = 100; // Maximum number of cached items
  
  static Box<Map>? _cacheBox;

  static Future<void> init() async {
    _cacheBox = await Hive.openBox<Map>(_cacheBoxName);
  }

  static Box<Map> get cacheBox {
    if (_cacheBox == null || !_cacheBox!.isOpen) {
      throw Exception('Cache box is not initialized');
    }
    return _cacheBox!;
  }

  /// Store data in cache with TTL
  static Future<void> put(
    String key, 
    dynamic data, {
    Duration? ttl,
  }) async {
    final expiryTime = DateTime.now().add(ttl ?? _defaultTtl);
    
    final cacheItem = {
      'data': data,
      'expiryTime': expiryTime.millisecondsSinceEpoch,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    };

    await cacheBox.put(key, cacheItem);
    
    // Clean up old entries if cache is getting too large
    if (cacheBox.length > _maxCacheSize) {
      await _cleanupOldEntries();
    }
  }

  /// Get data from cache
  static T? get<T>(String key) {
    final cacheItem = cacheBox.get(key);
    if (cacheItem == null) return null;

    final expiryTime = cacheItem['expiryTime'] as int;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Check if expired
    if (now > expiryTime) {
      cacheBox.delete(key);
      return null;
    }

    return cacheItem['data'] as T?;
  }

  /// Check if key exists and is not expired
  static bool has(String key) {
    final cacheItem = cacheBox.get(key);
    if (cacheItem == null) return false;

    final expiryTime = cacheItem['expiryTime'] as int;
    final now = DateTime.now().millisecondsSinceEpoch;

    if (now > expiryTime) {
      cacheBox.delete(key);
      return false;
    }

    return true;
  }

  /// Remove specific key from cache
  static Future<void> remove(String key) async {
    await cacheBox.delete(key);
  }

  /// Clear all cache
  static Future<void> clear() async {
    await cacheBox.clear();
  }

  /// Clean up expired entries
  static Future<void> cleanupExpired() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final keysToDelete = <String>[];

    for (final key in cacheBox.keys) {
      final cacheItem = cacheBox.get(key);
      if (cacheItem != null) {
        final expiryTime = cacheItem['expiryTime'] as int;
        if (now > expiryTime) {
          keysToDelete.add(key.toString());
        }
      }
    }

    for (final key in keysToDelete) {
      await cacheBox.delete(key);
    }
  }

  /// Clean up oldest entries to maintain cache size limit
  static Future<void> _cleanupOldEntries() async {
    if (cacheBox.length <= _maxCacheSize) return;

    // Get all entries with their creation times
    final entries = <MapEntry<String, int>>[];
    
    for (final key in cacheBox.keys) {
      final cacheItem = cacheBox.get(key);
      if (cacheItem != null) {
        final createdAt = cacheItem['createdAt'] as int;
        entries.add(MapEntry(key.toString(), createdAt));
      }
    }

    // Sort by creation time (oldest first)
    entries.sort((a, b) => a.value.compareTo(b.value));

    // Remove oldest entries to get back to max size
    final entriesToRemove = cacheBox.length - _maxCacheSize;
    for (int i = 0; i < entriesToRemove && i < entries.length; i++) {
      await cacheBox.delete(entries[i].key);
    }
  }

  /// Get cache statistics
  static Map<String, dynamic> getStats() {
    final now = DateTime.now().millisecondsSinceEpoch;
    int validEntries = 0;
    int expiredEntries = 0;
    int totalSize = 0;

    for (final key in cacheBox.keys) {
      final cacheItem = cacheBox.get(key);
      if (cacheItem != null) {
        final expiryTime = cacheItem['expiryTime'] as int;
        if (now > expiryTime) {
          expiredEntries++;
        } else {
          validEntries++;
        }
        
        // Estimate size (rough calculation)
        final dataStr = jsonEncode(cacheItem['data']);
        totalSize += dataStr.length;
      }
    }

    return {
      'totalEntries': cacheBox.length,
      'validEntries': validEntries,
      'expiredEntries': expiredEntries,
      'estimatedSizeBytes': totalSize,
      'estimatedSizeKB': (totalSize / 1024).toStringAsFixed(2),
    };
  }

  /// Cache keys for common data types
  static const String vehiclesList = 'vehicles_list';
  static const String customersList = 'customers_list';
  static const String meetingsList = 'meetings_list';
  static const String dashboardMetrics = 'dashboard_metrics';
  static const String monthlyReports = 'monthly_reports';
  
  static String vehicleDetail(String vehicleId) => 'vehicle_detail_$vehicleId';
  static String customerDetail(String customerId) => 'customer_detail_$customerId';
  static String vehicleExpenses(String vehicleId) => 'vehicle_expenses_$vehicleId';
  static String customerMeetings(String customerId) => 'customer_meetings_$customerId';
  static String searchResults(String query) => 'search_results_${query.hashCode}';
}

/// Cache keys for common data types
class CacheKeys {
  static const String vehiclesList = 'vehicles_list';
  static const String customersList = 'customers_list';
  static const String meetingsList = 'meetings_list';
  static const String dashboardMetrics = 'dashboard_metrics';
  static const String monthlyReports = 'monthly_reports';
  
  static String vehicleDetail(String vehicleId) => 'vehicle_detail_$vehicleId';
  static String customerDetail(String customerId) => 'customer_detail_$customerId';
  static String vehicleExpenses(String vehicleId) => 'vehicle_expenses_$vehicleId';
  static String customerMeetings(String customerId) => 'customer_meetings_$customerId';
  static String searchResults(String query) => 'search_results_${query.hashCode}';
}