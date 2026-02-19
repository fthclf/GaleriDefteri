import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dartz/dartz.dart';
import '../errors/failures.dart';
import '../local_storage/local_storage_service.dart';
import '../network/network_info.dart';
import '../services/cache_service.dart';
import '../../features/vehicle_management/domain/repositories/vehicle_repository.dart';
import '../../features/customer_management/domain/repositories/customer_repository.dart';
import '../../features/customer_management/domain/repositories/meeting_repository.dart';
import '../../features/vehicle_management/domain/entities/vehicle.dart';
import '../../features/customer_management/domain/entities/customer.dart';

class SyncManager {
  final VehicleRepository _firebaseVehicleRepository;
  final CustomerRepository _firebaseCustomerRepository;
  final MeetingRepository _firebaseMeetingRepository;
  final VehicleRepository _localVehicleRepository;
  final CustomerRepository _localCustomerRepository;
  final MeetingRepository _localMeetingRepository;
  final NetworkInfo _networkInfo;
  final Connectivity _connectivity;

  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  Timer? _syncTimer;
  Timer? _conflictResolutionTimer;
  bool _isSyncing = false;
  bool _isOnline = false;
  
  // Performance optimization: batch sync operations
  final List<Map<String, dynamic>> _pendingOperations = [];
  static const int _maxBatchSize = 10;
  static const Duration _batchTimeout = Duration(seconds: 30);
  Timer? _batchTimer;

  // Sync status tracking
  final StreamController<SyncStatus> _syncStatusController = 
      StreamController<SyncStatus>.broadcast();
  
  Stream<SyncStatus> get syncStatusStream => _syncStatusController.stream;

  SyncManager({
    required VehicleRepository firebaseVehicleRepository,
    required CustomerRepository firebaseCustomerRepository,
    required MeetingRepository firebaseMeetingRepository,
    required VehicleRepository localVehicleRepository,
    required CustomerRepository localCustomerRepository,
    required MeetingRepository localMeetingRepository,
    required NetworkInfo networkInfo,
    required Connectivity connectivity,
  })  : _firebaseVehicleRepository = firebaseVehicleRepository,
        _firebaseCustomerRepository = firebaseCustomerRepository,
        _firebaseMeetingRepository = firebaseMeetingRepository,
        _localVehicleRepository = localVehicleRepository,
        _localCustomerRepository = localCustomerRepository,
        _localMeetingRepository = localMeetingRepository,
        _networkInfo = networkInfo,
        _connectivity = connectivity;

