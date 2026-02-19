import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/repositories/base_repository.dart';
import '../entities/vehicle.dart';

/// Repository interface for vehicle data operations
abstract class VehicleRepository extends BaseRepository<Vehicle, String> {
  /// Retrieves vehicles filtered by status
  Future<Either<Failure, List<Vehicle>>> getByStatus(VehicleStatus status);

  /// Retrieves vehicles older than specified days (for stock age filtering)
  Future<Either<Failure, List<Vehicle>>> getOlderThan(int days);

  /// Retrieves vehicles by stock age ranges (30, 60, 90 days)
  Future<Either<Failure, List<Vehicle>>> getByStockAgeRange(int minDays, int maxDays);

  /// Searches vehicles by plaka, marka, or model
  Future<Either<Failure, List<Vehicle>>> search(String query);

  /// Retrieves vehicles sorted by purchase date (newest first)
  Future<Either<Failure, List<Vehicle>>> getSortedByPurchaseDate();

  /// Adds an expense to a vehicle
  Future<Either<Failure, Vehicle>> addExpense(String vehicleId, Expense expense);

  /// Updates an expense for a vehicle
  Future<Either<Failure, Vehicle>> updateExpense(String vehicleId, Expense expense);

  /// Removes an expense from a vehicle
  Future<Either<Failure, Vehicle>> removeExpense(String vehicleId, String expenseId);

  /// Gets all expenses for a specific vehicle
  Future<Either<Failure, List<Expense>>> getVehicleExpenses(String vehicleId);

  /// Calculates total stock value for all vehicles in stock
  Future<Either<Failure, double>> getTotalStockValue();

  /// Gets vehicles sold in a specific month/year
  Future<Either<Failure, List<Vehicle>>> getSoldInMonth(int year, int month);

  /// Calculates total profit for vehicles sold in a specific month
  Future<Either<Failure, double>> getMonthlyProfit(int year, int month);

  /// Counts vehicles sold in a specific month
  Future<Either<Failure, int>> getMonthlySalesCount(int year, int month);

  /// Validates vehicle status transition
  Future<Either<Failure, bool>> canTransitionStatus(String vehicleId, VehicleStatus newStatus);

  /// Updates vehicle status with validation
  Future<Either<Failure, Vehicle>> updateStatus(String vehicleId, VehicleStatus newStatus, {double? satisFiyati});

  /// Watches vehicles filtered by status
  Stream<Either<Failure, List<Vehicle>>> watchByStatus(VehicleStatus status);

  /// Watches vehicles with stock age warnings
  Stream<Either<Failure, List<Vehicle>>> watchStockAgeWarnings();
}