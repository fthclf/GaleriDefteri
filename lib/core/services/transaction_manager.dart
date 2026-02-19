import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../errors/exceptions.dart';
import 'error_handling_service.dart';

/// Transaction manager for atomic operations and data integrity
class TransactionManager {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const int _maxTransactionRetries = 3;
  static const Duration _transactionTimeout = Duration(seconds: 30);

  /// Execute atomic transaction with retry logic
  static Future<T> executeTransaction<T>(
    Future<T> Function(Transaction transaction) operation, {
    int maxRetries = _maxTransactionRetries,
    Duration timeout = _transactionTimeout,
    String? operationName,
  }) async {
    return ErrorHandlingService.executeWithRetry(
      () => _firestore.runTransaction<T>(
        operation,
        timeout: timeout,
      ),
      maxRetries: maxRetries,
      shouldRetry: (error) => _shouldRetryTransaction(error),
      onRetry: (attempt, error) {
        if (kDebugMode && operationName != null) {
          debugPrint('Retrying transaction $operationName (attempt $attempt): $error');
        }
      },
    );
  }

  /// Execute batch write operation
  static Future<void> executeBatch(
    void Function(WriteBatch batch) operation, {
    String? operationName,
  }) async {
    final batch = _firestore.batch();
    
    try {
      operation(batch);
      await batch.commit();
      
      if (kDebugMode && operationName != null) {
        debugPrint('Batch operation $operationName completed successfully');
      }
    } catch (error) {
      if (kDebugMode && operationName != null) {
        debugPrint('Batch operation $operationName failed: $error');
      }
      
      ErrorHandlingService.handleError(error, context: operationName);
      rethrow;
    }
  }

