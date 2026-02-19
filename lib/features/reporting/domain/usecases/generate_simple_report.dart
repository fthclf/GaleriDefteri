import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/analytics_result.dart';
import '../entities/dashboard_metrics.dart';
import '../repositories/analytics_repository.dart';

/// Use case for generating simple reports
/// Requirements: 6.5 - Create simple report generation
class GenerateSimpleReport {
  final AnalyticsRepository repository;

  GenerateSimpleReport(this.repository);

  /// Generates a simple monthly report
  Future<Either<Failure, MonthlyReport>> generateMonthlyReport(int year, int month) async {
    try {
      final analyticsResult = await repository.getMonthlyAnalytics(year, month);
      
      return analyticsResult.fold(
        (failure) => Left(failure),
        (analytics) => Right(MonthlyReport(
          analytics: analytics,
          generatedAt: DateTime.now(),
          reportType: ReportType.monthly,
        )),
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Generates a current month report
  Future<Either<Failure, MonthlyReport>> generateCurrentMonthReport() async {
    final now = DateTime.now();
    return generateMonthlyReport(now.year, now.month);
  }

  /// Generates a comparison report between two months
  Future<Either<Failure, ComparisonReport>> generateComparisonReport(
    int year1, int month1,
    int year2, int month2,
  ) async {
    try {
      final analytics1Future = repository.getMonthlyAnalytics(year1, month1);
      final analytics2Future = repository.getMonthlyAnalytics(year2, month2);

      final results = await Future.wait([analytics1Future, analytics2Future]);
      
      final analytics1Result = results[0] as Either<Failure, AnalyticsResult>;
      final analytics2Result = results[1] as Either<Failure, AnalyticsResult>;

      return analytics1Result.fold(
        (failure) => Left(failure),
        (analytics1) => analytics2Result.fold(
          (failure) => Left(failure),
          (analytics2) => Right(ComparisonReport(
            period1: analytics1,
            period2: analytics2,
            comparison: AnalyticsComparison(
              current: analytics1,
              previous: analytics2,
            ),
            generatedAt: DateTime.now(),
            reportType: ReportType.comparison,
          )),
        ),
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Generates a quarterly report (3 months)
  Future<Either<Failure, QuarterlyReport>> generateQuarterlyReport(int year, int quarter) async {
    try {
      // Calculate months for the quarter
      final startMonth = (quarter - 1) * 3 + 1;
      final endMonth = quarter * 3;

      final monthlyReports = <AnalyticsResult>[];
      
      for (int month = startMonth; month <= endMonth; month++) {
        final analyticsResult = await repository.getMonthlyAnalytics(year, month);
        
        final analytics = analyticsResult.fold(
          (failure) => throw Exception('Failed to get analytics for month $month'),
          (analytics) => analytics,
        );
        
        monthlyReports.add(analytics);
      }

      return Right(QuarterlyReport(
        year: year,
        quarter: quarter,
        monthlyReports: monthlyReports,
        generatedAt: DateTime.now(),
        reportType: ReportType.quarterly,
      ));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Generates a summary report with key highlights
  Future<Either<Failure, SummaryReport>> generateSummaryReport() async {
    try {
      final dashboardResult = await repository.getCurrentMonthAnalytics();
      
      return dashboardResult.fold(
        (failure) => Left(failure),
        (analytics) => Right(SummaryReport(
          currentMonth: analytics,
          generatedAt: DateTime.now(),
          reportType: ReportType.summary,
        )),
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}

/// Base report class
abstract class Report {
  final DateTime generatedAt;
  final ReportType reportType;

  const Report({
    required this.generatedAt,
    required this.reportType,
  });

  /// Returns formatted generation timestamp
  String get formattedGeneratedAt {
    return '${generatedAt.day}/${generatedAt.month}/${generatedAt.year} ${generatedAt.hour}:${generatedAt.minute.toString().padLeft(2, '0')}';
  }

  /// Returns report title in Turkish
  String get reportTitle;

  /// Returns report content as formatted text
  String get reportContent;
}

/// Monthly report implementation
class MonthlyReport extends Report {
  final AnalyticsResult analytics;

  const MonthlyReport({
    required this.analytics,
    required DateTime generatedAt,
    required ReportType reportType,
  }) : super(generatedAt: generatedAt, reportType: reportType);

  @override
  String get reportTitle {
    return '${analytics.formattedPeriod} Aylık Raporu';
  }

  @override
  String get reportContent {
    return '''
$reportTitle
Rapor Tarihi: $formattedGeneratedAt

TEMEL GÖSTERGELER
• Toplam Stok Değeri: ${analytics.formattedTotalStockValue}
• Aylık Satış Sayısı: ${analytics.formattedMonthlySalesCount}
• Aylık Kar: ${analytics.formattedMonthlyProfit}

PERFORMANS DEĞERLENDİRMESİ
${_getPerformanceAssessment()}

ÖNERILER
${_getRecommendations()}
''';
  }

  String _getPerformanceAssessment() {
    if (analytics.isProfitable && analytics.hasSalesActivity) {
      return '✅ Başarılı bir ay geçirdiniz. Hem satış hem de kar hedeflerinize ulaştınız.';
    } else if (analytics.isProfitable) {
      return '⚠️ Karlı bir ay ancak satış sayısı düşük. Müşteri görüşmelerinizi artırın.';
    } else if (analytics.hasSalesActivity) {
      return '⚠️ Satış var ancak kar marjınız düşük. Maliyet analizinizi gözden geçirin.';
    } else {
      return '❌ Düşük performans. Hem satış hem de kar açısından iyileştirme gerekiyor.';
    }
  }

  String _getRecommendations() {
    final recommendations = <String>[];
    
    if (!analytics.hasSalesActivity) {
      recommendations.add('• Müşteri görüşmelerinizi artırın');
      recommendations.add('• Pazarlama faaliyetlerinizi gözden geçirin');
    }
    
    if (analytics.hasLoss) {
      recommendations.add('• Araç alış fiyatlarınızı kontrol edin');
      recommendations.add('• Masraf kalemlerinizi optimize edin');
    }
    
    if (recommendations.isEmpty) {
      recommendations.add('• Mevcut performansınızı sürdürün');
      recommendations.add('• Yeni fırsatları değerlendirin');
    }
    
    return recommendations.join('\n');
  }
}

/// Comparison report between two periods
class ComparisonReport extends Report {
  final AnalyticsResult period1;
  final AnalyticsResult period2;
  final AnalyticsComparison comparison;

  const ComparisonReport({
    required this.period1,
    required this.period2,
    required this.comparison,
    required DateTime generatedAt,
    required ReportType reportType,
  }) : super(generatedAt: generatedAt, reportType: reportType);

  @override
  String get reportTitle {
    return '${period1.formattedPeriod} vs ${period2.formattedPeriod} Karşılaştırması';
  }

  @override
  String get reportContent {
    return '''
$reportTitle
Rapor Tarihi: $formattedGeneratedAt

KARŞILAŞTIRMA
• Stok Değeri Değişimi: ${comparison.formattedStockValueChange}
• Satış Sayısı Değişimi: ${comparison.formattedSalesCountChange}
• Kar Değişimi: ${comparison.formattedProfitChange}

TREND ANALİZİ
${_getTrendAnalysis()}
''';
  }

  String _getTrendAnalysis() {
    if (comparison.isImprovement) {
      return '📈 Pozitif trend: Performansınız artış gösteriyor.';
    } else {
      return '📉 Negatif trend: Performansınızda düşüş var, aksiyonlar gerekiyor.';
    }
  }
}

/// Quarterly report (3 months)
class QuarterlyReport extends Report {
  final int year;
  final int quarter;
  final List<AnalyticsResult> monthlyReports;

  const QuarterlyReport({
    required this.year,
    required this.quarter,
    required this.monthlyReports,
    required DateTime generatedAt,
    required ReportType reportType,
  }) : super(generatedAt: generatedAt, reportType: reportType);

  @override
  String get reportTitle {
    return '$year Q$quarter Çeyrek Raporu';
  }

  @override
  String get reportContent {
    final totalProfit = monthlyReports.fold(0.0, (sum, report) => sum + report.monthlyProfit);
    final totalSales = monthlyReports.fold(0, (sum, report) => sum + report.monthlySalesCount);
    final avgStockValue = monthlyReports.fold(0.0, (sum, report) => sum + report.totalStockValue) / monthlyReports.length;

    return '''
$reportTitle
Rapor Tarihi: $formattedGeneratedAt

ÇEYREK ÖZETI
• Toplam Kar: ${totalProfit.toStringAsFixed(2)} TL
• Toplam Satış: $totalSales araç
• Ortalama Stok Değeri: ${avgStockValue.toStringAsFixed(2)} TL

AYLIK DETAYLAR
${monthlyReports.map((report) => '• ${report.formattedPeriod}: ${report.formattedMonthlySalesCount}, ${report.formattedMonthlyProfit}').join('\n')}
''';
  }
}

/// Summary report with key highlights
class SummaryReport extends Report {
  final AnalyticsResult currentMonth;

  const SummaryReport({
    required this.currentMonth,
    required DateTime generatedAt,
    required ReportType reportType,
  }) : super(generatedAt: generatedAt, reportType: reportType);

  @override
  String get reportTitle {
    return 'İşletme Özet Raporu';
  }

  @override
  String get reportContent {
    return '''
$reportTitle
Rapor Tarihi: $formattedGeneratedAt

GÜNCEL DURUM (${currentMonth.formattedPeriod})
• Stok Değeri: ${currentMonth.formattedTotalStockValue}
• Bu Ay Satış: ${currentMonth.formattedMonthlySalesCount}
• Bu Ay Kar: ${currentMonth.formattedMonthlyProfit}

DURUM DEĞERLENDİRMESİ
${_getBusinessStatus()}
''';
  }

  String _getBusinessStatus() {
    if (currentMonth.isProfitable && currentMonth.hasSalesActivity) {
      return '🟢 İşletmeniz iyi durumda';
    } else if (currentMonth.isProfitable || currentMonth.hasSalesActivity) {
      return '🟡 İşletmeniz orta durumda';
    } else {
      return '🔴 İşletmeniz dikkat gerektiriyor';
    }
  }
}

enum ReportType {
  monthly,
  comparison,
  quarterly,
  summary,
}