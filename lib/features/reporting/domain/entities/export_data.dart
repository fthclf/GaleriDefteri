import 'package:equatable/equatable.dart';
import '../../../vehicle_management/domain/entities/vehicle.dart';
import '../../../customer_management/domain/entities/customer.dart';
import 'analytics_result.dart';

/// Export data entity containing all exportable information
class ExportData extends Equatable {
  final List<Vehicle> vehicles;
  final List<Customer> customers;
  final List<AnalyticsResult> reports;
  final DateTime exportDate;
  final String galleryId;
  final ExportFormat format;

  const ExportData({
    required this.vehicles,
    required this.customers,
    required this.reports,
    required this.exportDate,
    required this.galleryId,
    required this.format,
  });

  /// Returns formatted export timestamp
  String get formattedExportDate {
    return '${exportDate.day}/${exportDate.month}/${exportDate.year} ${exportDate.hour}:${exportDate.minute.toString().padLeft(2, '0')}';
  }

  /// Returns export filename
  String get filename {
    final dateStr = '${exportDate.year}${exportDate.month.toString().padLeft(2, '0')}${exportDate.day.toString().padLeft(2, '0')}';
    final timeStr = '${exportDate.hour.toString().padLeft(2, '0')}${exportDate.minute.toString().padLeft(2, '0')}';
    
    switch (format) {
      case ExportFormat.excel:
        return 'galeri_pro_export_${dateStr}_$timeStr.xlsx';
      case ExportFormat.csv:
        return 'galeri_pro_export_${dateStr}_$timeStr.csv';
      case ExportFormat.pdf:
        return 'galeri_pro_export_${dateStr}_$timeStr.pdf';
      case ExportFormat.json:
        return 'galeri_pro_export_${dateStr}_$timeStr.json';
    }
  }

  /// Returns total number of records being exported
  int get totalRecords {
    return vehicles.length + customers.length + reports.length;
  }

  /// Returns export summary
  ExportSummary get summary {
    return ExportSummary(
      vehicleCount: vehicles.length,
      customerCount: customers.length,
      reportCount: reports.length,
      totalRecords: totalRecords,
      exportDate: exportDate,
      format: format,
    );
  }

  /// Returns true if export contains any data
  bool get hasData {
    return vehicles.isNotEmpty || customers.isNotEmpty || reports.isNotEmpty;
  }

  /// Returns estimated file size in KB
  int get estimatedFileSizeKB {
    // Rough estimation based on record counts
    final vehicleSize = vehicles.length * 2; // ~2KB per vehicle
    final customerSize = customers.length * 1; // ~1KB per customer
    final reportSize = reports.length * 1; // ~1KB per report
    
    return vehicleSize + customerSize + reportSize;
  }

  @override
  List<Object> get props => [
        vehicles,
        customers,
        reports,
        exportDate,
        galleryId,
        format,
      ];

  ExportData copyWith({
    List<Vehicle>? vehicles,
    List<Customer>? customers,
    List<AnalyticsResult>? reports,
    DateTime? exportDate,
    String? galleryId,
    ExportFormat? format,
  }) {
    return ExportData(
      vehicles: vehicles ?? this.vehicles,
      customers: customers ?? this.customers,
      reports: reports ?? this.reports,
      exportDate: exportDate ?? this.exportDate,
      galleryId: galleryId ?? this.galleryId,
      format: format ?? this.format,
    );
  }
}

/// Export summary information
class ExportSummary extends Equatable {
  final int vehicleCount;
  final int customerCount;
  final int reportCount;
  final int totalRecords;
  final DateTime exportDate;
  final ExportFormat format;

  const ExportSummary({
    required this.vehicleCount,
    required this.customerCount,
    required this.reportCount,
    required this.totalRecords,
    required this.exportDate,
    required this.format,
  });

  /// Returns formatted summary text in Turkish
  String get formattedSummary {
    return '''
Dışa Aktarım Özeti:
• $vehicleCount araç
• $customerCount müşteri
• $reportCount rapor
• Toplam $totalRecords kayıt
• Format: ${format.displayName}
• Tarih: ${exportDate.day}/${exportDate.month}/${exportDate.year}
''';
  }

  @override
  List<Object> get props => [
        vehicleCount,
        customerCount,
        reportCount,
        totalRecords,
        exportDate,
        format,
      ];
}

