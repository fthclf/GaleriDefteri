import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/dashboard_metrics.dart';
import '../repositories/analytics_repository.dart';

/// Use case for getting dashboard metrics with KPI display
/// Requirements: 6.4, 6.5 - Main dashboard with KPI display and monthly comparison
class GetDashboardMetrics {
  final AnalyticsRepository repository;

  GetDashboardMetrics(this.repository);

  /// Gets complete dashboard metrics including current month, previous month, and comparison
  Future<Either<Failure, DashboardMetrics>> call() async {
    try {
      final now = DateTime.now();
      final currentYear = now.year;
      final currentMonth = now.month;

      // Calculate previous month
      final previousMonth = currentMonth == 1 ? 12 : currentMonth - 1;
      final previousYear = currentMonth == 1 ? currentYear - 1 : currentYear;

      // Get analytics for both months and comparison
      final currentAnalyticsFuture = repository.getMonthlyAnalytics(currentYear, currentMonth);
      final previousAnalyticsFuture = repository.getMonthlyAnalytics(previousYear, previousMonth);
      final comparisonFuture = repository.getMonthlyComparison(currentYear, currentMonth);

      final results = await Future.wait([
        currentAnalyticsFuture,
        previousAnalyticsFuture,
        comparisonFuture,
      ]);

      final currentResult = results[0] as Either<Failure, dynamic>;
      final previousResult = results[1] as Either<Failure, dynamic>;
      final comparisonResult = results[2] as Either<Failure, dynamic>;

      // Check for failures
      final currentFailure = currentResult.fold((failure) => failure, (_) => null);
      if (currentFailure != null) return Left(currentFailure);

      final previousFailure = previousResult.fold((failure) => failure, (_) => null);
      if (previousFailure != null) return Left(previousFailure);

      final comparisonFailure = comparisonResult.fold((failure) => failure, (_) => null);
      if (comparisonFailure != null) return Left(comparisonFailure);

      // Extract successful values
      final currentAnalytics = currentResult.fold((_) => null, (value) => value);
      final previousAnalytics = previousResult.fold((_) => null, (value) => value);
      final comparison = comparisonResult.fold((_) => null, (value) => value);

      return Right(DashboardMetrics(
        currentMonth: currentAnalytics,
        previousMonth: previousAnalytics,
        monthlyComparison: comparison,
        lastUpdated: DateTime.now(),
      ));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Gets dashboard metrics for a specific month
  Future<Either<Failure, DashboardMetrics>> callForMonth(int year, int month) async {
    try {
      // Calculate previous month
      final previousMonth = month == 1 ? 12 : month - 1;
      final previousYear = month == 1 ? year - 1 : year;

      // Get analytics for both months and comparison
      final currentAnalyticsFuture = repository.getMonthlyAnalytics(year, month);
      final previousAnalyticsFuture = repository.getMonthlyAnalytics(previousYear, previousMonth);
      final comparisonFuture = repository.getMonthlyComparison(year, month);

      final results = await Future.wait([
        currentAnalyticsFuture,
        previousAnalyticsFuture,
        comparisonFuture,
      ]);

      final currentResult = results[0] as Either<Failure, dynamic>;
      final previousResult = results[1] as Either<Failure, dynamic>;
      final comparisonResult = results[2] as Either<Failure, dynamic>;

      // Check for failures
      final currentFailure = currentResult.fold((failure) => failure, (_) => null);
      if (currentFailure != null) return Left(currentFailure);

      final previousFailure = previousResult.fold((failure) => failure, (_) => null);
      if (previousFailure != null) return Left(previousFailure);

      final comparisonFailure = comparisonResult.fold((failure) => failure, (_) => null);
      if (comparisonFailure != null) return Left(comparisonFailure);

      // Extract successful values
      final currentAnalytics = currentResult.fold((_) => null, (value) => value);
      final previousAnalytics = previousResult.fold((_) => null, (value) => value);
      final comparison = comparisonResult.fold((_) => null, (value) => value);

      return Right(DashboardMetrics(
        currentMonth: currentAnalytics,
        previousMonth: previousAnalytics,
        monthlyComparison: comparison,
        lastUpdated: DateTime.now(),
      ));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Gets simplified dashboard metrics (current month only)
  Future<Either<Failure, SimpleDashboardMetrics>> callSimplified() async {
    try {
      final currentAnalyticsResult = await repository.getCurrentMonthAnalytics();
      
      return currentAnalyticsResult.fold(
        (failure) => Left(failure),
        (analytics) => Right(SimpleDashboardMetrics(
          analytics: analytics,
          lastUpdated: DateTime.now(),
        )),
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Watches dashboard metrics for real-time updates
  Stream<Either<Failure, DashboardMetrics>> watch() async* {
    // For now, we'll implement a simple polling mechanism
    // In a real implementation, you'd want to use Firestore streams
    while (true) {
      final result = await call();
      yield result;
      
      // Wait 60 seconds before next update
      await Future.delayed(const Duration(seconds: 60));
    }
  }
}

/// Simplified dashboard metrics for quick display
class SimpleDashboardMetrics {
  final dynamic analytics; // AnalyticsResult
  final DateTime lastUpdated;

  const SimpleDashboardMetrics({
    required this.analytics,
    required this.lastUpdated,
  });

  /// Returns formatted last updated timestamp
  String get formattedLastUpdated {
    return '${lastUpdated.day}/${lastUpdated.month}/${lastUpdated.year} ${lastUpdated.hour}:${lastUpdated.minute.toString().padLeft(2, '0')}';
  }

  /// Returns true if data is fresh (updated within last 30 minutes)
  bool get isDataFresh {
    final thirtyMinutesAgo = DateTime.now().subtract(const Duration(minutes: 30));
    return lastUpdated.isAfter(thirtyMinutesAgo);
  }
}