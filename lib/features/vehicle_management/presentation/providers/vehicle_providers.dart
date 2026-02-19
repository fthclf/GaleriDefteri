import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';
import '../../data/repositories/firebase_vehicle_repository.dart';
import '../../data/repositories/hybrid_vehicle_repository.dart';
import '../../data/repositories/local_vehicle_repository.dart';
import '../../../../core/providers/core_providers.dart';

// Vehicle repository provider
final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  final networkInfo = ref.watch(networkInfoProvider);
  final galleryId = ref.watch(currentGalleryIdProvider);
  
  if (galleryId == null) {
    throw Exception('Gallery ID not available');
  }
  
  // Create Firebase repository
  final firebaseRepository = FirebaseVehicleRepository(
    firestore: firestore,
    networkInfo: networkInfo,
    galleryId: galleryId,
  );
  
  // Create local repository
  final localRepository = LocalVehicleRepository(galleryId: galleryId);
  
  // Return hybrid repository for offline-first functionality
  return HybridVehicleRepository(
    localRepository: localRepository,
    firebaseRepository: firebaseRepository,
    networkInfo: networkInfo,
  );
});

// Vehicle stream provider
final vehiclesProvider = StreamProvider<List<Vehicle>>((ref) {
  final repository = ref.watch(vehicleRepositoryProvider);
  return repository.watchAll().map((either) => either.fold(
    (failure) => <Vehicle>[],
    (vehicles) => vehicles,
  ));
});

// Vehicle notifier provider
final vehicleNotifierProvider = StateNotifierProvider<VehicleNotifier, AsyncValue<List<Vehicle>>>((ref) {
  final repository = ref.watch(vehicleRepositoryProvider);
  return VehicleNotifier(repository);
});

class VehicleNotifier extends StateNotifier<AsyncValue<List<Vehicle>>> {
  final VehicleRepository _repository;
  
  VehicleNotifier(this._repository) : super(const AsyncValue.data([])) {
    _loadVehicles();
  }
  
  Future<void> _loadVehicles() async {
    state = const AsyncValue.loading();
    final result = await _repository.getAll();
    state = result.fold(
      (failure) => AsyncValue.error(failure, StackTrace.current),
      (vehicles) => AsyncValue.data(vehicles),
    );
  }
  
  Future<void> addVehicle(Vehicle vehicle) async {
    final result = await _repository.create(vehicle);
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (vehicle) => _loadVehicles(),
    );
  }
  
  Future<void> updateVehicle(Vehicle vehicle) async {
    final result = await _repository.update(vehicle);
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (vehicle) => _loadVehicles(),
    );
  }
  
  Future<void> deleteVehicle(String vehicleId) async {
    final result = await _repository.delete(vehicleId);
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (_) => _loadVehicles(),
    );
  }
}