import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/export_data.dart';
import '../repositories/export_repository.dart';
import '../repositories/analytics_repository.dart';
import '../../../vehicle_management/domain/repositories/vehicle_repository.dart';
import '../../../customer_management/domain/repositories/customer_repository.dart';

/// Use case for exporting data in various formats
/// Requirements: 9.3 - Create Excel-compatible export format, add export for vehicles, customers, and reports
class ExportDataUseCase {
  final ExportRepository exportRepository;
  final AnalyticsRepository analyticsRepository;
  final VehicleRepository vehicleRepository;
  final CustomerRepository customerRepository;

  ExportDataUseCase({
    required this.exportRepository,
    required this.analyticsRepository,
    required this.vehicleRepository,
    required this.customerRepository,
  });

  /// Exports all data in Excel format (default)
  Future<Either<Failure, String>> exportToExcel() async {
    try {
      final config = ExportConfig(
        format: ExportFormat.excel,
        includeVehicles: true,
        includeCustomers: true,
        includeReports: true,
      );

      return await exportWithConfig(config);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Exports data with specific configuration
  Future<Either<Failure, String>> exportWithConfig(ExportConfig config) async {
    try {
      // Validate configuration
      final validationResult = await exportRepository.validateExportConfig(config);
      final isValid = validationResult.fold(
        (failure) => false,
        (valid) => valid,
      );

      if (!isValid) {
        return Left(ValidationFailure('Geçersiz dışa aktarım ayarları'));
      }

      // Prepare export data
      final exportDataResult = await exportRepository.prepareExportData(config);
      
      return exportDataResult.fold(
        (failure) => Left(failure),
        (exportData) async {
          // Export based on format
          switch (config.format) {
            case ExportFormat.excel:
              return await exportRepository.exportToExcel(exportData);
            case ExportFormat.csv:
              return await exportRepository.exportToCSV(exportData);
            case ExportFormat.pdf:
              return await exportRepository.exportToPDF(exportData);
            case ExportFormat.json:
              return await exportRepository.exportToJSON(exportData);
          }
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Exports only vehicles data
  Future<Either<Failure, String>> exportVehiclesOnly(ExportFormat format) async {
    final config = ExportConfig(
      format: format,
      includeVehicles: true,
      includeCustomers: false,
      includeReports: false,
    );

    return await exportWithConfig(config);
  }

  /// Exports only customers data
  Future<Either<Failure, String>> exportCustomersOnly(ExportFormat format) async {
    final config = ExportConfig(
      format: format,
      includeVehicles: false,
      includeCustomers: true,
      includeReports: false,
    );

    return await exportWithConfig(config);
  }

  /// Exports only reports data
  Future<Either<Failure, String>> exportReportsOnly(ExportFormat format) async {
    final config = ExportConfig(
      format: format,
      includeVehicles: false,
      includeCustomers: false,
      includeReports: true,
    );

    return await exportWithConfig(config);
  }

  /// Exports data for a specific date range
  Future<Either<Failure, String>> exportDateRange(
    DateTime startDate,
    DateTime endDate,
    ExportFormat format,
  ) async {
    final dateRange = DateRange(startDate: startDate, endDate: endDate);
    
    if (!dateRange.isValid) {
      return Left(ValidationFailure('Geçersiz tarih aralığı'));
    }

    final config = ExportConfig(
      format: format,
      includeVehicles: true,
      includeCustomers: true,
      includeReports: true,
      dateRange: dateRange,
    );

    return await exportWithConfig(config);
  }

  /// Exports current month data
  Future<Either<Failure, String>> exportCurrentMonth(ExportFormat format) async {
    final now = DateTime.now();
    final startDate = DateTime(now.year, now.month, 1);
    final endDate = DateTime(now.year, now.month + 1, 0);

    return await exportDateRange(startDate, endDate, format);
  }

  /// Exports previous month data
  Future<Either<Failure, String>> exportPreviousMonth(ExportFormat format) async {
    final now = DateTime.now();
    final previousMonth = DateTime(now.year, now.month - 1);
    final startDate = DateTime(previousMonth.year, previousMonth.month, 1);
    final endDate = DateTime(previousMonth.year, previousMonth.month + 1, 0);

    return await exportDateRange(startDate, endDate, format);
  }

  /// Prepares export data based on configuration
  Future<Either<Failure, ExportData>> prepareExportData(ExportConfig config) async {
    try {
      final vehicles = config.includeVehicles 
          ? await _getVehiclesForExport(config)
          : <dynamic>[];
      
      final customers = config.includeCustomers 
          ? await _getCustomersForExport(config)
          : <dynamic>[];
      
      final reports = config.includeReports 
          ? await _getReportsForExport(config)
          : <dynamic>[];

      // Check if any data retrieval failed
      if (config.includeVehicles && vehicles.isEmpty) {
        // This might be a failure, check the actual result
        final vehiclesResult = await vehicleRepository.getAll();
        final hasFailure = vehiclesResult.fold((failure) => true, (_) => false);
        if (hasFailure) {
          return Left(ServerFailure());
        }
      }

      return Right(ExportData(
        vehicles: vehicles as List<dynamic>,
        customers: customers as List<dynamic>,
        reports: reports as List<dynamic>,
        exportDate: DateTime.now(),
        galleryId: 'current_gallery', // This should come from auth context
        format: config.format,
      ));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Gets export summary without actually exporting
  Future<Either<Failure, ExportSummary>> getExportSummary(ExportConfig config) async {
    try {
      final exportDataResult = await prepareExportData(config);
      
      return exportDataResult.fold(
        (failure) => Left(failure),
        (exportData) => Right(exportData.summary),
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Estimates export file size
  Future<Either<Failure, int>> estimateExportSize(ExportConfig config) async {
    try {
      return await exportRepository.estimateExportSize(config);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Gets available export formats
  Future<Either<Failure, List<ExportFormat>>> getAvailableFormats() async {
    try {
      return await exportRepository.getAvailableFormats();
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  // Private helper methods
  Future<List<dynamic>> _getVehiclesForExport(ExportConfig config) async {
    final vehiclesResult = await vehicleRepository.getAll();
    
    return vehiclesResult.fold(
      (failure) => <dynamic>[],
      (vehicles) {
        var filteredVehicles = vehicles;
        
        // Apply status filter if specified
        if (config.vehicleStatusFilter != null && config.vehicleStatusFilter!.isNotEmpty) {
          filteredVehicles = vehicles.where((vehicle) => 
              config.vehicleStatusFilter!.contains(vehicle.durum)).toList();
        }
        
        // Apply date range filter if specified
        if (config.dateRange != null) {
          filteredVehicles = filteredVehicles.where((vehicle) =>
              vehicle.alisTarihi.isAfter(config.dateRange!.startDate.subtract(const Duration(days: 1))) &&
              vehicle.alisTarihi.isBefore(config.dateRange!.endDate.add(const Duration(days: 1)))).toList();
        }
        
        return filteredVehicles;
      },
    );
  }

  Future<List<dynamic>> _getCustomersForExport(ExportConfig config) async {
    final customersResult = await customerRepository.getAll();
    
    return customersResult.fold(
      (failure) => <dynamic>[],
      (customers) {
        var filteredCustomers = customers;
        
        // Apply date range filter if specified
        if (config.dateRange != null) {
          filteredCustomers = customers.where((customer) =>
              customer.olusturmaTarihi.isAfter(config.dateRange!.startDate.subtract(const Duration(days: 1))) &&
              customer.olusturmaTarihi.isBefore(config.dateRange!.endDate.add(const Duration(days: 1)))).toList();
        }
        
        return filteredCustomers;
      },
    );
  }

  Future<List<dynamic>> _getReportsForExport(ExportConfig config) async {
    // Get analytics for the specified date range or current month
    if (config.dateRange != null) {
      final startDate = config.dateRange!.startDate;
      final endDate = config.dateRange!.endDate;
      
      final reportsResult = await analyticsRepository.getAnalyticsRange(
        startDate.year, 
        startDate.month, 
        endDate.year, 
        endDate.month
      );
      
      return reportsResult.fold(
        (failure) => <dynamic>[],
        (reports) => reports,
      );
    } else {
      // Get current month analytics
      final currentAnalyticsResult = await analyticsRepository.getCurrentMonthAnalytics();
      
      return currentAnalyticsResult.fold(
        (failure) => <dynamic>[],
        (analytics) => [analytics],
      );
    }
  }
}