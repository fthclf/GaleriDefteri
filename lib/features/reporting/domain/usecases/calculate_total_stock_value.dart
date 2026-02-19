import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/analytics_repository.dart';

/// Use case for calculating total stock value
/// Requirements: 6.1 - Calculate total stock value as sum of (purchase price + expenses) for vehicles with status "Stokta"
class CalculateTotalStockValue {
  final AnalyticsRepository repository;

  CalculateTotalStockValue(this.repository);

  /// Calculates the total value of all vehicles currently in stock
  /// Returns the sum of (purchase price + total expenses) for all vehicles with status "Stokta"
  Future<Either<Failure, double>> call() async {
    try {
      return await repository.calculateTotalStockValue();
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Calculates total stock value with detailed breakdown
  Future<Either<Failure, StockValueBreakdown>> callWithBreakdown() async {
    try {
      final result = await repository.calculateTotalStockValue();
      
      return result.fold(
        (failure) => Left(failure),
        (totalValue) => Right(StockValueBreakdown(
          totalStockValue: totalValue,
          calculationDate: DateTime.now(),
        )),
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}

/// Detailed breakdown of stock value calculation
class StockValueBreakdown {
  final double totalStockValue;
  final DateTime calculationDate;

  const StockValueBreakdown({
    required this.totalStockValue,
    required this.calculationDate,
  });

  /// Returns formatted total stock value display
  String get formattedTotalStockValue {
    return '${totalStockValue.toStringAsFixed(2)} TL';
  }

  /// Returns formatted calculation timestamp
  String get formattedCalculationDate {
    return '${calculationDate.day}/${calculationDate.month}/${calculationDate.year} ${calculationDate.hour}:${calculationDate.minute.toString().padLeft(2, '0')}';
  }

  /// Returns true if stock has significant value (> 100,000 TL)
  bool get hasSignificantValue {
    return totalStockValue > 100000;
  }

  /// Returns stock value category for display
  StockValueCategory get valueCategory {
    if (totalStockValue == 0) return StockValueCategory.empty;
    if (totalStockValue < 50000) return StockValueCategory.low;
    if (totalStockValue < 200000) return StockValueCategory.medium;
    if (totalStockValue < 500000) return StockValueCategory.high;
    return StockValueCategory.veryHigh;
  }

  /// Returns category display text in Turkish
  String get categoryDisplayText {
    switch (valueCategory) {
      case StockValueCategory.empty:
        return 'Stok yok';
      case StockValueCategory.low:
        return 'Düşük stok değeri';
      case StockValueCategory.medium:
        return 'Orta stok değeri';
      case StockValueCategory.high:
        return 'Yüksek stok değeri';
      case StockValueCategory.veryHigh:
        return 'Çok yüksek stok değeri';
    }
  }
}

enum StockValueCategory {
  empty,     // 0 TL
  low,       // < 50,000 TL
  medium,    // 50,000 - 200,000 TL
  high,      // 200,000 - 500,000 TL
  veryHigh,  // > 500,000 TL
}