  /// Initialize sync manager and start listening for connectivity changes
  void initialize() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (ConnectivityResult result) {
        final wasOnline = _isOnline;
        _isOnline = result != ConnectivityResult.none;
        
        if (!wasOnline && _isOnline) {
          // Just came online - sync immediately
          _scheduleSync();
          _emitSyncStatus(SyncStatus.syncing);
        } else if (wasOnline && !_isOnline) {
          // Just went offline
          _emitSyncStatus(SyncStatus.offline);
        }
      },
    );

    // Start periodic sync every 5 minutes when online
    _syncTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (_isOnline) {
        _scheduleSync();
      }
    });

    // Conflict resolution timer - check for conflicts every 30 seconds
    _conflictResolutionTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _resolveConflicts();
    });

    // Initial sync if online
    _checkInitialConnectivity();
  }

  /// Check initial connectivity status
  Future<void> _checkInitialConnectivity() async {
    _isOnline = await _networkInfo.isConnected;
    if (_isOnline) {
      _scheduleSync();
      _emitSyncStatus(SyncStatus.syncing);
    } else {
      _emitSyncStatus(SyncStatus.offline);
    }
  }

  /// Dispose resources
  void dispose() {
    _connectivitySubscription?.cancel();
    _syncTimer?.cancel();
    _conflictResolutionTimer?.cancel();
    _batchTimer?.cancel();
    _syncStatusController.close();
  }

  /// Schedule a sync operation if not already syncing
  void _scheduleSync() {
    if (!_isSyncing && _isOnline) {
      _performSync();
    }
  }

  /// Add operation to batch queue for efficient syncing
  void queueOperation(String operation, String entityType, String entityId, Map<String, dynamic> data) {
    final syncItem = {
      'operation': operation,
      'entityType': entityType,
      'entityId': entityId,
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    
    _pendingOperations.add(syncItem);
    
    // Process batch if it reaches max size
    if (_pendingOperations.length >= _maxBatchSize) {
      _processBatch();
    } else {
      // Start/restart batch timer
      _batchTimer?.cancel();
      _batchTimer = Timer(_batchTimeout, _processBatch);
    }
  }

  /// Process batch of operations
  void _processBatch() {
    if (_pendingOperations.isEmpty || !_isOnline) return;
    
    _batchTimer?.cancel();
    
    // Add to sync queue
    for (final operation in _pendingOperations) {
      LocalStorageService.addToSyncQueue(
        operation['operation'],
        operation['entityType'],
        operation['entityId'],
        operation['data'],
      );
    }
    
    _pendingOperations.clear();
    _scheduleSync();
  }

  /// Force sync operation
  Future<Either<Failure, void>> forceSync() async {
    return await _performSync();
  }

  /// Perform the actual sync operation
  Future<Either<Failure, void>> _performSync() async {
    if (_isSyncing || !_isOnline) {
      return const Right(null);
    }

    try {
      _isSyncing = true;
      _emitSyncStatus(SyncStatus.syncing);

      // Check network connectivity
      if (!await _networkInfo.isConnected) {
        _emitSyncStatus(SyncStatus.offline);
        return Left(NetworkFailure());
      }

      // Process any pending batch operations first
      _processBatch();

      // Process sync queue with retry logic
      final syncQueue = LocalStorageService.getSyncQueue();
      int successCount = 0;
      int failureCount = 0;
      
      for (int i = 0; i < syncQueue.length; i++) {
        final syncItem = syncQueue[i];
        final success = await _processSyncItemWithRetry(syncItem);
        
        if (success) {
          await LocalStorageService.removeSyncQueueItem(i);
          successCount++;
          // Adjust index after removal
          i--;
        } else {
          failureCount++;
          // Continue processing other items even if one fails
        }
      }

      // Sync data from Firebase to local storage with caching
      await _syncFromFirebaseWithCache();

      // Clear expired cache entries
      await CacheService.cleanupExpired();

      if (failureCount == 0) {
        _emitSyncStatus(SyncStatus.synced);
      } else {
        _emitSyncStatus(SyncStatus.partialSync);
      }

      return const Right(null);
    } catch (e) {
      _emitSyncStatus(SyncStatus.error);
      return Left(ServerFailure());
    } finally {
      _isSyncing = false;
    }
  }

  /// Process sync item with retry logic
  Future<bool> _processSyncItemWithRetry(Map syncItem, {int maxRetries = 3}) async {
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      final success = await _processSyncItem(syncItem);
      if (success) return true;
      
      // Wait before retry with exponential backoff
      if (attempt < maxRetries - 1) {
        await Future.delayed(Duration(seconds: (attempt + 1) * 2));
      }
    }
    return false;
  }

  /// Process individual sync queue item
  Future<bool> _processSyncItem(Map syncItem) async {
    try {
      final operation = syncItem['operation'] as String;
      final entityType = syncItem['entityType'] as String;
      final entityId = syncItem['entityId'] as String;
      final data = syncItem['data'] as Map<String, dynamic>;

      switch (entityType) {
        case 'vehicle':
          return await _syncVehicleItem(operation, entityId, data);
        case 'customer':
          return await _syncCustomerItem(operation, entityId, data);
        case 'meeting':
          return await _syncMeetingItem(operation, entityId, data);
        default:
          return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Sync vehicle item to Firebase
  Future<bool> _syncVehicleItem(String operation, String entityId, Map<String, dynamic> data) async {
    try {
      switch (operation) {
        case 'create':
          final vehicle = _mapToVehicle(data);
          final result = await _firebaseVehicleRepository.create(vehicle);
          return result.isRight();
        
        case 'update':
          final vehicle = _mapToVehicle(data);
          final result = await _firebaseVehicleRepository.update(vehicle);
          return result.isRight();
        
        case 'delete':
          final result = await _firebaseVehicleRepository.delete(entityId);
          return result.isRight();
        
        default:
          return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Sync customer item to Firebase
  Future<bool> _syncCustomerItem(String operation, String entityId, Map<String, dynamic> data) async {
    try {
      switch (operation) {
        case 'create':
          final customer = _mapToCustomer(data);
          final result = await _firebaseCustomerRepository.create(customer);
          return result.isRight();
        
        case 'update':
          final customer = _mapToCustomer(data);
          final result = await _firebaseCustomerRepository.update(customer);
          return result.isRight();
        
        case 'delete':
          final result = await _firebaseCustomerRepository.delete(entityId);
          return result.isRight();
        
        default:
          return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Sync meeting item to Firebase
  Future<bool> _syncMeetingItem(String operation, String entityId, Map<String, dynamic> data) async {
    try {
      switch (operation) {
        case 'create':
          final meeting = _mapToMeeting(data);
          final result = await _firebaseMeetingRepository.create(meeting);
          return result.isRight();
        
        case 'update':
          final meeting = _mapToMeeting(data);
          final result = await _firebaseMeetingRepository.update(meeting);
          return result.isRight();
        
        case 'delete':
          final result = await _firebaseMeetingRepository.delete(entityId);
          return result.isRight();
        
        default:
          return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Sync data from Firebase to local storage with caching
  Future<void> _syncFromFirebaseWithCache() async {
    try {
      // Sync vehicles with caching
      if (!CacheService.has(CacheKeys.vehiclesList)) {
        final vehiclesResult = await _firebaseVehicleRepository.getAll();
        vehiclesResult.fold(
          (failure) => null,
          (vehicles) async {
            // Cache the vehicles list
            await CacheService.put(
              CacheKeys.vehiclesList, 
              vehicles.map((v) => _vehicleToMap(v)).toList(),
              ttl: const Duration(minutes: 30),
            );
            
            await _syncVehiclesToLocal(vehicles);
          },
        );
      }

      // Sync customers with caching
      if (!CacheService.has(CacheKeys.customersList)) {
        final customersResult = await _firebaseCustomerRepository.getAll();
        customersResult.fold(
          (failure) => null,
          (customers) async {
            await CacheService.put(
              CacheKeys.customersList,
              customers.map((c) => _customerToMap(c)).toList(),
              ttl: const Duration(minutes: 30),
            );
            
            await _syncCustomersToLocal(customers);
          },
        );
      }

      // Sync meetings with caching
      if (!CacheService.has(CacheKeys.meetingsList)) {
        final meetingsResult = await _firebaseMeetingRepository.getAll();
        meetingsResult.fold(
          (failure) => null,
          (meetings) async {
            await CacheService.put(
              CacheKeys.meetingsList,
              meetings.map((m) => _meetingToMap(m)).toList(),
              ttl: const Duration(minutes: 30),
            );
            
            await _syncMeetingsToLocal(meetings);
          },
        );
      }
    } catch (e) {
      // Log error but don't throw to avoid breaking sync
    }
  }

  /// Sync vehicles to local storage with conflict resolution
  Future<void> _syncVehiclesToLocal(List<Vehicle> vehicles) async {
    for (final vehicle in vehicles) {
      final localResult = await _localVehicleRepository.getById(vehicle.id);
      localResult.fold(
        (failure) => null,
        (localVehicle) async {
          if (localVehicle == null) {
            // Create new local vehicle
            await _localVehicleRepository.create(vehicle);
          } else {
            // Resolve conflict using timestamp priority
            final shouldUpdate = await _shouldUpdateLocal(
              'vehicle',
              vehicle.id,
              _vehicleToMap(vehicle),
              _vehicleToMap(localVehicle),
            );
            
            if (shouldUpdate) {
              await _localVehicleRepository.update(vehicle);
            }
          }
        },
      );
    }
  }

  /// Sync customers to local storage with conflict resolution
  Future<void> _syncCustomersToLocal(List<Customer> customers) async {
    for (final customer in customers) {
      final localResult = await _localCustomerRepository.getById(customer.id);
      localResult.fold(
        (failure) => null,
        (localCustomer) async {
          if (localCustomer == null) {
            await _localCustomerRepository.create(customer);
          } else {
            final shouldUpdate = await _shouldUpdateLocal(
              'customer',
              customer.id,
              _customerToMap(customer),
              _customerToMap(localCustomer),
            );
            
            if (shouldUpdate) {
              await _localCustomerRepository.update(customer);
            }
          }
        },
      );
    }
  }

  /// Sync meetings to local storage with conflict resolution
  Future<void> _syncMeetingsToLocal(List<Meeting> meetings) async {
    for (final meeting in meetings) {
      final localResult = await _localMeetingRepository.getById(meeting.id);
      localResult.fold(
        (failure) => null,
        (localMeeting) async {
          if (localMeeting == null) {
            await _localMeetingRepository.create(meeting);
          } else {
            final shouldUpdate = await _shouldUpdateLocal(
              'meeting',
              meeting.id,
              _meetingToMap(meeting),
              _meetingToMap(localMeeting),
            );
            
            if (shouldUpdate) {
              await _localMeetingRepository.update(meeting);
            }
          }
        },
      );
    }
  }

  /// Determine if local data should be updated based on timestamp priority
  Future<bool> _shouldUpdateLocal(
    String entityType,
    String entityId,
    Map<String, dynamic> remoteData,
    Map<String, dynamic> localData,
  ) async {
    // Get timestamps
    final remoteTimestamp = remoteData['updatedAt'] as int? ?? 0;
    final localTimestamp = localData['updatedAt'] as int? ?? 0;
    
    // Remote data is newer
    if (remoteTimestamp > localTimestamp) {
      return true;
    }
    
    // Local data is newer - queue for upload
    if (localTimestamp > remoteTimestamp) {
      await LocalStorageService.addToSyncQueue(
        'update',
        entityType,
        entityId,
        localData,
      );
      return false;
    }
    
    // Same timestamp - no update needed
    return false;
  }

  /// Resolve conflicts periodically
  Future<void> _resolveConflicts() async {
    if (!_isOnline || _isSyncing) return;
    
    try {
      // Check for conflicting data and resolve using timestamp priority
      final syncQueue = LocalStorageService.getSyncQueue();
      
      // Group operations by entity to detect conflicts
      final Map<String, List<Map>> operationsByEntity = {};
      
      for (final operation in syncQueue) {
        final key = '${operation['entityType']}_${operation['entityId']}';
        operationsByEntity[key] ??= [];
        operationsByEntity[key]!.add(operation);
      }
      
      // Resolve conflicts for entities with multiple operations
      for (final operations in operationsByEntity.values) {
        if (operations.length > 1) {
          // Keep only the most recent operation
          operations.sort((a, b) => (b['timestamp'] as int).compareTo(a['timestamp'] as int));
          
          // Remove older operations from sync queue
          for (int i = 1; i < operations.length; i++) {
            final index = syncQueue.indexOf(operations[i]);
            if (index != -1) {
              await LocalStorageService.removeSyncQueueItem(index);
            }
          }
        }
      }
    } catch (e) {
      // Ignore conflict resolution errors
    }
  }
  // Helper methods to map data to domain entities
  
  Vehicle _mapToVehicle(Map<String, dynamic> data) {
    return Vehicle(
      id: data['id'] as String,
      plaka: data['plaka'] as String,
      marka: data['marka'] as String,
      model: data['model'] as String,
      modelYili: data['modelYili'] as int,
      alisFiyati: (data['alisFiyati'] as num).toDouble(),
      satisFiyati: data['satisFiyati'] != null ? (data['satisFiyati'] as num).toDouble() : null,
      masraflar: (data['masraflar'] as List<dynamic>?)?.map((e) => _mapToExpense(e as Map<String, dynamic>)).toList() ?? [],
      alisTarihi: DateTime.parse(data['alisTarihi'] as String),
      durum: VehicleStatus.values.firstWhere((status) => status.name == data['durum']),
      notlar: data['notlar'] as String?,
      fotograflar: List<String>.from(data['fotograflar'] ?? []),
      galleryId: data['galleryId'] as String,
    );
  }

  Map<String, dynamic> _vehicleToMap(Vehicle vehicle) {
    return {
      'id': vehicle.id,
      'plaka': vehicle.plaka,
      'marka': vehicle.marka,
      'model': vehicle.model,
      'modelYili': vehicle.modelYili,
      'alisFiyati': vehicle.alisFiyati,
      'satisFiyati': vehicle.satisFiyati,
      'masraflar': vehicle.masraflar.map((e) => _expenseToMap(e)).toList(),
      'alisTarihi': vehicle.alisTarihi.toIso8601String(),
      'durum': vehicle.durum.name,
      'notlar': vehicle.notlar,
      'fotograflar': vehicle.fotograflar,
      'galleryId': vehicle.galleryId,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    };
  }

  Expense _mapToExpense(Map<String, dynamic> data) {
    return Expense(
      id: data['id'] as String,
      vehicleId: data['vehicleId'] as String,
      aciklama: data['aciklama'] as String,
      amount: (data['amount'] as num).toDouble(),
      tarih: DateTime.parse(data['tarih'] as String),
      tur: ExpenseType.values.firstWhere((type) => type.name == data['tur']),
    );
  }

  Map<String, dynamic> _expenseToMap(Expense expense) {
    return {
      'id': expense.id,
      'vehicleId': expense.vehicleId,
      'aciklama': expense.aciklama,
      'amount': expense.amount,
      'tarih': expense.tarih.toIso8601String(),
      'tur': expense.tur.name,
    };
  }

  Customer _mapToCustomer(Map<String, dynamic> data) {
    return Customer(
      id: data['id'] as String,
      ad: data['ad'] as String,
      telefon: data['telefon'] as String,
      galleryId: data['galleryId'] as String,
      olusturmaTarihi: DateTime.parse(data['olusturmaTarihi'] as String),
      ilgilenilenAraclar: List<String>.from(data['ilgilenilenAraclar'] ?? []),
    );
  }

  Map<String, dynamic> _customerToMap(Customer customer) {
    return {
      'id': customer.id,
      'ad': customer.ad,
      'telefon': customer.telefon,
      'galleryId': customer.galleryId,
      'olusturmaTarihi': customer.olusturmaTarihi.toIso8601String(),
      'ilgilenilenAraclar': customer.ilgilenilenAraclar,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    };
  }

  Meeting _mapToMeeting(Map<String, dynamic> data) {
    return Meeting(
      id: data['id'] as String,
      customerId: data['customerId'] as String,
      vehicleId: data['vehicleId'] as String,
      gorusmeTarihi: DateTime.parse(data['gorusmeTarihi'] as String),
      notlar: data['notlar'] as String,
      pazarlikBilgisi: data['pazarlikBilgisi'] as String?,
      galleryId: data['galleryId'] as String,
    );
  }

  Map<String, dynamic> _meetingToMap(Meeting meeting) {
    return {
      'id': meeting.id,
      'customerId': meeting.customerId,
      'vehicleId': meeting.vehicleId,
      'gorusmeTarihi': meeting.gorusmeTarihi.toIso8601String(),
      'notlar': meeting.notlar,
      'pazarlikBilgisi': meeting.pazarlikBilgisi,
      'galleryId': meeting.galleryId,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    };
  }

  /// Emit sync status to listeners
  void _emitSyncStatus(SyncStatus status) {
    _syncStatusController.add(status);
  }

  /// Get sync status
  bool get isSyncing => _isSyncing;
  bool get isOnline => _isOnline;

  /// Get pending sync items count
  int get pendingSyncCount => LocalStorageService.getSyncQueue().length + _pendingOperations.length;

  /// Check if device is online
  Future<bool> get isConnected => _networkInfo.isConnected;

  /// Get sync statistics
  Map<String, dynamic> getSyncStats() {
    return {
      'isOnline': _isOnline,
      'isSyncing': _isSyncing,
      'pendingSyncCount': pendingSyncCount,
      'pendingBatchOperations': _pendingOperations.length,
      'cacheStats': CacheService.getStats(),
    };
  }
}

/// Sync status enumeration
enum SyncStatus {
  offline,
  syncing,
  synced,
  partialSync,
  error,
}