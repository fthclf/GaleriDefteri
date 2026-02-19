import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../errors/exceptions.dart';
import '../local_storage/local_storage_service.dart';
import '../constants/app_strings.dart';
import 'error_handling_service.dart';

/// Backup and recovery service for data integrity
class BackupRecoveryService {
  static const String _backupFileName = 'galeri_pro_backup.json';
  static const String _backupDirectory = 'backups';
  static const Duration _backupInterval = Duration(hours: 6);
  static const int _maxBackupFiles = 10;

  static Timer? _automaticBackupTimer;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Initialize automatic backup service
  static void initializeAutomaticBackup(String galleryId) {
    _automaticBackupTimer?.cancel();
    
    _automaticBackupTimer = Timer.periodic(_backupInterval, (timer) {
      _performAutomaticBackup(galleryId);
    });

    // Perform initial backup
    _performAutomaticBackup(galleryId);
  }

  /// Stop automatic backup service
  static void stopAutomaticBackup() {
    _automaticBackupTimer?.cancel();
    _automaticBackupTimer = null;
  }

  /// Perform automatic backup
  static Future<void> _performAutomaticBackup(String galleryId) async {
    try {
      await createBackup(galleryId, isAutomatic: true);
      if (kDebugMode) {
        debugPrint('Automatic backup completed for gallery: $galleryId');
      }
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Automatic backup failed: $error');
      }
      ErrorHandlingService.handleError(error, context: 'automaticBackup');
    }
  }

  /// Create full backup of gallery data
  static Future<String> createBackup(
    String galleryId, {
    bool isAutomatic = false,
    bool includePhotos = false,
  }) async {
    try {
      final backupData = await _collectBackupData(galleryId, includePhotos);
      final backupPath = await _saveBackupToFile(backupData, galleryId, isAutomatic);
      
      // Also save to local storage for quick recovery
      await _saveBackupToLocalStorage(backupData, galleryId);
      
      // Clean up old backup files
      await _cleanupOldBackups();
      
      return backupPath;
    } catch (error) {
      ErrorHandlingService.handleError(error, context: 'createBackup');
      throw ServerException();
    }
  }

  /// Collect all gallery data for backup
  static Future<Map<String, dynamic>> _collectBackupData(
    String galleryId,
    bool includePhotos,
  ) async {
    final backupData = <String, dynamic>{
      'version': '1.0',
      'timestamp': DateTime.now().toIso8601String(),
      'galleryId': galleryId,
      'includePhotos': includePhotos,
      'data': <String, dynamic>{},
    };

    // Collect vehicles
    final vehiclesQuery = await _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection('vehicles')
        .get();
    
    backupData['data']['vehicles'] = vehiclesQuery.docs
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList();

    // Collect customers
    final customersQuery = await _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection('customers')
        .get();
    
    backupData['data']['customers'] = customersQuery.docs
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList();

    // Collect meetings
    final meetingsQuery = await _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection('meetings')
        .get();
    
    backupData['data']['meetings'] = meetingsQuery.docs
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList();

    // Collect expenses
    final expensesQuery = await _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection('expenses')
        .get();
    
    backupData['data']['expenses'] = expensesQuery.docs
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList();

    // Collect gallery settings
    final settingsQuery = await _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection('settings')
        .get();
    
    backupData['data']['settings'] = settingsQuery.docs
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList();

    // Collect photos metadata if requested
    if (includePhotos) {
      final photosQuery = await _firestore
          .collection('galleries')
          .doc(galleryId)
          .collection('vehicle_photos')
          .get();
      
      backupData['data']['photos'] = photosQuery.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    }

    return backupData;
  }

  /// Save backup data to file
  static Future<String> _saveBackupToFile(
    Map<String, dynamic> backupData,
    String galleryId,
    bool isAutomatic,
  ) async {
    final directory = await getApplicationDocumentsDirectory();
    final backupDir = Directory('${directory.path}/$_backupDirectory');
    
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }

    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final prefix = isAutomatic ? 'auto' : 'manual';
    final fileName = '${prefix}_backup_${galleryId}_$timestamp.json';
    final file = File('${backupDir.path}/$fileName');

    final jsonString = jsonEncode(backupData);
    await file.writeAsString(jsonString);

    return file.path;
  }

  /// Save backup to local storage for quick recovery
  static Future<void> _saveBackupToLocalStorage(
    Map<String, dynamic> backupData,
    String galleryId,
  ) async {
    final key = 'backup_$galleryId';
    await LocalStorageService.saveData(key, backupData);
  }

  /// Clean up old backup files
  static Future<void> _cleanupOldBackups() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/$_backupDirectory');
      
      if (!await backupDir.exists()) return;

      final files = await backupDir.list().toList();
      final backupFiles = files
          .whereType<File>()
          .where((file) => file.path.endsWith('.json'))
          .toList();

      // Sort by modification date (newest first)
      backupFiles.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));

      // Delete old files beyond the limit
      if (backupFiles.length > _maxBackupFiles) {
        for (int i = _maxBackupFiles; i < backupFiles.length; i++) {
          await backupFiles[i].delete();
        }
      }
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Failed to cleanup old backups: $error');
      }
    }
  }

  /// List available backups
  static Future<List<BackupInfo>> listAvailableBackups(String galleryId) async {
    final backups = <BackupInfo>[];

    try {
      // Get file backups
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/$_backupDirectory');
      
      if (await backupDir.exists()) {
        final files = await backupDir.list().toList();
        final backupFiles = files
            .whereType<File>()
            .where((file) => file.path.contains(galleryId) && file.path.endsWith('.json'))
            .toList();

        for (final file in backupFiles) {
          try {
            final content = await file.readAsString();
            final data = jsonDecode(content) as Map<String, dynamic>;
            
            backups.add(BackupInfo(
              id: file.path.split('/').last.replaceAll('.json', ''),
              filePath: file.path,
              timestamp: DateTime.parse(data['timestamp']),
              isAutomatic: file.path.contains('auto_'),
              size: await file.length(),
              galleryId: data['galleryId'],
              version: data['version'],
              includesPhotos: data['includePhotos'] ?? false,
            ));
          } catch (e) {
            // Skip corrupted backup files
            continue;
          }
        }
      }

      // Get local storage backup
      final localBackup = await LocalStorageService.getData('backup_$galleryId');
      if (localBackup != null) {
        backups.add(BackupInfo(
          id: 'local_backup',
          filePath: 'local_storage',
          timestamp: DateTime.parse(localBackup['timestamp']),
          isAutomatic: false,
          size: jsonEncode(localBackup).length,
          galleryId: localBackup['galleryId'],
          version: localBackup['version'],
          includesPhotos: localBackup['includePhotos'] ?? false,
        ));
      }

      // Sort by timestamp (newest first)
      backups.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } catch (error) {
      ErrorHandlingService.handleError(error, context: 'listAvailableBackups');
    }

    return backups;
  }

  /// Restore data from backup
  static Future<void> restoreFromBackup(
    String backupId,
    String galleryId, {
    bool confirmOverwrite = false,
  }) async {
    if (!confirmOverwrite) {
      throw ValidationException('Geri yükleme işlemi onaylanmadı');
    }

    try {
      // Load backup data
      final backupData = await _loadBackupData(backupId, galleryId);
      
      if (backupData == null) {
        throw ValidationException('Yedek dosyası bulunamadı');
      }

      // Validate backup data
      _validateBackupData(backupData);

      // Perform restoration
      await _performRestore(backupData, galleryId);

      if (kDebugMode) {
        debugPrint('Backup restored successfully: $backupId');
      }
    } catch (error) {
      ErrorHandlingService.handleError(error, context: 'restoreFromBackup');
      rethrow;
    }
  }

  /// Load backup data from file or local storage
  static Future<Map<String, dynamic>?> _loadBackupData(
    String backupId,
    String galleryId,
  ) async {
    if (backupId == 'local_backup') {
      return await LocalStorageService.getData('backup_$galleryId');
    }

    // Load from file
    final directory = await getApplicationDocumentsDirectory();
    final backupDir = Directory('${directory.path}/$_backupDirectory');
    final file = File('${backupDir.path}/$backupId.json');

    if (!await file.exists()) {
      return null;
    }

    final content = await file.readAsString();
    return jsonDecode(content) as Map<String, dynamic>;
  }

  /// Validate backup data structure
  static void _validateBackupData(Map<String, dynamic> backupData) {
    if (!backupData.containsKey('version') ||
        !backupData.containsKey('timestamp') ||
        !backupData.containsKey('galleryId') ||
        !backupData.containsKey('data')) {
      throw ValidationException('Geçersiz yedek dosyası formatı');
    }

    final data = backupData['data'] as Map<String, dynamic>;
    if (!data.containsKey('vehicles') ||
        !data.containsKey('customers') ||
        !data.containsKey('meetings')) {
      throw ValidationException('Eksik yedek verisi');
    }
  }

  /// Perform the actual restore operation
  static Future<void> _performRestore(
    Map<String, dynamic> backupData,
    String galleryId,
  ) async {
    final batch = _firestore.batch();
    final data = backupData['data'] as Map<String, dynamic>;

    try {
      // Clear existing data first (optional - could be made configurable)
      await _clearExistingData(galleryId);

      // Restore vehicles
      final vehicles = data['vehicles'] as List<dynamic>;
      for (final vehicle in vehicles) {
        final vehicleData = Map<String, dynamic>.from(vehicle);
        final vehicleId = vehicleData.remove('id');
        
        final vehicleRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('vehicles')
            .doc(vehicleId);
        
        batch.set(vehicleRef, vehicleData);
      }

      // Restore customers
      final customers = data['customers'] as List<dynamic>;
      for (final customer in customers) {
        final customerData = Map<String, dynamic>.from(customer);
        final customerId = customerData.remove('id');
        
        final customerRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('customers')
            .doc(customerId);
        
        batch.set(customerRef, customerData);
      }

      // Restore meetings
      final meetings = data['meetings'] as List<dynamic>;
      for (final meeting in meetings) {
        final meetingData = Map<String, dynamic>.from(meeting);
        final meetingId = meetingData.remove('id');
        
        final meetingRef = _firestore
            .collection('galleries')
            .doc(galleryId)
            .collection('meetings')
            .doc(meetingId);
        
        batch.set(meetingRef, meetingData);
      }

      // Restore expenses if available
      if (data.containsKey('expenses')) {
        final expenses = data['expenses'] as List<dynamic>;
        for (final expense in expenses) {
          final expenseData = Map<String, dynamic>.from(expense);
          final expenseId = expenseData.remove('id');
          
          final expenseRef = _firestore
              .collection('galleries')
              .doc(galleryId)
              .collection('expenses')
              .doc(expenseId);
          
          batch.set(expenseRef, expenseData);
        }
      }

      // Restore settings if available
      if (data.containsKey('settings')) {
        final settings = data['settings'] as List<dynamic>;
        for (final setting in settings) {
          final settingData = Map<String, dynamic>.from(setting);
          final settingId = settingData.remove('id');
          
          final settingRef = _firestore
              .collection('galleries')
              .doc(galleryId)
              .collection('settings')
              .doc(settingId);
          
          batch.set(settingRef, settingData);
        }
      }

      // Commit all changes
      await batch.commit();

      // Update local storage with restored data
      await _updateLocalStorageAfterRestore(data, galleryId);

    } catch (error) {
      throw ServerException();
    }
  }

  /// Clear existing data before restore
  static Future<void> _clearExistingData(String galleryId) async {
    final collections = ['vehicles', 'customers', 'meetings', 'expenses'];
    
    for (final collection in collections) {
      final query = await _firestore
          .collection('galleries')
          .doc(galleryId)
          .collection(collection)
          .get();
      
      final batch = _firestore.batch();
      for (final doc in query.docs) {
        batch.delete(doc.reference);
      }
      
      if (query.docs.isNotEmpty) {
        await batch.commit();
      }
    }
  }

  /// Update local storage after restore
  static Future<void> _updateLocalStorageAfterRestore(
    Map<String, dynamic> data,
    String galleryId,
  ) async {
    // Clear local storage
    await LocalStorageService.clearAll();

    // Restore vehicles to local storage
    final vehicles = data['vehicles'] as List<dynamic>;
    for (final vehicle in vehicles) {
      await LocalStorageService.saveData('vehicle_${vehicle['id']}', vehicle);
    }

    // Restore customers to local storage
    final customers = data['customers'] as List<dynamic>;
    for (final customer in customers) {
      await LocalStorageService.saveData('customer_${customer['id']}', customer);
    }

    // Restore meetings to local storage
    final meetings = data['meetings'] as List<dynamic>;
    for (final meeting in meetings) {
      await LocalStorageService.saveData('meeting_${meeting['id']}', meeting);
    }
  }

  /// Verify backup integrity
  static Future<BackupVerificationResult> verifyBackup(String backupId, String galleryId) async {
    try {
      final backupData = await _loadBackupData(backupId, galleryId);
      
      if (backupData == null) {
        return BackupVerificationResult(
          isValid: false,
          errors: ['Yedek dosyası bulunamadı'],
        );
      }

      final errors = <String>[];
      final warnings = <String>[];

      // Check structure
      try {
        _validateBackupData(backupData);
      } catch (e) {
        errors.add(e.toString());
      }

      // Check data integrity
      final data = backupData['data'] as Map<String, dynamic>?;
      if (data != null) {
        // Check vehicles
        final vehicles = data['vehicles'] as List<dynamic>? ?? [];
        for (int i = 0; i < vehicles.length; i++) {
          final vehicle = vehicles[i];
          if (vehicle['plaka'] == null || vehicle['plaka'].toString().isEmpty) {
            warnings.add('Araç $i: Plaka eksik');
          }
        }

        // Check customers
        final customers = data['customers'] as List<dynamic>? ?? [];
        for (int i = 0; i < customers.length; i++) {
          final customer = customers[i];
          if (customer['ad'] == null || customer['ad'].toString().isEmpty) {
            warnings.add('Müşteri $i: Ad eksik');
          }
        }
      }

      return BackupVerificationResult(
        isValid: errors.isEmpty,
        errors: errors,
        warnings: warnings,
        vehicleCount: (data?['vehicles'] as List?)?.length ?? 0,
        customerCount: (data?['customers'] as List?)?.length ?? 0,
        meetingCount: (data?['meetings'] as List?)?.length ?? 0,
      );
    } catch (error) {
      return BackupVerificationResult(
        isValid: false,
        errors: ['Yedek doğrulama hatası: ${error.toString()}'],
      );
    }
  }

  /// Delete backup file
  static Future<void> deleteBackup(String backupId, String galleryId) async {
    try {
      if (backupId == 'local_backup') {
        await LocalStorageService.removeData('backup_$galleryId');
        return;
      }

      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/$_backupDirectory');
      final file = File('${backupDir.path}/$backupId.json');

      if (await file.exists()) {
        await file.delete();
      }
    } catch (error) {
      ErrorHandlingService.handleError(error, context: 'deleteBackup');
      throw ServerException();
    }
  }

  /// Get backup statistics
  static Future<Map<String, dynamic>> getBackupStatistics(String galleryId) async {
    final backups = await listAvailableBackups(galleryId);
    
    return {
      'totalBackups': backups.length,
      'automaticBackups': backups.where((b) => b.isAutomatic).length,
      'manualBackups': backups.where((b) => !b.isAutomatic).length,
      'totalSize': backups.fold<int>(0, (sum, backup) => sum + backup.size),
      'latestBackup': backups.isNotEmpty ? backups.first.timestamp.toIso8601String() : null,
      'oldestBackup': backups.isNotEmpty ? backups.last.timestamp.toIso8601String() : null,
    };
  }
}

/// Backup information model
class BackupInfo {
  final String id;
  final String filePath;
  final DateTime timestamp;
  final bool isAutomatic;
  final int size;
  final String galleryId;
  final String version;
  final bool includesPhotos;

  BackupInfo({
    required this.id,
    required this.filePath,
    required this.timestamp,
    required this.isAutomatic,
    required this.size,
    required this.galleryId,
    required this.version,
    required this.includesPhotos,
  });

  String get formattedSize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String get typeDescription => isAutomatic ? 'Otomatik' : 'Manuel';
}

/// Backup verification result
class BackupVerificationResult {
  final bool isValid;
  final List<String> errors;
  final List<String> warnings;
  final int vehicleCount;
  final int customerCount;
  final int meetingCount;

  BackupVerificationResult({
    required this.isValid,
    this.errors = const [],
    this.warnings = const [],
    this.vehicleCount = 0,
    this.customerCount = 0,
    this.meetingCount = 0,
  });
}