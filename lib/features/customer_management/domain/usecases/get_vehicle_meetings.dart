import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer.dart';
import '../repositories/meeting_repository.dart';

class GetVehicleMeetings {
  final MeetingRepository repository;

  GetVehicleMeetings(this.repository);

  /// Gets all meetings for a specific vehicle, sorted chronologically (newest first)
  Future<Either<Failure, List<Meeting>>> call(String vehicleId) async {
    return await repository.getByVehicleId(vehicleId);
  }

  /// Gets meeting count for a specific vehicle
  Future<Either<Failure, int>> getCount(String vehicleId) async {
    return await repository.getVehicleMeetingCount(vehicleId);
  }

  /// Watches meetings for a specific vehicle in real-time
  Stream<Either<Failure, List<Meeting>>> watch(String vehicleId) {
    return repository.watchByVehicleId(vehicleId);
  }
}