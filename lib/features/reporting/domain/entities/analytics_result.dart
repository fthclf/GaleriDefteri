import 'package:equatable/equatable.dart';

/// Result object for business analytics calculations
class AnalyticsResult extends Equatable {
  final double totalStockValue;
  final int monthlySalesCount;
  final double monthlyProfit;
  final DateTime calculationDate;
  final int year;
  final int month;

  const AnalyticsResult({
    required this.totalStockValue,
    required this.monthlySalesCount,
    required this.monthlyProfit,
    required this.calculationDate,
    required this.year,
    required this.month,
  });

  /// Returns formatted total stock value display
  String get formattedTotalStockValue {
    return '${totalStockValue.toStringAsFixed(2)} TL';
  }

  /// Returns formatted monthly profit display
  String get formattedMonthlyProfit {
    if (monthlyProfit < 0) {
      return 'Zarar: ${monthlyProfit.abs().toStringAsFixed(2)} TL';
    } else if (monthlyProfit > 0) {
      return 'Kar: ${monthlyProfit.toStringAsFixed(2)} TL';
    } else {
      return 'Başabaş: 0.00 TL';
    }
  }

  /// Returns formatted monthly sales count display
  String get formattedMonthlySalesCount {
    if (monthlySalesCount == 0) {
      return 'Satış yok';
    } else if (monthlySalesCount == 1) {
      return '1 araç satıldı';
    } else {
      return '$monthlySalesCount araç satıldı';
    }
  }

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

  /// Returns true if this month has any sales activity
  bool get hasSalesActivity {
    return monthlySalesCount > 0;
  }

  /// Returns true if this month was profitable
  bool get isProfitable {
    return monthlyProfit > 0;
  }

  /// Returns true if this month had losses
  bool get hasLoss {
    return monthlyProfit < 0;
  }

  /// Returns average profit per sale
  double get averageProfitPerSale {
    if (monthlySalesCount == 0) return 0.0;
    return monthlyProfit / monthlySalesCount;
  }

  /// Returns formatted average profit per sale display
  String get formattedAverageProfitPerSale {
    final avgProfit = averageProfitPerSale;
    if (avgProfit < 0) {
      return 'Ortalama Zarar: ${avgProfit.abs().toStringAsFixed(2)} TL';
    } else if (avgProfit > 0) {
      return 'Ortalama Kar: ${avgProfit.toStringAsFixed(2)} TL';
    } else {
      return 'Ortalama: 0.00 TL';
    }
  }

  @override
  List<Object> get props => [
        totalStockValue,
        monthlySalesCount,
        monthlyProfit,
        calculationDate,
        year,
        month,
      ];

  AnalyticsResult copyWith({
    double? totalStockValue,
    int? monthlySalesCount,
    double? monthlyProfit,
    DateTime? calculationDate,
    int? year,
    int? month,
  }) {
    return AnalyticsResult(
      totalStockValue: totalStockValue ?? this.totalStockValue,
      monthlySalesCount: monthlySalesCount ?? this.monthlySalesCount,
      monthlyProfit: monthlyProfit ?? this.monthlyProfit,
      calculationDate: calculationDate ?? this.calculationDate,
      year: year ?? this.year,
      month: month ?? this.month,
    );
  }
}

/// Comparison result between two analytics periods
class AnalyticsComparison extends Equatable {
  final AnalyticsResult current;
  final AnalyticsResult previous;

  const AnalyticsComparison({
    required this.current,
    required this.previous,
  });

  /// Returns stock value change amount
  double get stockValueChange {
    return current.totalStockValue - previous.totalStockValue;
  }

  /// Returns stock value change percentage
  double get stockValueChangePercentage {
    if (previous.totalStockValue == 0) return 0.0;
    return (stockValueChange / previous.totalStockValue) * 100;
  }

  /// Returns sales count change
  int get salesCountChange {
    return current.monthlySalesCount - previous.monthlySalesCount;
  }

  /// Returns profit change amount
  double get profitChange {
    return current.monthlyProfit - previous.monthlyProfit;
  }

  /// Returns profit change percentage
  double get profitChangePercentage {
    if (previous.monthlyProfit == 0) return 0.0;
    return (profitChange / previous.monthlyProfit.abs()) * 100;
  }

  /// Returns formatted stock value change display
  String get formattedStockValueChange {
    if (stockValueChange > 0) {
      return '+${stockValueChange.toStringAsFixed(2)} TL (↑${stockValueChangePercentage.toStringAsFixed(1)}%)';
    } else if (stockValueChange < 0) {
      return '${stockValueChange.toStringAsFixed(2)} TL (↓${stockValueChangePercentage.abs().toStringAsFixed(1)}%)';
    } else {
      return 'Değişim yok';
    }
  }

  /// Returns formatted sales count change display
  String get formattedSalesCountChange {
    if (salesCountChange > 0) {
      return '+$salesCountChange araç (↑)';
    } else if (salesCountChange < 0) {
      return '$salesCountChange araç (↓)';
    } else {
      return 'Değişim yok';
    }
  }

  /// Returns formatted profit change display
  String get formattedProfitChange {
    if (profitChange > 0) {
      return '+${profitChange.toStringAsFixed(2)} TL (↑${profitChangePercentage.toStringAsFixed(1)}%)';
    } else if (profitChange < 0) {
      return '${profitChange.toStringAsFixed(2)} TL (↓${profitChangePercentage.abs().toStringAsFixed(1)}%)';
    } else {
      return 'Değişim yok';
    }
  }

  /// Returns true if current period performed better than previous
  bool get isImprovement {
    return current.monthlyProfit > previous.monthlyProfit && 
           current.monthlySalesCount >= previous.monthlySalesCount;
  }

  @override
  List<Object> get props => [current, previous];
}