import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/analytics_result.dart';

/// Repository interface for business analytics operations
abstract class AnalyticsRepository {
  /// Calculates total stock value for all vehicles currently in stock
  /// Requirements: 6.1 - Calculate total stock value as sum of (purchase price + expenses) for vehicles with status "Stokta"
  Future<Either<Failure, double>> calculateTotalStockValue();

  /// Counts vehicles sold in a specific month
  /// Requirements: 6.2 - Count vehicles with status "Satıldı" and sale date within specified month
  Future<Either<Failure, int>> countMonthlySales(int year, int month);

  /// Calculates total profit for vehicles sold in a specific month
  /// Requirements: 6.3 - Sum of net profit for all vehicles sold within specified month
  Future<Either<Failure, double>> calculateMonthlyProfit(int year, int month);

  /// Gets complete analytics for a specific month
  Future<Either<Failure, AnalyticsResult>> getMonthlyAnalytics(int year, int month);

  /// Gets analytics comparison between current and previous month
  Future<Either<Failure, AnalyticsComparison>> getMonthlyComparison(int year, int month);

  /// Gets analytics for current month
  Future<Either<Failure, AnalyticsResult>> getCurrentMonthAnalytics();

  /// Gets analytics for previous month
  Future<Either<Failure, AnalyticsResult>> getPreviousMonthAnalytics();

  /// Gets analytics for a range of months (for trend analysis)
  Future<Either<Failure, List<AnalyticsResult>>> getAnalyticsRange(
    int startYear, 
    int startMonth, 
    int endYear, 
    int endMonth
  );

  /// Watches real-time analytics updates for current month
  Stream<Either<Failure, AnalyticsResult>> watchCurrentMonthAnalytics();

  /// Validates that analytics calculations are accurate
  Future<Either<Failure, bool>> validateAnalyticsAccuracy();
}