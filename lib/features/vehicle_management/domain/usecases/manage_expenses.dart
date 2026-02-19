import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class ManageExpenses {
  final VehicleRepository repository;

  ManageExpenses(this.repository);

  /// Get expenses grouped by category for a vehicle
  Future<Either<Failure, Map<ExpenseType, List<Expense>>>> getExpensesByCategory(String vehicleId) async {
    try {
      final expensesResult = await repository.getVehicleExpenses(vehicleId);
      
      return expensesResult.fold(
        (failure) => Left(failure),
        (expenses) {
          final groupedExpenses = <ExpenseType, List<Expense>>{};
          
          for (final expense in expenses) {
            if (!groupedExpenses.containsKey(expense.tur)) {
              groupedExpenses[expense.tur] = [];
            }
            groupedExpenses[expense.tur]!.add(expense);
          }
          
          return Right(groupedExpenses);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Get total expenses by category for a vehicle
  Future<Either<Failure, Map<ExpenseType, double>>> getTotalExpensesByCategory(String vehicleId) async {
    try {
      final expensesByCategoryResult = await getExpensesByCategory(vehicleId);
      
      return expensesByCategoryResult.fold(
        (failure) => Left(failure),
        (expensesByCategory) {
          final totalsByCategory = <ExpenseType, double>{};
          
          for (final entry in expensesByCategory.entries) {
            final total = entry.value.fold<double>(
              0.0,
              (sum, expense) => sum + expense.amount,
            );
            totalsByCategory[entry.key] = total;
          }
          
          return Right(totalsByCategory);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Calculate total expenses for a vehicle
  Future<Either<Failure, double>> getTotalExpenses(String vehicleId) async {
    try {
      final expensesResult = await repository.getVehicleExpenses(vehicleId);
      
      return expensesResult.fold(
        (failure) => Left(failure),
        (expenses) {
          final total = expenses.fold<double>(
            0.0,
            (sum, expense) => sum + expense.amount,
          );
          return Right(total);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Get expense statistics for a vehicle
  Future<Either<Failure, ExpenseStatistics>> getExpenseStatistics(String vehicleId) async {
    try {
      final expensesResult = await repository.getVehicleExpenses(vehicleId);
      
      return expensesResult.fold(
        (failure) => Left(failure),
        (expenses) {
          if (expenses.isEmpty) {
            return Right(ExpenseStatistics.empty());
          }

          final total = expenses.fold<double>(0.0, (sum, e) => sum + e.amount);
          final average = total / expenses.length;
          
          final sortedAmounts = expenses.map((e) => e.amount).toList()..sort();
          final highest = sortedAmounts.last;
          final lowest = sortedAmounts.first;

          // Group by category
          final byCategory = <ExpenseType, double>{};
          for (final expense in expenses) {
            byCategory[expense.tur] = (byCategory[expense.tur] ?? 0.0) + expense.amount;
          }

          return Right(ExpenseStatistics(
            totalAmount: total,
            averageAmount: average,
            highestAmount: highest,
            lowestAmount: lowest,
            expenseCount: expenses.length,
            expensesByCategory: byCategory,
          ));
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}

class ExpenseStatistics {
  final double totalAmount;
  final double averageAmount;
  final double highestAmount;
  final double lowestAmount;
  final int expenseCount;
  final Map<ExpenseType, double> expensesByCategory;

  ExpenseStatistics({
    required this.totalAmount,
    required this.averageAmount,
    required this.highestAmount,
    required this.lowestAmount,
    required this.expenseCount,
    required this.expensesByCategory,
  });

  factory ExpenseStatistics.empty() {
    return ExpenseStatistics(
      totalAmount: 0.0,
      averageAmount: 0.0,
      highestAmount: 0.0,
      lowestAmount: 0.0,
      expenseCount: 0,
      expensesByCategory: {},
    );
  }
}