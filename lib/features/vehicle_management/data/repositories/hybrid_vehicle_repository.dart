import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';

/// Hybrid repository that uses local storage for offline access and Firebase for online sync
class HybridVehicleRepository implements VehicleRepository {
  final VehicleRepository _localRepository;
  final VehicleRepository _firebaseRepository;
  final NetworkInfo _networkInfo;

  HybridVehicleRepository({
    required VehicleRepository localRepository,
    required VehicleRepository firebaseRepository,
    required NetworkInfo networkInfo,
  })  : _localRepository = localRepository,
        _firebaseRepository = firebaseRepository,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<Vehicle>>> getAll() async {
    // Always return from local storage for immediate response
    final localResult = await _localRepository.getAll();
    
    // If online, try to sync in background
    if (await _networkInfo.isConnected) {
      _syncInBackground();
    }
    
    return localResult;
  }

  @override
  Future<Either<Failure, Vehicle?>> getById(String id) async {
    // Always return from local storage for immediate response
    final localResult = await _localRepository.getById(id);
    
    // If online, try to sync in background
    if (await _networkInfo.isConnected) {
      _syncInBackground();
    }
    
    return localResult;
  }

  @override
  Future<Either<Failure, Vehicle>> create(Vehicle vehicle) async {
    // Always save to local storage first for immediate response
    final localResult = await _localRepository.create(vehicle);
    
    // If online, try to sync to Firebase
    if (await _networkInfo.isConnected) {
      final firebaseResult = await _firebaseRepository.create(vehicle);
      // If Firebase sync fails, the sync manager will retry later
      firebaseResult.fold(
        (failure) => null, // Ignore Firebase failures for now
        (vehicle) => null,
      );
    }
    
    return localResult;
  }

  @override
  Future<Either<Failure, Vehicle>> update(Vehicle vehicle) async {
    // Always save to local storage first for immediate response
    final localResult = await _localRepository.update(vehicle);
    
    // If online, try to sync to Firebase
    if (await _networkInfo.isConnected) {
      final firebaseResult = await _firebaseRepository.update(vehicle);
      // If Firebase sync fails, the sync manager will retry later
      firebaseResult.fold(
        (failure) => null, // Ignore Firebase failures for now
        (vehicle) => null,
      );
    }
    
    return localResult;
  }

  @override
  Future<Either<Failure, void>> delete(String id) async {
    // Always delete from local storage first for immediate response
    final localResult = await _localRepository.delete(id);
    
    // If online, try to sync to Firebase
    if (await _networkInfo.isConnected) {
      final firebaseResult = await _firebaseRepository.delete(id);
      // If Firebase sync fails, the sync manager will retry later
      firebaseResult.fold(
        (failure) => null, // Ignore Firebase failures for now
        (result) => null,
      );
    }
    
    return localResult;
  }

  @override
  Stream<Either<Failure, List<Vehicle>>> watchAll() {
    // Always watch local storage for real-time updates
    return _localRepository.watchAll();
  }

  @override
  Stream<Either<Failure, Vehicle?>> watchById(String id) {
    // Always watch local storage for real-time updates
    return _localRepository.watchById(id);
  }

  @override
  Future<Either<Failure, bool>> exists(String id) async {
    return await _localRepository.exists(id);
  }

  @override
  Future<Either<Failure, int>> count() async {
    return await _localRepository.count();
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getByStatus(VehicleStatus status) async {
    final localResult = await _localRepository.getByStatus(status);
    
    if (await _networkInfo.isConnected) {
      _syncInBackground();
    }
    
    return localResult;
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getOlderThan(int days) async {
    return await _localRepository.getOlderThan(days);
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getByStockAgeRange(int minDays, int maxDays) async {
    return await _localRepository.getByStockAgeRange(minDays, maxDays);
  }

  @override
  Future<Either<Failure, List<Vehicle>>> search(String query) async {
    return await _localRepository.search(query);
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getSortedByPurchaseDate() async {
    final localResult = await _localRepository.getSortedByPurchaseDate();
    
    if (await _networkInfo.isConnected) {
      _syncInBackground();
    }
    
    return localResult;
  }

  @override
  Future<Either<Failure, Vehicle>> addExpense(String vehicleId, Expense expense) async {
    final localResult = await _localRepository.addExpense(vehicleId, expense);
    
    if (await _networkInfo.isConnected) {
      _firebaseRepository.addExpense(vehicleId, expense);
    }
    
    return localResult;
  }

  @override
  Future<Either<Failure, Vehicle>> updateExpense(String vehicleId, Expense expense) async {
    final localResult = await _localRepository.updateExpense(vehicleId, expense);
    
    if (await _networkInfo.isConnected) {
      _firebaseRepository.updateExpense(vehicleId, expense);
    }
    
    return localResult;
  }

  @override
  Future<Either<Failure, Vehicle>> removeExpense(String vehicleId, String expenseId) async {
    final localResult = await _localRepository.removeExpense(vehicleId, expenseId);
    
    if (await _networkInfo.isConnected) {
      _firebaseRepository.removeExpense(vehicleId, expenseId);
    }
    
    return localResult;
  }

  @override
  Future<Either<Failure, List<Expense>>> getVehicleExpenses(String vehicleId) async {
    return await _localRepository.getVehicleExpenses(vehicleId);
  }

  @override
  Future<Either<Failure, double>> getTotalStockValue() async {
    return await _localRepository.getTotalStockValue();
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getSoldInMonth(int year, int month) async {
    return await _localRepository.getSoldInMonth(year, month);
  }

  @override
  Future<Either<Failure, double>> getMonthlyProfit(int year, int month) async {
    return await _localRepository.getMonthlyProfit(year, month);
  }

  @override
  Future<Either<Failure, int>> getMonthlySalesCount(int year, int month) async {
    return await _localRepository.getMonthlySalesCount(year, month);
  }

  @override
  Future<Either<Failure, bool>> canTransitionStatus(String vehicleId, VehicleStatus newStatus) async {
    return await _localRepository.canTransitionStatus(vehicleId, newStatus);
  }

  @override
  Future<Either<Failure, Vehicle>> updateStatus(String vehicleId, VehicleStatus newStatus, {double? satisFiyati}) async {
    final localResult = await _localRepository.updateStatus(vehicleId, newStatus, satisFiyati: satisFiyati);
    
    if (await _networkInfo.isConnected) {
      _firebaseRepository.updateStatus(vehicleId, newStatus, satisFiyati: satisFiyati);
    }
    
    return localResult;
  }

  @override
  Stream<Either<Failure, List<Vehicle>>> watchByStatus(VehicleStatus status) {
    return _localRepository.watchByStatus(status);
  }

  @override
  Stream<Either<Failure, List<Vehicle>>> watchStockAgeWarnings() {
    return _localRepository.watchStockAgeWarnings();
  }

  /// Sync data in background without blocking the UI
  void _syncInBackground() {
    // This would typically trigger the sync manager
    // For now, we'll just do a simple background sync
    Future.microtask(() async {
      try {
        final firebaseVehicles = await _firebaseRepository.getAll();
        firebaseVehicles.fold(
          (failure) => null,
          (vehicles) async {
            // Update local storage with Firebase data
            for (final vehicle in vehicles) {
              await _localRepository.update(vehicle);
            }
          },
        );
      } catch (e) {
        // Ignore sync errors in background
      }
    });
  }
}