  /// Create vehicle with related data atomically
  static Future<void> createVehicleWithRelatedData({
    required Map<String, dynamic> vehicleData,
    required String galleryId,
    List<Map<String, dynamic>>? expenses,
    List<Map<String, dynamic>>? photos,
  }) async {
    await executeTransaction<void>(
      (transaction) async {
        final vehicleRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('vehicles')
            .doc(vehicleData['id']);

        // Validate vehicle data
        _validateVehicleData(vehicleData);

        // Create vehicle document
        transaction.set(vehicleRef, {
          ...vehicleData,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Add expenses if provided
        if (expenses != null && expenses.isNotEmpty) {
          for (final expense in expenses) {
            _validateExpenseData(expense);
            
            final expenseRef = _firestore
                .collection('galleries')
                .doc(galleryId)
                .collection('expenses')
                .doc(expense['id']);

            transaction.set(expenseRef, {
              ...expense,
              'vehicleId': vehicleData['id'],
              'createdAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
        }

        // Add photos if provided
        if (photos != null && photos.isNotEmpty) {
          for (final photo in photos) {
            final photoRef = _firestore
                .collection('galleries')
                .doc(galleryId)
                .collection('vehicle_photos')
                .doc(photo['id']);

            transaction.set(photoRef, {
              ...photo,
              'vehicleId': vehicleData['id'],
              'createdAt': FieldValue.serverTimestamp(),
            });
          }
        }

        // Update gallery statistics
        final galleryRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('settings')
            .doc('statistics');

        transaction.update(galleryRef, {
          'totalVehicles': FieldValue.increment(1),
          'totalStockValue': FieldValue.increment(vehicleData['alisFiyati'] ?? 0),
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      },
      operationName: 'createVehicleWithRelatedData',
    );
  }

  /// Update vehicle status with integrity checks
  static Future<void> updateVehicleStatus({
    required String vehicleId,
    required String galleryId,
    required String newStatus,
    required String oldStatus,
    double? salePrice,
    DateTime? saleDate,
  }) async {
    await executeTransaction<void>(
      (transaction) async {
        final vehicleRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('vehicles')
            .doc(vehicleId);

        // Get current vehicle data
        final vehicleDoc = await transaction.get(vehicleRef);
        if (!vehicleDoc.exists) {
          throw ValidationException('Araç bulunamadı');
        }

        final vehicleData = vehicleDoc.data()!;
        final currentStatus = vehicleData['durum'] as String;

        // Validate status transition
        _validateStatusTransition(currentStatus, newStatus);

        // Prepare update data
        final updateData = <String, dynamic>{
          'durum': newStatus,
          'updatedAt': FieldValue.serverTimestamp(),
        };

        // Add sale-specific data if selling
        if (newStatus == 'satildi') {
          if (salePrice == null || salePrice <= 0) {
            throw ValidationException('Satış fiyatı gerekli');
          }
          
          updateData['satisFiyati'] = salePrice;
          updateData['satisTarihi'] = saleDate ?? DateTime.now();
        }

        // Update vehicle
        transaction.update(vehicleRef, updateData);

        // Update gallery statistics
        final galleryRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('settings')
            .doc('statistics');

        final updateStats = <String, dynamic>{
          'lastUpdated': FieldValue.serverTimestamp(),
        };

        // Update stock counts
        if (oldStatus == 'stokta' && newStatus != 'stokta') {
          updateStats['vehiclesInStock'] = FieldValue.increment(-1);
          updateStats['totalStockValue'] = FieldValue.increment(-(vehicleData['alisFiyati'] ?? 0));
        } else if (oldStatus != 'stokta' && newStatus == 'stokta') {
          updateStats['vehiclesInStock'] = FieldValue.increment(1);
          updateStats['totalStockValue'] = FieldValue.increment(vehicleData['alisFiyati'] ?? 0);
        }

        // Update sold counts
        if (newStatus == 'satildi' && oldStatus != 'satildi') {
          updateStats['vehiclesSold'] = FieldValue.increment(1);
          updateStats['totalSales'] = FieldValue.increment(salePrice ?? 0);
          
          final profit = (salePrice ?? 0) - (vehicleData['toplamMaliyet'] ?? vehicleData['alisFiyati'] ?? 0);
          updateStats['totalProfit'] = FieldValue.increment(profit);
        }

        transaction.set(galleryRef, updateStats, SetOptions(merge: true));
      },
      operationName: 'updateVehicleStatus',
    );
  }

  /// Delete vehicle with all related data atomically
  static Future<void> deleteVehicleWithRelatedData({
    required String vehicleId,
    required String galleryId,
  }) async {
    await executeTransaction<void>(
      (transaction) async {
        final vehicleRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('vehicles')
            .doc(vehicleId);

        // Get vehicle data before deletion
        final vehicleDoc = await transaction.get(vehicleRef);
        if (!vehicleDoc.exists) {
          throw ValidationException('Araç bulunamadı');
        }

        final vehicleData = vehicleDoc.data()!;

        // Delete vehicle
        transaction.delete(vehicleRef);

        // Delete related expenses
        final expensesQuery = await _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('expenses')
            .where('vehicleId', isEqualTo: vehicleId)
            .get();

        for (final expenseDoc in expensesQuery.docs) {
          transaction.delete(expenseDoc.reference);
        }

        // Delete related photos
        final photosQuery = await _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('vehicle_photos')
            .where('vehicleId', isEqualTo: vehicleId)
            .get();

        for (final photoDoc in photosQuery.docs) {
          transaction.delete(photoDoc.reference);
        }

        // Delete related meetings
        final meetingsQuery = await _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('meetings')
            .where('vehicleId', isEqualTo: vehicleId)
            .get();

        for (final meetingDoc in meetingsQuery.docs) {
          transaction.delete(meetingDoc.reference);
        }

        // Update gallery statistics
        final galleryRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('settings')
            .doc('statistics');

        final updateStats = <String, dynamic>{
          'totalVehicles': FieldValue.increment(-1),
          'lastUpdated': FieldValue.serverTimestamp(),
        };

        if (vehicleData['durum'] == 'stokta') {
          updateStats['vehiclesInStock'] = FieldValue.increment(-1);
          updateStats['totalStockValue'] = FieldValue.increment(-(vehicleData['alisFiyati'] ?? 0));
        }

        transaction.update(galleryRef, updateStats);
      },
      operationName: 'deleteVehicleWithRelatedData',
    );
  }

  /// Create customer with validation
  static Future<void> createCustomerWithValidation({
    required Map<String, dynamic> customerData,
    required String galleryId,
  }) async {
    await executeTransaction<void>(
      (transaction) async {
        // Validate customer data
        _validateCustomerData(customerData);

        // Check for duplicate phone number
        final existingCustomerQuery = await _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('customers')
            .where('telefon', isEqualTo: customerData['telefon'])
            .limit(1)
            .get();

        if (existingCustomerQuery.docs.isNotEmpty) {
          throw ValidationException('Bu telefon numarası ile kayıtlı müşteri zaten var');
        }

        final customerRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('customers')
            .doc(customerData['id']);

        transaction.set(customerRef, {
          ...customerData,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Update gallery statistics
        final galleryRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('settings')
            .doc('statistics');

        transaction.update(galleryRef, {
          'totalCustomers': FieldValue.increment(1),
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      },
      operationName: 'createCustomerWithValidation',
    );
  }

  /// Create meeting with relationship validation
  static Future<void> createMeetingWithValidation({
    required Map<String, dynamic> meetingData,
    required String galleryId,
  }) async {
    await executeTransaction<void>(
      (transaction) async {
        // Validate meeting data
        _validateMeetingData(meetingData);

        // Verify customer exists
        final customerRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('customers')
            .doc(meetingData['customerId']);

        final customerDoc = await transaction.get(customerRef);
        if (!customerDoc.exists) {
          throw ValidationException('Müşteri bulunamadı');
        }

        // Verify vehicle exists
        final vehicleRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('vehicles')
            .doc(meetingData['vehicleId']);

        final vehicleDoc = await transaction.get(vehicleRef);
        if (!vehicleDoc.exists) {
          throw ValidationException('Araç bulunamadı');
        }

        // Create meeting
        final meetingRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('meetings')
            .doc(meetingData['id']);

        transaction.set(meetingRef, {
          ...meetingData,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Update customer's interested vehicles
        final customerData = customerDoc.data()!;
        final interestedVehicles = List<String>.from(customerData['ilgilenilenAraclar'] ?? []);
        
        if (!interestedVehicles.contains(meetingData['vehicleId'])) {
          interestedVehicles.add(meetingData['vehicleId']);
          transaction.update(customerRef, {
            'ilgilenilenAraclar': interestedVehicles,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }

        // Update gallery statistics
        final galleryRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('settings')
            .doc('statistics');

        transaction.update(galleryRef, {
          'totalMeetings': FieldValue.increment(1),
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      },
      operationName: 'createMeetingWithValidation',
    );
  }

  /// Validate vehicle data
  static void _validateVehicleData(Map<String, dynamic> data) {
    final requiredFields = ['id', 'plaka', 'marka', 'model', 'modelYili', 'alisFiyati'];
    
    for (final field in requiredFields) {
      if (!data.containsKey(field) || data[field] == null) {
        throw ValidationException('$field alanı gerekli');
      }
    }

    // Validate plaka format
    final plaka = data['plaka'] as String;
    if (ErrorHandlingService.validateField(plaka, FieldValidationType.plaka) != null) {
      throw ValidationException('Geçersiz plaka formatı');
    }

    // Validate price
    final price = data['alisFiyati'];
    if (price is! num || price <= 0) {
      throw ValidationException('Geçersiz alış fiyatı');
    }

    // Validate year
    final year = data['modelYili'];
    if (year is! int || year < 1950 || year > DateTime.now().year + 1) {
      throw ValidationException('Geçersiz model yılı');
    }
  }

  /// Validate expense data
  static void _validateExpenseData(Map<String, dynamic> data) {
    final requiredFields = ['id', 'aciklama', 'amount', 'tur'];
    
    for (final field in requiredFields) {
      if (!data.containsKey(field) || data[field] == null) {
        throw ValidationException('Masraf $field alanı gerekli');
      }
    }

    final amount = data['amount'];
    if (amount is! num || amount <= 0) {
      throw ValidationException('Geçersiz masraf tutarı');
    }
  }

  /// Validate customer data
  static void _validateCustomerData(Map<String, dynamic> data) {
    final requiredFields = ['id', 'ad', 'telefon'];
    
    for (final field in requiredFields) {
      if (!data.containsKey(field) || data[field] == null) {
        throw ValidationException('$field alanı gerekli');
      }
    }

    // Validate phone number
    final telefon = data['telefon'] as String;
    if (ErrorHandlingService.validateField(telefon, FieldValidationType.phoneNumber) != null) {
      throw ValidationException('Geçersiz telefon numarası');
    }

    // Validate name
    final ad = data['ad'] as String;
    if (ErrorHandlingService.validateField(ad, FieldValidationType.name) != null) {
      throw ValidationException('Geçersiz ad formatı');
    }
  }

  /// Validate meeting data
  static void _validateMeetingData(Map<String, dynamic> data) {
    final requiredFields = ['id', 'customerId', 'vehicleId', 'notlar'];
    
    for (final field in requiredFields) {
      if (!data.containsKey(field) || data[field] == null) {
        throw ValidationException('Görüşme $field alanı gerekli');
      }
    }
  }

  /// Validate status transition
  static void _validateStatusTransition(String currentStatus, String newStatus) {
    const validTransitions = {
      'stokta': ['rezerve', 'satildi'],
      'rezerve': ['stokta', 'satildi'],
      'satildi': [], // No transitions from sold
    };

    final allowedTransitions = validTransitions[currentStatus] ?? [];
    if (!allowedTransitions.contains(newStatus)) {
      throw ValidationException('$currentStatus durumundan $newStatus durumuna geçiş yapılamaz');
    }
  }

  /// Determine if transaction should be retried
  static bool _shouldRetryTransaction(dynamic error) {
    // Retry on transaction conflicts
    if (error.toString().contains('aborted') || 
        error.toString().contains('deadline-exceeded') ||
        error.toString().contains('unavailable')) {
      return true;
    }

    // Don't retry validation errors
    if (error is ValidationException) {
      return false;
    }

    return false;
  }

  /// Execute data integrity check
  static Future<Map<String, dynamic>> checkDataIntegrity(String galleryId) async {
    final results = <String, dynamic>{
      'timestamp': DateTime.now().toIso8601String(),
      'galleryId': galleryId,
      'issues': <String>[],
      'statistics': <String, int>{},
    };

    try {
      // Check vehicle data integrity
      final vehicleIssues = await _checkVehicleIntegrity(galleryId);
      results['issues'].addAll(vehicleIssues);

      // Check customer data integrity
      final customerIssues = await _checkCustomerIntegrity(galleryId);
      results['issues'].addAll(customerIssues);

      // Check meeting relationships
      final meetingIssues = await _checkMeetingIntegrity(galleryId);
      results['issues'].addAll(meetingIssues);

      // Update statistics
      results['statistics'] = await _calculateStatistics(galleryId);

    } catch (error) {
      results['error'] = error.toString();
    }

    return results;
  }

  /// Check vehicle data integrity
  static Future<List<String>> _checkVehicleIntegrity(String galleryId) async {
    final issues = <String>[];
    
    final vehiclesQuery = await _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection('vehicles')
        .get();

    for (final vehicleDoc in vehiclesQuery.docs) {
      final data = vehicleDoc.data();
      
      // Check required fields
      if (data['plaka'] == null || data['plaka'].toString().isEmpty) {
        issues.add('Araç ${vehicleDoc.id}: Plaka eksik');
      }
      
      if (data['alisFiyati'] == null || data['alisFiyati'] <= 0) {
        issues.add('Araç ${vehicleDoc.id}: Geçersiz alış fiyatı');
      }
      
      // Check status consistency
      if (data['durum'] == 'satildi' && data['satisFiyati'] == null) {
        issues.add('Araç ${vehicleDoc.id}: Satıldı olarak işaretli ama satış fiyatı yok');
      }
    }

    return issues;
  }

  /// Check customer data integrity
  static Future<List<String>> _checkCustomerIntegrity(String galleryId) async {
    final issues = <String>[];
    
    final customersQuery = await _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection('customers')
        .get();

    final phoneNumbers = <String>[];
    
    for (final customerDoc in customersQuery.docs) {
      final data = customerDoc.data();
      
      // Check required fields
      if (data['ad'] == null || data['ad'].toString().isEmpty) {
        issues.add('Müşteri ${customerDoc.id}: Ad eksik');
      }
      
      if (data['telefon'] == null || data['telefon'].toString().isEmpty) {
        issues.add('Müşteri ${customerDoc.id}: Telefon eksik');
      } else {
        final phone = data['telefon'].toString();
        if (phoneNumbers.contains(phone)) {
          issues.add('Müşteri ${customerDoc.id}: Duplicate telefon numarası: $phone');
        }
        phoneNumbers.add(phone);
      }
    }

    return issues;
  }

  /// Check meeting relationship integrity
  static Future<List<String>> _checkMeetingIntegrity(String galleryId) async {
    final issues = <String>[];
    
    final meetingsQuery = await _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection('meetings')
        .get();

    for (final meetingDoc in meetingsQuery.docs) {
      final data = meetingDoc.data();
      
      // Check customer exists
      if (data['customerId'] != null) {
        final customerDoc = await _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('customers')
            .doc(data['customerId'])
            .get();
            
        if (!customerDoc.exists) {
          issues.add('Görüşme ${meetingDoc.id}: Müşteri bulunamadı (${data['customerId']})');
        }
      }
      
      // Check vehicle exists
      if (data['vehicleId'] != null) {
        final vehicleDoc = await _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('vehicles')
            .doc(data['vehicleId'])
            .get();
            
        if (!vehicleDoc.exists) {
          issues.add('Görüşme ${meetingDoc.id}: Araç bulunamadı (${data['vehicleId']})');
        }
      }
    }

    return issues;
  }

  /// Calculate gallery statistics
  static Future<Map<String, int>> _calculateStatistics(String galleryId) async {
    final stats = <String, int>{};
    
    // Count vehicles
    final vehiclesQuery = await _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection('vehicles')
        .get();
    stats['totalVehicles'] = vehiclesQuery.docs.length;
    
    // Count customers
    final customersQuery = await _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection('customers')
        .get();
    stats['totalCustomers'] = customersQuery.docs.length;
    
    // Count meetings
    final meetingsQuery = await _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection('meetings')
        .get();
    stats['totalMeetings'] = meetingsQuery.docs.length;

    return stats;
  }
}