import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer.dart';
import '../repositories/meeting_repository.dart';

class GetCustomerVehicleMeetings {
  final MeetingRepository repository;

  GetCustomerVehicleMeetings(this.repository);

  /// Gets all meetings between a specific customer and vehicle, sorted chronologically (newest first)
  Future<Either<Failure, List<Meeting>>> call({
    required String customerId,
    required String vehicleId,
  }) async {
    return await repository.getByCustomerAndVehicle(customerId, vehicleId);
  }
}