import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/analytics_repository.dart';

/// Use case for calculating monthly profit aggregation
/// Requirements: 6.3 - Sum of net profit for all vehicles sold within specified month
class CalculateMonthlyProfit {
  final AnalyticsRepository repository;

  CalculateMonthlyProfit(this.repository);

  /// Calculates total profit for vehicles sold in a specific month
  Future<Either<Failure, double>> call(int year, int month) async {
    try {
      // Validate input parameters
      if (year < 2000 || year > DateTime.now().year + 1) {
        return Left(ValidationFailure('Geçersiz yıl: $year'));
      }
      
      if (month < 1 || month > 12) {
        return Left(ValidationFailure('Geçersiz ay: $month'));
      }

      return await repository.calculateMonthlyProfit(year, month);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Calculates profit for current month
  Future<Either<Failure, double>> callForCurrentMonth() async {
    final now = DateTime.now();
    return call(now.year, now.month);
  }

  /// Calculates profit for previous month
  Future<Either<Failure, double>> callForPreviousMonth() async {
    final now = DateTime.now();
    final previousMonth = DateTime(now.year, now.month - 1);
    return call(previousMonth.year, previousMonth.month);
  }

  /// Gets monthly profit with detailed breakdown
  Future<Either<Failure, MonthlyProfitBreakdown>> callWithBreakdown(int year, int month) async {
    try {
      final result = await call(year, month);
      
      return result.fold(
        (failure) => Left(failure),
        (profit) => Right(MonthlyProfitBreakdown(
          year: year,
          month: month,
          totalProfit: profit,
          calculationDate: DateTime.now(),
        )),
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}

/// Detailed breakdown of monthly profit calculation
class MonthlyProfitBreakdown {
  final int year;
  final int month;
  final double totalProfit;
  final DateTime calculationDate;

  const MonthlyProfitBreakdown({
    required this.year,
    required this.month,
    required this.totalProfit,
    required this.calculationDate,
  });

  /// Returns month name in Turkish
  String get monthNameTurkish {
    const monthNames = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return monthNames[month - 1];
  }

  /// Returns formatted period display
  String get formattedPeriod {
    return '$monthNameTurkish $year';
  }

  /// Returns formatted profit display
  String get formattedProfit {
    if (totalProfit < 0) {
      return 'Zarar: ${totalProfit.abs().toStringAsFixed(2)} TL';
    } else if (totalProfit > 0) {
      return 'Kar: ${totalProfit.toStringAsFixed(2)} TL';
    } else {
      return 'Başabaş: 0.00 TL';
    }
  }

  /// Returns true if this month was profitable
  bool get isProfitable {
    return totalProfit > 0;
  }

  /// Returns true if this month had losses
  bool get hasLoss {
    return totalProfit < 0;
  }

  /// Returns true if this month broke even
  bool get isBreakEven {
    return totalProfit == 0;
  }

  /// Returns profit performance category
  ProfitPerformanceCategory get performanceCategory {
    if (totalProfit < -10000) return ProfitPerformanceCategory.heavyLoss;
    if (totalProfit < 0) return ProfitPerformanceCategory.loss;
    if (totalProfit == 0) return ProfitPerformanceCategory.breakEven;
    if (totalProfit < 10000) return ProfitPerformanceCategory.lowProfit;
    if (totalProfit < 50000) return ProfitPerformanceCategory.mediumProfit;
    if (totalProfit < 100000) return ProfitPerformanceCategory.highProfit;
    return ProfitPerformanceCategory.excellentProfit;
  }

  /// Returns performance category display text in Turkish
  String get performanceCategoryText {
    switch (performanceCategory) {
      case ProfitPerformanceCategory.heavyLoss:
        return 'Ağır zarar';
      case ProfitPerformanceCategory.loss:
        return 'Zarar';
      case ProfitPerformanceCategory.breakEven:
        return 'Başabaş';
      case ProfitPerformanceCategory.lowProfit:
        return 'Düşük kar';
      case ProfitPerformanceCategory.mediumProfit:
        return 'Orta kar';
      case ProfitPerformanceCategory.highProfit:
        return 'Yüksek kar';
      case ProfitPerformanceCategory.excellentProfit:
        return 'Mükemmel kar';
    }
  }

  /// Returns profit color indicator for UI
  ProfitColorIndicator get colorIndicator {
    if (hasLoss) return ProfitColorIndicator.loss;
    if (isProfitable) return ProfitColorIndicator.profit;
    return ProfitColorIndicator.breakeven;
  }

  /// Returns absolute profit value
  double get absoluteProfit {
    return totalProfit.abs();
  }

  /// Returns true if this is current month
  bool get isCurrentMonth {
    final now = DateTime.now();
    return year == now.year && month == now.month;
  }

  /// Returns true if this is a future month
  bool get isFutureMonth {
    final now = DateTime.now();
    final thisMonth = DateTime(year, month);
    final currentMonth = DateTime(now.year, now.month);
    return thisMonth.isAfter(currentMonth);
  }

  /// Returns profit trend indicator compared to zero
  ProfitTrend get profitTrend {
    if (totalProfit > 0) return ProfitTrend.positive;
    if (totalProfit < 0) return ProfitTrend.negative;
    return ProfitTrend.neutral;
  }
}

enum ProfitPerformanceCategory {
  heavyLoss,      // < -10,000 TL
  loss,           // -10,000 to 0 TL
  breakEven,      // 0 TL
  lowProfit,      // 0 to 10,000 TL
  mediumProfit,   // 10,000 to 50,000 TL
  highProfit,     // 50,000 to 100,000 TL
  excellentProfit, // > 100,000 TL
}

enum ProfitColorIndicator {
  profit,    // Green - positive profit
  loss,      // Red - negative profit (loss)
  breakeven, // Yellow - zero profit
}

enum ProfitTrend {
  positive,  // Upward trend
  negative,  // Downward trend
  neutral,   // No change
}