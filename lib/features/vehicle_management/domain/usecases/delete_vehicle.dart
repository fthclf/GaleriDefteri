import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/vehicle_repository.dart';

class DeleteVehicle {
  final VehicleRepository repository;

  DeleteVehicle(this.repository);

  Future<Either<Failure, void>> call(DeleteVehicleParams params) async {
    try {
      // Check if vehicle exists
      final existsResult = await repository.exists(params.vehicleId);
      
      return await existsResult.fold(
        (failure) async => Left(failure),
        (exists) async {
          if (!exists) {
            return Left(ValidationFailure('Araç bulunamadı'));
          }

          // Delete vehicle and all associated expenses
          return await repository.delete(params.vehicleId);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}

class DeleteVehicleParams {
  final String vehicleId;

  DeleteVehicleParams({
    required this.vehicleId,
  });
}