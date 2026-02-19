import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/analytics_repository.dart';

/// Use case for calculating monthly sales count
/// Requirements: 6.2 - Count vehicles with status "Satıldı" and sale date within specified month
class CalculateMonthlySales {
  final AnalyticsRepository repository;

  CalculateMonthlySales(this.repository);

  /// Counts vehicles sold in a specific month
  Future<Either<Failure, int>> call(int year, int month) async {
    try {
      // Validate input parameters
      if (year < 2000 || year > DateTime.now().year + 1) {
        return Left(ValidationFailure('Geçersiz yıl: $year'));
      }
      
      if (month < 1 || month > 12) {
        return Left(ValidationFailure('Geçersiz ay: $month'));
      }

      return await repository.countMonthlySales(year, month);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Counts vehicles sold in current month
  Future<Either<Failure, int>> callForCurrentMonth() async {
    final now = DateTime.now();
    return call(now.year, now.month);
  }

  /// Counts vehicles sold in previous month
  Future<Either<Failure, int>> callForPreviousMonth() async {
    final now = DateTime.now();
    final previousMonth = DateTime(now.year, now.month - 1);
    return call(previousMonth.year, previousMonth.month);
  }

  /// Gets monthly sales with detailed breakdown
  Future<Either<Failure, MonthlySalesBreakdown>> callWithBreakdown(int year, int month) async {
    try {
      final result = await call(year, month);
      
      return result.fold(
        (failure) => Left(failure),
        (salesCount) => Right(MonthlySalesBreakdown(
          year: year,
          month: month,
          salesCount: salesCount,
          calculationDate: DateTime.now(),
        )),
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}

/// Detailed breakdown of monthly sales calculation
class MonthlySalesBreakdown {
  final int year;
  final int month;
  final int salesCount;
  final DateTime calculationDate;

  const MonthlySalesBreakdown({
    required this.year,
    required this.month,
    required this.salesCount,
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

  /// Returns formatted sales count display
  String get formattedSalesCount {
    if (salesCount == 0) {
      return 'Satış yok';
    } else if (salesCount == 1) {
      return '1 araç satıldı';
    } else {
      return '$salesCount araç satıldı';
    }
  }

  /// Returns true if this month has any sales activity
  bool get hasSalesActivity {
    return salesCount > 0;
  }

  /// Returns sales performance category
  SalesPerformanceCategory get performanceCategory {
    if (salesCount == 0) return SalesPerformanceCategory.none;
    if (salesCount <= 2) return SalesPerformanceCategory.low;
    if (salesCount <= 5) return SalesPerformanceCategory.medium;
    if (salesCount <= 10) return SalesPerformanceCategory.high;
    return SalesPerformanceCategory.excellent;
  }

  /// Returns performance category display text in Turkish
  String get performanceCategoryText {
    switch (performanceCategory) {
      case SalesPerformanceCategory.none:
        return 'Satış yok';
      case SalesPerformanceCategory.low:
        return 'Düşük satış';
      case SalesPerformanceCategory.medium:
        return 'Orta satış';
      case SalesPerformanceCategory.high:
        return 'İyi satış';
      case SalesPerformanceCategory.excellent:
        return 'Mükemmel satış';
    }
  }

  /// Returns estimated daily sales rate
  double get dailySalesRate {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    return salesCount / daysInMonth;
  }

  /// Returns formatted daily sales rate display
  String get formattedDailySalesRate {
    return '${dailySalesRate.toStringAsFixed(2)} araç/gün';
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
}

enum SalesPerformanceCategory {
  none,      // 0 sales
  low,       // 1-2 sales
  medium,    // 3-5 sales
  high,      // 6-10 sales
  excellent, // 11+ sales
}