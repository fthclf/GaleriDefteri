import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/export_data.dart';

/// Repository interface for data export operations
abstract class ExportRepository {
  /// Exports data in Excel-compatible format
  /// Requirements: 9.3 - Create Excel-compatible export format
  Future<Either<Failure, String>> exportToExcel(ExportData data);

  /// Exports data in CSV format
  Future<Either<Failure, String>> exportToCSV(ExportData data);

  /// Exports data in PDF format
  Future<Either<Failure, String>> exportToPDF(ExportData data);

  /// Exports data in JSON format
  Future<Either<Failure, String>> exportToJSON(ExportData data);

  /// Exports data based on configuration
  Future<Either<Failure, String>> exportWithConfig(ExportData data, ExportConfig config);

  /// Prepares export data based on configuration
  Future<Either<Failure, ExportData>> prepareExportData(ExportConfig config);

  /// Schedules automatic export
  Future<Either<Failure, void>> scheduleExport(ExportConfig config, ExportSchedule schedule);

  /// Cancels scheduled export
  Future<Either<Failure, void>> cancelScheduledExport(String scheduleId);

  /// Gets list of scheduled exports
  Future<Either<Failure, List<ExportSchedule>>> getScheduledExports();

  /// Shares exported file
  Future<Either<Failure, void>> shareExportedFile(String filePath, ShareOptions options);

  /// Gets export history
  Future<Either<Failure, List<ExportHistory>>> getExportHistory();

  /// Validates export configuration
  Future<Either<Failure, bool>> validateExportConfig(ExportConfig config);

  /// Gets available export formats
  Future<Either<Failure, List<ExportFormat>>> getAvailableFormats();

  /// Estimates export file size
  Future<Either<Failure, int>> estimateExportSize(ExportConfig config);
}

/// Export schedule configuration
class ExportSchedule {
  final String id;
  final ExportConfig config;
  final ScheduleFrequency frequency;
  final DateTime nextExportDate;
  final bool isActive;
  final String? emailRecipient;

  const ExportSchedule({
    required this.id,
    required this.config,
    required this.frequency,
    required this.nextExportDate,
    required this.isActive,
    this.emailRecipient,
  });

  /// Returns formatted next export date
  String get formattedNextExportDate {
    return '${nextExportDate.day}/${nextExportDate.month}/${nextExportDate.year}';
  }

  /// Returns frequency display text in Turkish
  String get frequencyDisplayText {
    switch (frequency) {
      case ScheduleFrequency.daily:
        return 'Günlük';
      case ScheduleFrequency.weekly:
        return 'Haftalık';
      case ScheduleFrequency.monthly:
        return 'Aylık';
      case ScheduleFrequency.quarterly:
        return 'Üç Aylık';
    }
  }
}

enum ScheduleFrequency {
  daily,
  weekly,
  monthly,
  quarterly,
}

/// Share options for exported files
class ShareOptions {
  final List<ShareMethod> methods;
  final String? emailRecipient;
  final String? message;
  final bool includePassword;

  const ShareOptions({
    required this.methods,
    this.emailRecipient,
    this.message,
    this.includePassword = false,
  });
}

enum ShareMethod {
  email,
  whatsapp,
  telegram,
  googleDrive,
  dropbox,
  localSave,
}

/// Export history record
class ExportHistory {
  final String id;
  final DateTime exportDate;
  final ExportFormat format;
  final int recordCount;
  final String filePath;
  final bool isSuccessful;
  final String? errorMessage;

  const ExportHistory({
    required this.id,
    required this.exportDate,
    required this.format,
    required this.recordCount,
    required this.filePath,
    required this.isSuccessful,
    this.errorMessage,
  });

  /// Returns formatted export date
  String get formattedExportDate {
    return '${exportDate.day}/${exportDate.month}/${exportDate.year} ${exportDate.hour}:${exportDate.minute.toString().padLeft(2, '0')}';
  }

  /// Returns status display text in Turkish
  String get statusDisplayText {
    return isSuccessful ? 'Başarılı' : 'Başarısız';
  }

  /// Returns export summary
  String get exportSummary {
    return '$recordCount kayıt, ${format.displayName}, $statusDisplayText';
  }
}