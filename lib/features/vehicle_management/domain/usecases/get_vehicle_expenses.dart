import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class GetVehicleExpenses {
  final VehicleRepository repository;

  GetVehicleExpenses(this.repository);

  Future<Either<Failure, List<Expense>>> call(GetVehicleExpensesParams params) async {
    try {
      return await repository.getVehicleExpenses(params.vehicleId);
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}

class GetVehicleExpensesParams {
  final String vehicleId;

  GetVehicleExpensesParams({
    required this.vehicleId,
  });
}