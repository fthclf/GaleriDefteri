import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/analytics_result.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../../../vehicle_management/domain/entities/vehicle.dart';
import '../../../vehicle_management/domain/repositories/vehicle_repository.dart';

/// Firebase implementation of analytics repository
class FirebaseAnalyticsRepository implements AnalyticsRepository {
  final VehicleRepository vehicleRepository;

  FirebaseAnalyticsRepository({
    required this.vehicleRepository,
  });

  @override
  Future<Either<Failure, double>> calculateTotalStockValue() async {
    try {
      // Get all vehicles with status "Stokta"
      final vehiclesResult = await vehicleRepository.getByStatus(VehicleStatus.stokta);
      
      return vehiclesResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          // Calculate total stock value as sum of (purchase price + expenses) for each vehicle
          double totalValue = 0.0;
          
          for (final vehicle in vehicles) {
            // Total cost = purchase price + sum of all expenses
            final vehicleTotalCost = vehicle.alisFiyati + 
                vehicle.masraflar.fold(0.0, (sum, expense) => sum + expense.amount);
            totalValue += vehicleTotalCost;
          }
          
          return Right(totalValue);
        },
      );
    } on ServerException {
      return Left(ServerFailure());
    } on CacheException {
      return Left(CacheFailure());
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, int>> countMonthlySales(int year, int month) async {
    try {
      // Get all sold vehicles
      final vehiclesResult = await vehicleRepository.getByStatus(VehicleStatus.satildi);
      
      return vehiclesResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          // Filter vehicles sold in the specified month
          int salesCount = 0;
          
          for (final vehicle in vehicles) {
            // For sold vehicles, we need to check when they were sold
            // Since we don't have a separate sale date field, we'll use a heuristic
            // In a real implementation, you'd want a separate saleDate field
            
            // For now, we'll assume vehicles marked as sold were sold recently
            // This is a limitation that should be addressed in the vehicle entity
            final saleDate = _estimateSaleDate(vehicle);
            
            if (saleDate.year == year && saleDate.month == month) {
              salesCount++;
            }
          }
          
          return Right(salesCount);
        },
      );
    } on ServerException {
      return Left(ServerFailure());
    } on CacheException {
      return Left(CacheFailure());
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, double>> calculateMonthlyProfit(int year, int month) async {
    try {
      // Get all sold vehicles
      final vehiclesResult = await vehicleRepository.getByStatus(VehicleStatus.satildi);
      
      return vehiclesResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          // Calculate total profit for vehicles sold in the specified month
          double totalProfit = 0.0;
          
          for (final vehicle in vehicles) {
            // Check if vehicle was sold in the specified month
            final saleDate = _estimateSaleDate(vehicle);
            
            if (saleDate.year == year && saleDate.month == month) {
              // Calculate net profit for this vehicle
              if (vehicle.satisFiyati != null) {
                final totalCost = vehicle.alisFiyati + 
                    vehicle.masraflar.fold(0.0, (sum, expense) => sum + expense.amount);
                final netProfit = vehicle.satisFiyati! - totalCost;
                totalProfit += netProfit;
              }
            }
          }
          
          return Right(totalProfit);
        },
      );
    } on ServerException {
      return Left(ServerFailure());
    } on CacheException {
      return Left(CacheFailure());
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, AnalyticsResult>> getMonthlyAnalytics(int year, int month) async {
    try {
      // Get all three analytics values concurrently
      final stockValueFuture = calculateTotalStockValue();
      final salesCountFuture = countMonthlySales(year, month);
      final profitFuture = calculateMonthlyProfit(year, month);

      final results = await Future.wait([
        stockValueFuture,
        salesCountFuture,
        profitFuture,
      ]);

      final stockValueResult = results[0] as Either<Failure, double>;
      final salesCountResult = results[1] as Either<Failure, int>;
      final profitResult = results[2] as Either<Failure, double>;

      // Check if any operation failed
      final stockValueFailure = stockValueResult.fold((failure) => failure, (_) => null);
      if (stockValueFailure != null) return Left(stockValueFailure);

      final salesCountFailure = salesCountResult.fold((failure) => failure, (_) => null);
      if (salesCountFailure != null) return Left(salesCountFailure);

      final profitFailure = profitResult.fold((failure) => failure, (_) => null);
      if (profitFailure != null) return Left(profitFailure);

      // Extract successful values
      final stockValue = stockValueResult.fold((_) => 0.0, (value) => value);
      final salesCount = salesCountResult.fold((_) => 0, (value) => value);
      final profit = profitResult.fold((_) => 0.0, (value) => value);

      return Right(AnalyticsResult(
        totalStockValue: stockValue,
        monthlySalesCount: salesCount,
        monthlyProfit: profit,
        calculationDate: DateTime.now(),
        year: year,
        month: month,
      ));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, AnalyticsComparison>> getMonthlyComparison(int year, int month) async {
    try {
      // Calculate previous month
      final previousMonth = month == 1 ? 12 : month - 1;
      final previousYear = month == 1 ? year - 1 : year;

      // Get analytics for both months
      final currentFuture = getMonthlyAnalytics(year, month);
      final previousFuture = getMonthlyAnalytics(previousYear, previousMonth);

      final results = await Future.wait([currentFuture, previousFuture]);
      
      final currentResult = results[0] as Either<Failure, AnalyticsResult>;
      final previousResult = results[1] as Either<Failure, AnalyticsResult>;

      return currentResult.fold(
        (failure) => Left(failure),
        (current) => previousResult.fold(
          (failure) => Left(failure),
          (previous) => Right(AnalyticsComparison(
            current: current,
            previous: previous,
          )),
        ),
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, AnalyticsResult>> getCurrentMonthAnalytics() async {
    final now = DateTime.now();
    return getMonthlyAnalytics(now.year, now.month);
  }

  @override
  Future<Either<Failure, AnalyticsResult>> getPreviousMonthAnalytics() async {
    final now = DateTime.now();
    final previousMonth = DateTime(now.year, now.month - 1);
    return getMonthlyAnalytics(previousMonth.year, previousMonth.month);
  }

  @override
  Future<Either<Failure, List<AnalyticsResult>>> getAnalyticsRange(
    int startYear, 
    int startMonth, 
    int endYear, 
    int endMonth
  ) async {
    try {
      final results = <AnalyticsResult>[];
      
      // Generate list of months in the range
      var currentYear = startYear;
      var currentMonth = startMonth;
      
      while (currentYear < endYear || (currentYear == endYear && currentMonth <= endMonth)) {
        final analyticsResult = await getMonthlyAnalytics(currentYear, currentMonth);
        
        final analytics = analyticsResult.fold(
          (failure) => throw Exception('Failed to get analytics for $currentMonth/$currentYear'),
          (analytics) => analytics,
        );
        
        results.add(analytics);
        
        // Move to next month
        currentMonth++;
        if (currentMonth > 12) {
          currentMonth = 1;
          currentYear++;
        }
      }
      
      return Right(results);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Stream<Either<Failure, AnalyticsResult>> watchCurrentMonthAnalytics() async* {
    // For now, we'll implement a simple polling mechanism
    // In a real implementation, you'd want to use Firestore streams
    while (true) {
      final result = await getCurrentMonthAnalytics();
      yield result;
      
      // Wait 30 seconds before next update
      await Future.delayed(const Duration(seconds: 30));
    }
  }

  @override
  Future<Either<Failure, bool>> validateAnalyticsAccuracy() async {
    try {
      // Perform validation checks on analytics calculations
      final currentAnalytics = await getCurrentMonthAnalytics();
      
      return currentAnalytics.fold(
        (failure) => Left(failure),
        (analytics) {
          // Basic validation: ensure values are reasonable
          final isValid = analytics.totalStockValue >= 0 &&
                          analytics.monthlySalesCount >= 0;
          
          return Right(isValid);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Estimates sale date for a sold vehicle
  /// This is a temporary solution - in a real implementation, 
  /// the Vehicle entity should have a separate saleDate field
  DateTime _estimateSaleDate(Vehicle vehicle) {
    // For now, we'll use the current date as an approximation
    // This is a limitation that should be addressed by adding a saleDate field
    // to the Vehicle entity when the status is changed to "satildi"
    return DateTime.now();
  }
}