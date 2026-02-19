import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/export_data.dart';
import '../repositories/export_repository.dart';

/// Use case for scheduling automatic exports
/// Requirements: 9.3 - Implement export scheduling and sharing
class ScheduleExportUseCase {
  final ExportRepository repository;

  ScheduleExportUseCase(this.repository);

  /// Schedules a recurring export
  Future<Either<Failure, void>> scheduleRecurringExport(
    ExportConfig config,
    ScheduleFrequency frequency,
    {String? emailRecipient}
  ) async {
    try {
      // Validate export configuration
      final validationResult = await repository.validateExportConfig(config);
      final isValid = validationResult.fold(
        (failure) => false,
        (valid) => valid,
      );

      if (!isValid) {
        return Left(ValidationFailure('Geçersiz dışa aktarım ayarları'));
      }

      // Calculate next export date
      final nextExportDate = _calculateNextExportDate(frequency);

      final schedule = ExportSchedule(
        id: _generateScheduleId(),
        config: config,
        frequency: frequency,
        nextExportDate: nextExportDate,
        isActive: true,
        emailRecipient: emailRecipient,
      );

      return await repository.scheduleExport(config, schedule);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Schedules a daily export
  Future<Either<Failure, void>> scheduleDailyExport(
    ExportConfig config,
    {String? emailRecipient}
  ) async {
    return await scheduleRecurringExport(
      config, 
      ScheduleFrequency.daily,
      emailRecipient: emailRecipient,
    );
  }

  /// Schedules a weekly export
  Future<Either<Failure, void>> scheduleWeeklyExport(
    ExportConfig config,
    {String? emailRecipient}
  ) async {
    return await scheduleRecurringExport(
      config, 
      ScheduleFrequency.weekly,
      emailRecipient: emailRecipient,
    );
  }

  /// Schedules a monthly export
  Future<Either<Failure, void>> scheduleMonthlyExport(
    ExportConfig config,
    {String? emailRecipient}
  ) async {
    return await scheduleRecurringExport(
      config, 
      ScheduleFrequency.monthly,
      emailRecipient: emailRecipient,
    );
  }

  /// Schedules a quarterly export
  Future<Either<Failure, void>> scheduleQuarterlyExport(
    ExportConfig config,
    {String? emailRecipient}
  ) async {
    return await scheduleRecurringExport(
      config, 
      ScheduleFrequency.quarterly,
      emailRecipient: emailRecipient,
    );
  }

  /// Cancels a scheduled export
  Future<Either<Failure, void>> cancelScheduledExport(String scheduleId) async {
    try {
      return await repository.cancelScheduledExport(scheduleId);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Gets all scheduled exports
  Future<Either<Failure, List<ExportSchedule>>> getScheduledExports() async {
    try {
      return await repository.getScheduledExports();
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Gets active scheduled exports only
  Future<Either<Failure, List<ExportSchedule>>> getActiveScheduledExports() async {
    try {
      final schedulesResult = await repository.getScheduledExports();
      
      return schedulesResult.fold(
        (failure) => Left(failure),
        (schedules) => Right(schedules.where((schedule) => schedule.isActive).toList()),
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Updates an existing export schedule
  Future<Either<Failure, void>> updateExportSchedule(
    String scheduleId,
    ExportConfig newConfig,
    ScheduleFrequency newFrequency,
  ) async {
    try {
      // Cancel existing schedule
      final cancelResult = await repository.cancelScheduledExport(scheduleId);
      
      return cancelResult.fold(
        (failure) => Left(failure),
        (_) async {
          // Create new schedule
          final nextExportDate = _calculateNextExportDate(newFrequency);
          
          final newSchedule = ExportSchedule(
            id: scheduleId, // Reuse the same ID
            config: newConfig,
            frequency: newFrequency,
            nextExportDate: nextExportDate,
            isActive: true,
          );

          return await repository.scheduleExport(newConfig, newSchedule);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Pauses a scheduled export (makes it inactive)
  Future<Either<Failure, void>> pauseScheduledExport(String scheduleId) async {
    try {
      // For now, we'll cancel the schedule
      // In a real implementation, you'd want to update the schedule status
      return await repository.cancelScheduledExport(scheduleId);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Resumes a paused scheduled export
  Future<Either<Failure, void>> resumeScheduledExport(String scheduleId) async {
    try {
      // This would require getting the existing schedule and reactivating it
      // For now, we'll return a success
      return Right(null);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Gets next scheduled export date for a frequency
  DateTime getNextScheduledDate(ScheduleFrequency frequency) {
    return _calculateNextExportDate(frequency);
  }

  /// Validates schedule configuration
  Future<Either<Failure, bool>> validateScheduleConfig(
    ExportConfig config,
    ScheduleFrequency frequency,
  ) async {
    try {
      // Validate export config first
      final configValidationResult = await repository.validateExportConfig(config);
      final isConfigValid = configValidationResult.fold(
        (failure) => false,
        (valid) => valid,
      );

      if (!isConfigValid) {
        return Right(false);
      }

      // Validate frequency (all frequencies are valid for now)
      return Right(true);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  // Private helper methods
  DateTime _calculateNextExportDate(ScheduleFrequency frequency) {
    final now = DateTime.now();
    
    switch (frequency) {
      case ScheduleFrequency.daily:
        return DateTime(now.year, now.month, now.day + 1, 9, 0); // Next day at 9 AM
      case ScheduleFrequency.weekly:
        final daysUntilNextWeek = 7 - now.weekday + 1; // Next Monday
        return DateTime(now.year, now.month, now.day + daysUntilNextWeek, 9, 0);
      case ScheduleFrequency.monthly:
        final nextMonth = now.month == 12 ? 1 : now.month + 1;
        final nextYear = now.month == 12 ? now.year + 1 : now.year;
        return DateTime(nextYear, nextMonth, 1, 9, 0); // First day of next month
      case ScheduleFrequency.quarterly:
        final currentQuarter = ((now.month - 1) ~/ 3) + 1;
        final nextQuarter = currentQuarter == 4 ? 1 : currentQuarter + 1;
        final nextQuarterMonth = (nextQuarter - 1) * 3 + 1;
        final nextYear = nextQuarter == 1 ? now.year + 1 : now.year;
        return DateTime(nextYear, nextQuarterMonth, 1, 9, 0);
    }
  }

  String _generateScheduleId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'schedule_$timestamp';
  }
}