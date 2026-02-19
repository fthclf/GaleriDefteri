import 'package:equatable/equatable.dart';
import 'analytics_result.dart';

/// Dashboard metrics entity containing key performance indicators
class DashboardMetrics extends Equatable {
  final AnalyticsResult currentMonth;
  final AnalyticsResult previousMonth;
  final AnalyticsComparison monthlyComparison;
  final DateTime lastUpdated;

  const DashboardMetrics({
    required this.currentMonth,
    required this.previousMonth,
    required this.monthlyComparison,
    required this.lastUpdated,
  });

  /// Returns formatted last updated timestamp
  String get formattedLastUpdated {
    return '${lastUpdated.day}/${lastUpdated.month}/${lastUpdated.year} ${lastUpdated.hour}:${lastUpdated.minute.toString().padLeft(2, '0')}';
  }

  /// Returns true if dashboard data is recent (updated within last hour)
  bool get isDataFresh {
    final oneHourAgo = DateTime.now().subtract(const Duration(hours: 1));
    return lastUpdated.isAfter(oneHourAgo);
  }

  /// Returns overall business health indicator
  BusinessHealthIndicator get businessHealth {
    final currentProfit = currentMonth.monthlyProfit;
    final currentSales = currentMonth.monthlySalesCount;
    final stockValue = currentMonth.totalStockValue;

    // Excellent: Profitable month with good sales
    if (currentProfit > 10000 && currentSales >= 3) {
      return BusinessHealthIndicator.excellent;
    }

    // Good: Either profitable or good sales
    if (currentProfit > 0 || currentSales >= 2) {
      return BusinessHealthIndicator.good;
    }

    // Warning: Low activity or small losses
    if (currentProfit >= -5000 && stockValue > 0) {
      return BusinessHealthIndicator.warning;
    }

    // Critical: Significant losses or no stock
    return BusinessHealthIndicator.critical;
  }

  /// Returns business health display text in Turkish
  String get businessHealthText {
    switch (businessHealth) {
      case BusinessHealthIndicator.excellent:
        return 'Mükemmel';
      case BusinessHealthIndicator.good:
        return 'İyi';
      case BusinessHealthIndicator.warning:
        return 'Dikkat';
      case BusinessHealthIndicator.critical:
        return 'Kritik';
    }
  }

  /// Returns key insights for the dashboard
  List<DashboardInsight> get keyInsights {
    final insights = <DashboardInsight>[];

    // Stock value insight
    if (currentMonth.totalStockValue > 100000) {
      insights.add(DashboardInsight(
        type: InsightType.positive,
        title: 'Yüksek Stok Değeri',
        description: 'Stok değeriniz ${currentMonth.formattedTotalStockValue}',
      ));
    } else if (currentMonth.totalStockValue == 0) {
      insights.add(DashboardInsight(
        type: InsightType.warning,
        title: 'Stok Yok',
        description: 'Stokta araç bulunmuyor',
      ));
    }

    // Sales performance insight
    if (currentMonth.monthlySalesCount > previousMonth.monthlySalesCount) {
      insights.add(DashboardInsight(
        type: InsightType.positive,
        title: 'Satış Artışı',
        description: 'Bu ay ${monthlyComparison.formattedSalesCountChange}',
      ));
    } else if (currentMonth.monthlySalesCount == 0) {
      insights.add(DashboardInsight(
        type: InsightType.warning,
        title: 'Satış Yok',
        description: 'Bu ay henüz satış gerçekleşmedi',
      ));
    }

    // Profit insight
    if (currentMonth.monthlyProfit > 0 && previousMonth.monthlyProfit <= 0) {
      insights.add(DashboardInsight(
        type: InsightType.positive,
        title: 'Kâra Geçiş',
        description: 'Bu ay ${currentMonth.formattedMonthlyProfit}',
      ));
    } else if (currentMonth.monthlyProfit < 0) {
      insights.add(DashboardInsight(
        type: InsightType.negative,
        title: 'Zarar',
        description: 'Bu ay ${currentMonth.formattedMonthlyProfit}',
      ));
    }

    return insights;
  }

  /// Returns quick action recommendations
  List<QuickAction> get recommendedActions {
    final actions = <QuickAction>[];

    // No stock - recommend adding vehicles
    if (currentMonth.totalStockValue == 0) {
      actions.add(QuickAction(
        title: 'Araç Ekle',
        description: 'Stokta araç yok, yeni araç ekleyin',
        actionType: ActionType.addVehicle,
        priority: ActionPriority.high,
      ));
    }

    // No sales - recommend customer outreach
    if (currentMonth.monthlySalesCount == 0) {
      actions.add(QuickAction(
        title: 'Müşteri Görüşmesi',
        description: 'Bu ay satış yok, müşterilerle görüşün',
        actionType: ActionType.contactCustomers,
        priority: ActionPriority.medium,
      ));
    }

    // Declining performance - recommend analysis
    if (monthlyComparison.profitChange < -1000) {
      actions.add(QuickAction(
        title: 'Performans Analizi',
        description: 'Kar düşüşü var, detaylı analiz yapın',
        actionType: ActionType.analyzePerformance,
        priority: ActionPriority.medium,
      ));
    }

    return actions;
  }

  @override
  List<Object> get props => [
        currentMonth,
        previousMonth,
        monthlyComparison,
        lastUpdated,
      ];

  DashboardMetrics copyWith({
    AnalyticsResult? currentMonth,
    AnalyticsResult? previousMonth,
    AnalyticsComparison? monthlyComparison,
    DateTime? lastUpdated,
  }) {
    return DashboardMetrics(
      currentMonth: currentMonth ?? this.currentMonth,
      previousMonth: previousMonth ?? this.previousMonth,
      monthlyComparison: monthlyComparison ?? this.monthlyComparison,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

/// Business health indicator levels
enum BusinessHealthIndicator {
  excellent, // Green - Great performance
  good,      // Light green - Good performance
  warning,   // Yellow - Needs attention
  critical,  // Red - Urgent action needed
}

/// Dashboard insight for displaying key information
class DashboardInsight extends Equatable {
  final InsightType type;
  final String title;
  final String description;

  const DashboardInsight({
    required this.type,
    required this.title,
    required this.description,
  });

  @override
  List<Object> get props => [type, title, description];
}

enum InsightType {
  positive,  // Good news - green
  negative,  // Bad news - red
  warning,   // Attention needed - yellow
  neutral,   // Information - blue
}

/// Quick action recommendation
class QuickAction extends Equatable {
  final String title;
  final String description;
  final ActionType actionType;
  final ActionPriority priority;

  const QuickAction({
    required this.title,
    required this.description,
    required this.actionType,
    required this.priority,
  });

  @override
  List<Object> get props => [title, description, actionType, priority];
}

enum ActionType {
  addVehicle,
  contactCustomers,
  analyzePerformance,
  updatePricing,
  reviewExpenses,
}

enum ActionPriority {
  high,    // Red - Urgent
  medium,  // Yellow - Important
  low,     // Green - Optional
}