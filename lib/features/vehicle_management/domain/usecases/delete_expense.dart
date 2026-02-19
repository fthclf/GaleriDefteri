import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class DeleteExpense {
  final VehicleRepository repository;

  DeleteExpense(this.repository);

  Future<Either<Failure, Vehicle>> call(DeleteExpenseParams params) async {
    try {
      // Verify expense exists before deletion
      final expensesResult = await repository.getVehicleExpenses(params.vehicleId);
      
      return await expensesResult.fold(
        (failure) async => Left(failure),
        (expenses) async {
          final expenseExists = expenses.any((expense) => expense.id == params.expenseId);
          
          if (!expenseExists) {
            return Left(ValidationFailure('Masraf bulunamadı'));
          }

          // Delete expense and recalculate vehicle total cost
          return await repository.removeExpense(params.vehicleId, params.expenseId);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}

class DeleteExpenseParams {
  final String expenseId;
  final String vehicleId;

  DeleteExpenseParams({
    required this.expenseId,
    required this.vehicleId,
  });
}