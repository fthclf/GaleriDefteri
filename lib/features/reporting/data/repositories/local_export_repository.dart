import 'dart:convert';
import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/export_data.dart';
import '../../domain/repositories/export_repository.dart';
import '../../../vehicle_management/domain/entities/vehicle.dart';
import '../../../customer_management/domain/entities/customer.dart';
import '../../../vehicle_management/domain/repositories/vehicle_repository.dart';
import '../../../customer_management/domain/repositories/customer_repository.dart';
import '../../domain/repositories/analytics_repository.dart';

/// Local implementation of export repository
class LocalExportRepository implements ExportRepository {
  final VehicleRepository vehicleRepository;
  final CustomerRepository customerRepository;
  final AnalyticsRepository analyticsRepository;

  LocalExportRepository({
    required this.vehicleRepository,
    required this.customerRepository,
    required this.analyticsRepository,
  });

  @override
  Future<Either<Failure, String>> exportToExcel(ExportData data) async {
    try {
      // For now, we'll export as CSV since Excel requires additional dependencies
      // In a real implementation, you'd use packages like excel or syncfusion_flutter_xlsio
      return await exportToCSV(data);
    } on FileSystemException {
      return Left(CacheFailure());
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, String>> exportToCSV(ExportData data) async {
    try {
      final csvContent = _generateCSVContent(data);
      final filePath = await _saveToFile(csvContent, data.filename);
      return Right(filePath);
    } on FileSystemException {
      return Left(CacheFailure());
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, String>> exportToPDF(ExportData data) async {
    try {
      // For now, we'll export as text since PDF requires additional dependencies
      // In a real implementation, you'd use packages like pdf or printing
      final textContent = _generateTextContent(data);
      final filename = data.filename.replaceAll('.pdf', '.txt');
      final filePath = await _saveToFile(textContent, filename);
      return Right(filePath);
    } on FileSystemException {
      return Left(CacheFailure());
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, String>> exportToJSON(ExportData data) async {
    try {
      final jsonContent = _generateJSONContent(data);
      final filePath = await _saveToFile(jsonContent, data.filename);
      return Right(filePath);
    } on FileSystemException {
      return Left(CacheFailure());
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, String>> exportWithConfig(ExportData data, ExportConfig config) async {
    try {
      switch (config.format) {
        case ExportFormat.excel:
          return await exportToExcel(data);
        case ExportFormat.csv:
          return await exportToCSV(data);
        case ExportFormat.pdf:
          return await exportToPDF(data);
        case ExportFormat.json:
          return await exportToJSON(data);
      }
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, ExportData>> prepareExportData(ExportConfig config) async {
    try {
      final vehicles = config.includeVehicles 
          ? await _getVehiclesForExport(config)
          : <Vehicle>[];
      
      final customers = config.includeCustomers 
          ? await _getCustomersForExport(config)
          : <Customer>[];
      
      final reports = config.includeReports 
          ? await _getReportsForExport(config)
          : <dynamic>[];

      return Right(ExportData(
        vehicles: vehicles,
        customers: customers,
        reports: reports,
        exportDate: DateTime.now(),
        galleryId: 'current_gallery',
        format: config.format,
      ));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, void>> scheduleExport(ExportConfig config, ExportSchedule schedule) async {
    try {
      // For now, we'll just store the schedule information
      // In a real implementation, you'd integrate with a job scheduler
      final scheduleData = {
        'id': schedule.id,
        'config': _configToMap(config),
        'frequency': schedule.frequency.toString(),
        'nextExportDate': schedule.nextExportDate.toIso8601String(),
        'isActive': schedule.isActive,
        'emailRecipient': schedule.emailRecipient,
      };

      final scheduleJson = jsonEncode(scheduleData);
      await _saveToFile(scheduleJson, 'schedule_${schedule.id}.json');
      
      return Right(null);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, void>> cancelScheduledExport(String scheduleId) async {
    try {
      // Delete the schedule file
      final file = File('schedule_$scheduleId.json');
      if (await file.exists()) {
        await file.delete();
      }
      return Right(null);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<ExportSchedule>>> getScheduledExports() async {
    try {
      // For now, return empty list
      // In a real implementation, you'd read from stored schedule files
      return Right([]);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, void>> shareExportedFile(String filePath, ShareOptions options) async {
    try {
      // For now, we'll just validate the file exists
      final file = File(filePath);
      if (!await file.exists()) {
        return Left(CacheFailure());
      }

      // In a real implementation, you'd integrate with platform sharing APIs
      // For now, we'll just return success
      return Right(null);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<ExportHistory>>> getExportHistory() async {
    try {
      // For now, return empty list
      // In a real implementation, you'd maintain export history
      return Right([]);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> validateExportConfig(ExportConfig config) async {
    try {
      // Basic validation
      if (!config.hasDataSelected) {
        return Right(false);
      }

      if (config.dateRange != null && !config.dateRange!.isValid) {
        return Right(false);
      }

      return Right(true);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<ExportFormat>>> getAvailableFormats() async {
    try {
      return Right([
        ExportFormat.excel,
        ExportFormat.csv,
        ExportFormat.pdf,
        ExportFormat.json,
      ]);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, int>> estimateExportSize(ExportConfig config) async {
    try {
      // Rough estimation based on configuration
      int estimatedSize = 0;

      if (config.includeVehicles) {
        estimatedSize += 50; // ~50KB for vehicles
      }

      if (config.includeCustomers) {
        estimatedSize += 20; // ~20KB for customers
      }

      if (config.includeReports) {
        estimatedSize += 10; // ~10KB for reports
      }

      return Right(estimatedSize);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  // Private helper methods
  String _generateCSVContent(ExportData data) {
    final buffer = StringBuffer();

    // Add vehicles section
    if (data.vehicles.isNotEmpty) {
      buffer.writeln('ARAÇLAR');
      buffer.writeln('Plaka,Marka,Model,Model Yılı,Alış Fiyatı,Satış Fiyatı,Durum,Alış Tarihi,Toplam Maliyet,Net Kar');
      
      for (final vehicle in data.vehicles) {
        buffer.writeln('${vehicle.plaka},${vehicle.marka},${vehicle.model},${vehicle.modelYili},${vehicle.alisFiyati},${vehicle.satisFiyati ?? ''},${vehicle.durum.toString().split('.').last},${vehicle.alisTarihi.toIso8601String()},${vehicle.toplamMaliyet},${vehicle.netKar ?? ''}');
      }
      buffer.writeln();
    }

    // Add customers section
    if (data.customers.isNotEmpty) {
      buffer.writeln('MÜŞTERİLER');
      buffer.writeln('Ad,Telefon,Oluşturma Tarihi');
      
      for (final customer in data.customers) {
        buffer.writeln('${customer.ad},${customer.telefon},${customer.olusturmaTarihi.toIso8601String()}');
      }
      buffer.writeln();
    }

    // Add reports section
    if (data.reports.isNotEmpty) {
      buffer.writeln('RAPORLAR');
      buffer.writeln('Dönem,Stok Değeri,Satış Sayısı,Kar');
      
      for (final report in data.reports) {
        buffer.writeln('${report.formattedPeriod},${report.totalStockValue},${report.monthlySalesCount},${report.monthlyProfit}');
      }
    }

    return buffer.toString();
  }

  String _generateTextContent(ExportData data) {
    final buffer = StringBuffer();
    buffer.writeln('GALERİ PRO VERİ DIŞA AKTARIMI');
    buffer.writeln('Tarih: ${data.formattedExportDate}');
    buffer.writeln('=' * 50);
    buffer.writeln();

    // Add vehicles section
    if (data.vehicles.isNotEmpty) {
      buffer.writeln('ARAÇLAR (${data.vehicles.length} adet)');
      buffer.writeln('-' * 30);
      
      for (final vehicle in data.vehicles) {
        buffer.writeln('Plaka: ${vehicle.plaka}');
        buffer.writeln('Marka/Model: ${vehicle.marka} ${vehicle.model}');
        buffer.writeln('Model Yılı: ${vehicle.modelYili}');
        buffer.writeln('Alış Fiyatı: ${vehicle.alisFiyati} TL');
        buffer.writeln('Satış Fiyatı: ${vehicle.satisFiyati ?? 'Belirlenmemiş'}');
        buffer.writeln('Durum: ${vehicle.durum.toString().split('.').last}');
        buffer.writeln('Toplam Maliyet: ${vehicle.toplamMaliyet} TL');
        buffer.writeln('Net Kar: ${vehicle.netKar ?? 'Hesaplanamıyor'}');
        buffer.writeln();
      }
    }

    // Add customers section
    if (data.customers.isNotEmpty) {
      buffer.writeln('MÜŞTERİLER (${data.customers.length} adet)');
      buffer.writeln('-' * 30);
      
      for (final customer in data.customers) {
        buffer.writeln('Ad: ${customer.ad}');
        buffer.writeln('Telefon: ${customer.telefon}');
        buffer.writeln('Kayıt Tarihi: ${customer.olusturmaTarihi.day}/${customer.olusturmaTarihi.month}/${customer.olusturmaTarihi.year}');
        buffer.writeln();
      }
    }

    // Add reports section
    if (data.reports.isNotEmpty) {
      buffer.writeln('RAPORLAR (${data.reports.length} adet)');
      buffer.writeln('-' * 30);
      
      for (final report in data.reports) {
        buffer.writeln('Dönem: ${report.formattedPeriod}');
        buffer.writeln('Stok Değeri: ${report.formattedTotalStockValue}');
        buffer.writeln('Satış Sayısı: ${report.formattedMonthlySalesCount}');
        buffer.writeln('Kar: ${report.formattedMonthlyProfit}');
        buffer.writeln();
      }
    }

    return buffer.toString();
  }

  String _generateJSONContent(ExportData data) {
    final exportMap = {
      'exportDate': data.exportDate.toIso8601String(),
      'galleryId': data.galleryId,
      'format': data.format.toString(),
      'vehicles': data.vehicles.map((vehicle) => {
        'id': vehicle.id,
        'plaka': vehicle.plaka,
        'marka': vehicle.marka,
        'model': vehicle.model,
        'modelYili': vehicle.modelYili,
        'alisFiyati': vehicle.alisFiyati,
        'satisFiyati': vehicle.satisFiyati,
        'durum': vehicle.durum.toString(),
        'alisTarihi': vehicle.alisTarihi.toIso8601String(),
        'toplamMaliyet': vehicle.toplamMaliyet,
        'netKar': vehicle.netKar,
        'stokYasi': vehicle.stokYasi,
      }).toList(),
      'customers': data.customers.map((customer) => {
        'id': customer.id,
        'ad': customer.ad,
        'telefon': customer.telefon,
        'olusturmaTarihi': customer.olusturmaTarihi.toIso8601String(),
      }).toList(),
      'reports': data.reports.map((report) => {
        'year': report.year,
        'month': report.month,
        'totalStockValue': report.totalStockValue,
        'monthlySalesCount': report.monthlySalesCount,
        'monthlyProfit': report.monthlyProfit,
        'calculationDate': report.calculationDate.toIso8601String(),
      }).toList(),
    };

    return jsonEncode(exportMap);
  }

  Future<String> _saveToFile(String content, String filename) async {
    final directory = Directory('exports');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final file = File('${directory.path}/$filename');
    await file.writeAsString(content);
    return file.path;
  }

  Future<List<Vehicle>> _getVehiclesForExport(ExportConfig config) async {
    final vehiclesResult = await vehicleRepository.getAll();
    
    return vehiclesResult.fold(
      (failure) => <Vehicle>[],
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

  Future<List<Customer>> _getCustomersForExport(ExportConfig config) async {
    final customersResult = await customerRepository.getAll();
    
    return customersResult.fold(
      (failure) => <Customer>[],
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

  Map<String, dynamic> _configToMap(ExportConfig config) {
    return {
      'format': config.format.toString(),
      'includeVehicles': config.includeVehicles,
      'includeCustomers': config.includeCustomers,
      'includeReports': config.includeReports,
      'includeImages': config.includeImages,
      'dateRange': config.dateRange != null ? {
        'startDate': config.dateRange!.startDate.toIso8601String(),
        'endDate': config.dateRange!.endDate.toIso8601String(),
      } : null,
      'vehicleStatusFilter': config.vehicleStatusFilter?.map((status) => status.toString()).toList(),
    };
  }
}