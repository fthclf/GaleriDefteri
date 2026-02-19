import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class UpdateExpense {
  final VehicleRepository repository;

  UpdateExpense(this.repository);

  Future<Either<Failure, Vehicle>> call(UpdateExpenseParams params) async {
    try {
      // Get existing expenses to find the one to update
      final expensesResult = await repository.getVehicleExpenses(params.vehicleId);
      
      return await expensesResult.fold(
        (failure) async => Left(failure),
        (expenses) async {
          final existingExpense = expenses.firstWhere(
            (expense) => expense.id == params.expenseId,
            orElse: () => throw ArgumentError('Masraf bulunamadı'),
          );

          // Create updated expense
          final updatedExpense = existingExpense.copyWith(
            aciklama: params.aciklama ?? existingExpense.aciklama,
            amount: params.amount ?? existingExpense.amount,
            tur: params.tur ?? existingExpense.tur,
          );

          // Validate updated expense
          Expense.validateRequired(
            vehicleId: updatedExpense.vehicleId,
            aciklama: updatedExpense.aciklama,
            amount: updatedExpense.amount,
          );

          return await repository.updateExpense(params.vehicleId, updatedExpense);
        },
      );
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}

class UpdateExpenseParams {
  final String expenseId;
  final String vehicleId;
  final String? aciklama;
  final double? amount;
  final ExpenseType? tur;

  UpdateExpenseParams({
    required this.expenseId,
    required this.vehicleId,
    this.aciklama,
    this.amount,
    this.tur,
  });
}