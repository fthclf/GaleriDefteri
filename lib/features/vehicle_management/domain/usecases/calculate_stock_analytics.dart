import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

/// Use case for calculating comprehensive stock analytics and profit metrics
class CalculateStockAnalytics {
  final VehicleRepository repository;

  CalculateStockAnalytics(this.repository);

  /// Calculates comprehensive stock analytics
  Future<Either<Failure, StockAnalyticsResult>> call() async {
    try {
      // Get all vehicles
      final vehiclesResult = await repository.getAll();
      
      return vehiclesResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          final analytics = _calculateAnalytics(vehicles);
          return Right(analytics);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Calculates monthly analytics for a specific month
  Future<Either<Failure, MonthlyAnalyticsResult>> callForMonth(int year, int month) async {
    try {
      final soldVehiclesResult = await repository.getSoldInMonth(year, month);
      final monthlyProfitResult = await repository.getMonthlyProfit(year, month);
      final monthlySalesCountResult = await repository.getMonthlySalesCount(year, month);
      
      return soldVehiclesResult.fold(
        (failure) => Left(failure),
        (soldVehicles) {
          return monthlyProfitResult.fold(
            (failure) => Left(failure),
            (totalProfit) {
              return monthlySalesCountResult.fold(
                (failure) => Left(failure),
                (salesCount) {
                  final analytics = _calculateMonthlyAnalytics(
                    soldVehicles, 
                    totalProfit, 
                    salesCount,
                    year,
                    month,
                  );
                  return Right(analytics);
                },
              );
            },
          );
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  StockAnalyticsResult _calculateAnalytics(List<Vehicle> vehicles) {
    final stockVehicles = vehicles.where((v) => v.durum == VehicleStatus.stokta).toList();
    final soldVehicles = vehicles.where((v) => v.durum == VehicleStatus.satildi).toList();
    final reservedVehicles = vehicles.where((v) => v.durum == VehicleStatus.rezerve).toList();

    // Calculate total stock value
    final totalStockValue = stockVehicles.fold<double>(
      0.0,
      (sum, vehicle) => sum + vehicle.toplamMaliyet,
    );

    // Calculate potential profit if all stock sold at current prices
    final potentialProfit = stockVehicles.fold<double>(
      0.0,
      (sum, vehicle) => sum + (vehicle.netKar ?? 0.0),
    );

    // Calculate realized profit from sold vehicles
    final realizedProfit = soldVehicles.fold<double>(
      0.0,
      (sum, vehicle) => sum + (vehicle.netKar ?? 0.0),
    );

    // Stock age analysis
    final stockAgeAnalysis = _analyzeStockAge(stockVehicles);

    // Loss analysis
    final lossAnalysis = _analyzeLosses(soldVehicles);

    return StockAnalyticsResult(
      totalVehicles: vehicles.length,
      stockVehicles: stockVehicles.length,
      soldVehicles: soldVehicles.length,
      reservedVehicles: reservedVehicles.length,
      totalStockValue: totalStockValue,
      potentialProfit: potentialProfit,
      realizedProfit: realizedProfit,
      stockAgeAnalysis: stockAgeAnalysis,
      lossAnalysis: lossAnalysis,
    );
  }

  MonthlyAnalyticsResult _calculateMonthlyAnalytics(
    List<Vehicle> soldVehicles,
    double totalProfit,
    int salesCount,
    int year,
    int month,
  ) {
    final profitableVehicles = soldVehicles.where((v) => (v.netKar ?? 0) > 0).toList();
    final lossVehicles = soldVehicles.where((v) => (v.netKar ?? 0) < 0).toList();
    final breakEvenVehicles = soldVehicles.where((v) => (v.netKar ?? 0) == 0).toList();

    final averageProfit = salesCount > 0 ? totalProfit / salesCount : 0.0;
    final totalLoss = lossVehicles.fold<double>(0.0, (sum, v) => sum + (v.netKar ?? 0).abs());

    return MonthlyAnalyticsResult(
      year: year,
      month: month,
      totalSales: salesCount,
      totalProfit: totalProfit,
      averageProfit: averageProfit,
      profitableVehicles: profitableVehicles.length,
      lossVehicles: lossVehicles.length,
      breakEvenVehicles: breakEvenVehicles.length,
      totalLoss: totalLoss,
      netProfit: totalProfit, // Same as totalProfit since losses are already subtracted
    );
  }

  StockAgeAnalysis _analyzeStockAge(List<Vehicle> stockVehicles) {
    final normal = stockVehicles.where((v) => v.stockAgeWarningLevel == 0).length;
    final warning = stockVehicles.where((v) => v.stockAgeWarningLevel == 1).length;
    final critical = stockVehicles.where((v) => v.stockAgeWarningLevel == 2).length;

    final averageStockAge = stockVehicles.isNotEmpty
        ? stockVehicles.fold<int>(0, (sum, v) => sum + v.stokYasi) / stockVehicles.length
        : 0.0;

    return StockAgeAnalysis(
      normalVehicles: normal,
      warningVehicles: warning,
      criticalVehicles: critical,
      averageStockAge: averageStockAge,
    );
  }

  LossAnalysis _analyzeLosses(List<Vehicle> soldVehicles) {
    final lossVehicles = soldVehicles.where((v) => (v.netKar ?? 0) < 0).toList();
    final totalLoss = lossVehicles.fold<double>(0.0, (sum, v) => sum + (v.netKar ?? 0).abs());
    final averageLoss = lossVehicles.isNotEmpty ? totalLoss / lossVehicles.length : 0.0;

    return LossAnalysis(
      lossVehicleCount: lossVehicles.length,
      totalLoss: totalLoss,
      averageLoss: averageLoss,
    );
  }
}

/// Comprehensive stock analytics result
class StockAnalyticsResult {
  final int totalVehicles;
  final int stockVehicles;
  final int soldVehicles;
  final int reservedVehicles;
  final double totalStockValue;
  final double potentialProfit;
  final double realizedProfit;
  final StockAgeAnalysis stockAgeAnalysis;
  final LossAnalysis lossAnalysis;

  const StockAnalyticsResult({
    required this.totalVehicles,
    required this.stockVehicles,
    required this.soldVehicles,
    required this.reservedVehicles,
    required this.totalStockValue,
    required this.potentialProfit,
    required this.realizedProfit,
    required this.stockAgeAnalysis,
    required this.lossAnalysis,
  });
}

/// Monthly analytics result
class MonthlyAnalyticsResult {
  final int year;
  final int month;
  final int totalSales;
  final double totalProfit;
  final double averageProfit;
  final int profitableVehicles;
  final int lossVehicles;
  final int breakEvenVehicles;
  final double totalLoss;
  final double netProfit;

  const MonthlyAnalyticsResult({
    required this.year,
    required this.month,
    required this.totalSales,
    required this.totalProfit,
    required this.averageProfit,
    required this.profitableVehicles,
    required this.lossVehicles,
    required this.breakEvenVehicles,
    required this.totalLoss,
    required this.netProfit,
  });

  /// Returns formatted month display in Turkish
  String get formattedMonth {
    const months = [
      '', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return '${months[month]} $year';
  }
}

/// Stock age analysis breakdown
class StockAgeAnalysis {
  final int normalVehicles;
  final int warningVehicles;
  final int criticalVehicles;
  final double averageStockAge;

  const StockAgeAnalysis({
    required this.normalVehicles,
    required this.warningVehicles,
    required this.criticalVehicles,
    required this.averageStockAge,
  });
}

/// Loss analysis breakdown
class LossAnalysis {
  final int lossVehicleCount;
  final double totalLoss;
  final double averageLoss;

  const LossAnalysis({
    required this.lossVehicleCount,
    required this.totalLoss,
    required this.averageLoss,
  });
}