/// Export configuration options
class ExportConfig extends Equatable {
  final ExportFormat format;
  final bool includeVehicles;
  final bool includeCustomers;
  final bool includeReports;
  final bool includeImages;
  final DateRange? dateRange;
  final List<VehicleStatus>? vehicleStatusFilter;

  const ExportConfig({
    required this.format,
    this.includeVehicles = true,
    this.includeCustomers = true,
    this.includeReports = true,
    this.includeImages = false,
    this.dateRange,
    this.vehicleStatusFilter,
  });

  /// Returns true if any data type is selected for export
  bool get hasDataSelected {
    return includeVehicles || includeCustomers || includeReports;
  }

  /// Returns list of selected data types
  List<String> get selectedDataTypes {
    final types = <String>[];
    if (includeVehicles) types.add('Araçlar');
    if (includeCustomers) types.add('Müşteriler');
    if (includeReports) types.add('Raporlar');
    return types;
  }

  /// Returns formatted configuration summary
  String get configSummary {
    return '''
Dışa Aktarım Ayarları:
• Format: ${format.displayName}
• Veri Türleri: ${selectedDataTypes.join(', ')}
• Resimler: ${includeImages ? 'Dahil' : 'Hariç'}
${dateRange != null ? '• Tarih Aralığı: ${dateRange!.formattedRange}' : ''}
''';
  }

  @override
  List<Object?> get props => [
        format,
        includeVehicles,
        includeCustomers,
        includeReports,
        includeImages,
        dateRange,
        vehicleStatusFilter,
      ];

  ExportConfig copyWith({
    ExportFormat? format,
    bool? includeVehicles,
    bool? includeCustomers,
    bool? includeReports,
    bool? includeImages,
    DateRange? dateRange,
    List<VehicleStatus>? vehicleStatusFilter,
  }) {
    return ExportConfig(
      format: format ?? this.format,
      includeVehicles: includeVehicles ?? this.includeVehicles,
      includeCustomers: includeCustomers ?? this.includeCustomers,
      includeReports: includeReports ?? this.includeReports,
      includeImages: includeImages ?? this.includeImages,
      dateRange: dateRange ?? this.dateRange,
      vehicleStatusFilter: vehicleStatusFilter ?? this.vehicleStatusFilter,
    );
  }
}

/// Date range for filtering exports
class DateRange extends Equatable {
  final DateTime startDate;
  final DateTime endDate;

  const DateRange({
    required this.startDate,
    required this.endDate,
  });

  /// Returns formatted date range
  String get formattedRange {
    return '${startDate.day}/${startDate.month}/${startDate.year} - ${endDate.day}/${endDate.month}/${endDate.year}';
  }

  /// Returns true if date range is valid
  bool get isValid {
    return startDate.isBefore(endDate) || startDate.isAtSameMomentAs(endDate);
  }

  /// Returns number of days in the range
  int get dayCount {
    return endDate.difference(startDate).inDays + 1;
  }

  @override
  List<Object> get props => [startDate, endDate];
}

/// Export format options
enum ExportFormat {
  excel,
  csv,
  pdf,
  json,
}

extension ExportFormatExtension on ExportFormat {
  /// Returns display name in Turkish
  String get displayName {
    switch (this) {
      case ExportFormat.excel:
        return 'Excel (.xlsx)';
      case ExportFormat.csv:
        return 'CSV (.csv)';
      case ExportFormat.pdf:
        return 'PDF (.pdf)';
      case ExportFormat.json:
        return 'JSON (.json)';
    }
  }

  /// Returns file extension
  String get extension {
    switch (this) {
      case ExportFormat.excel:
        return '.xlsx';
      case ExportFormat.csv:
        return '.csv';
      case ExportFormat.pdf:
        return '.pdf';
      case ExportFormat.json:
        return '.json';
    }
  }

  /// Returns MIME type
  String get mimeType {
    switch (this) {
      case ExportFormat.excel:
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case ExportFormat.csv:
        return 'text/csv';
      case ExportFormat.pdf:
        return 'application/pdf';
      case ExportFormat.json:
        return 'application/json';
    }
  }

  /// Returns true if format is Excel-compatible
  bool get isExcelCompatible {
    return this == ExportFormat.excel || this == ExportFormat.csv;
  }
}