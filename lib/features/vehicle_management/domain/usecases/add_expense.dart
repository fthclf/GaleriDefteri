import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class AddExpense {
  final VehicleRepository repository;

  AddExpense(this.repository);

  Future<Either<Failure, Vehicle>> call(AddExpenseParams params) async {
    try {
      // Validate expense data
      Expense.validateRequired(
        vehicleId: params.vehicleId,
        aciklama: params.aciklama,
        amount: params.amount,
      );

      // Create expense with current timestamp
      final expense = Expense(
        id: params.expenseId,
        vehicleId: params.vehicleId,
        aciklama: params.aciklama,
        amount: params.amount,
        tarih: DateTime.now(),
        tur: params.tur,
      );

      return await repository.addExpense(params.vehicleId, expense);
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}

class AddExpenseParams {
  final String expenseId;
  final String vehicleId;
  final String aciklama;
  final double amount;
  final ExpenseType tur;

  AddExpenseParams({
    required this.expenseId,
    required this.vehicleId,
    required this.aciklama,
    required this.amount,
    required this.tur,
  });
}