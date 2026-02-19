import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

/// Use case for comprehensive stock age tracking and alert management
class TrackStockAge {
  final VehicleRepository repository;

  TrackStockAge(this.repository);

  /// Gets comprehensive stock age tracking information
  Future<Either<Failure, StockAgeTrackingResult>> call() async {
    try {
      final stockVehiclesResult = await repository.getByStatus(VehicleStatus.stokta);
      
      return stockVehiclesResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          final tracking = _analyzeStockAge(vehicles);
          return Right(tracking);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Gets vehicles that need attention based on stock age
  Future<Either<Failure, List<StockAgeAlert>>> getStockAgeAlerts() async {
    try {
      final stockVehiclesResult = await repository.getByStatus(VehicleStatus.stokta);
      
      return stockVehiclesResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          final alerts = _generateStockAgeAlerts(vehicles);
          return Right(alerts);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Gets vehicles filtered by specific stock age criteria
  Future<Either<Failure, List<Vehicle>>> getVehiclesByAgeFilter(StockAgeFilter filter) async {
    try {
      switch (filter) {
        case StockAgeFilter.fresh:
          return await _getVehiclesByAgeRange(0, 30);
        case StockAgeFilter.aging:
          return await _getVehiclesByAgeRange(30, 60);
        case StockAgeFilter.warning:
          return await _getVehiclesByAgeRange(60, 90);
        case StockAgeFilter.critical:
          return await repository.getOlderThan(90);
        case StockAgeFilter.all:
          return await repository.getByStatus(VehicleStatus.stokta);
      }
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  Future<Either<Failure, List<Vehicle>>> _getVehiclesByAgeRange(int minDays, int maxDays) async {
    final stockVehiclesResult = await repository.getByStatus(VehicleStatus.stokta);
    
    return stockVehiclesResult.fold(
      (failure) => Left(failure),
      (vehicles) {
        final filteredVehicles = vehicles
            .where((vehicle) => vehicle.stokYasi >= minDays && vehicle.stokYasi < maxDays)
            .toList();
        return Right(filteredVehicles);
      },
    );
  }

  StockAgeTrackingResult _analyzeStockAge(List<Vehicle> vehicles) {
    final freshVehicles = vehicles.where((v) => v.stokYasi < 30).toList();
    final agingVehicles = vehicles.where((v) => v.stokYasi >= 30 && v.stokYasi < 60).toList();
    final warningVehicles = vehicles.where((v) => v.stokYasi >= 60 && v.stokYasi < 90).toList();
    final criticalVehicles = vehicles.where((v) => v.stokYasi >= 90).toList();

    final averageAge = vehicles.isNotEmpty
        ? vehicles.fold<int>(0, (sum, v) => sum + v.stokYasi) / vehicles.length
        : 0.0;

    final oldestVehicle = vehicles.isNotEmpty
        ? vehicles.reduce((a, b) => a.stokYasi > b.stokYasi ? a : b)
        : null;

    final newestVehicle = vehicles.isNotEmpty
        ? vehicles.reduce((a, b) => a.stokYasi < b.stokYasi ? a : b)
        : null;

    // Calculate total value by age category
    final freshValue = freshVehicles.fold<double>(0.0, (sum, v) => sum + v.toplamMaliyet);
    final agingValue = agingVehicles.fold<double>(0.0, (sum, v) => sum + v.toplamMaliyet);
    final warningValue = warningVehicles.fold<double>(0.0, (sum, v) => sum + v.toplamMaliyet);
    final criticalValue = criticalVehicles.fold<double>(0.0, (sum, v) => sum + v.toplamMaliyet);

    return StockAgeTrackingResult(
      totalVehicles: vehicles.length,
      freshVehicles: freshVehicles.length,
      agingVehicles: agingVehicles.length,
      warningVehicles: warningVehicles.length,
      criticalVehicles: criticalVehicles.length,
      averageStockAge: averageAge,
      oldestVehicle: oldestVehicle,
      newestVehicle: newestVehicle,
      freshValue: freshValue,
      agingValue: agingValue,
      warningValue: warningValue,
      criticalValue: criticalValue,
      totalStockValue: freshValue + agingValue + warningValue + criticalValue,
    );
  }

  List<StockAgeAlert> _generateStockAgeAlerts(List<Vehicle> vehicles) {
    final alerts = <StockAgeAlert>[];

    for (final vehicle in vehicles) {
      if (vehicle.stokYasi >= 90) {
        alerts.add(StockAgeAlert(
          vehicle: vehicle,
          alertType: StockAgeAlertType.critical,
          message: '${vehicle.plaka} - ${vehicle.stokYasi} gündür stokta! Acil satış gerekli.',
          priority: AlertPriority.high,
        ));
      } else if (vehicle.stokYasi >= 60) {
        alerts.add(StockAgeAlert(
          vehicle: vehicle,
          alertType: StockAgeAlertType.warning,
          message: '${vehicle.plaka} - ${vehicle.stokYasi} gündür stokta. Fiyat gözden geçirilmeli.',
          priority: AlertPriority.medium,
        ));
      }
    }

    // Sort alerts by priority and stock age
    alerts.sort((a, b) {
      final priorityComparison = b.priority.index.compareTo(a.priority.index);
      if (priorityComparison != 0) return priorityComparison;
      return b.vehicle.stokYasi.compareTo(a.vehicle.stokYasi);
    });

    return alerts;
  }
}

/// Comprehensive stock age tracking result
class StockAgeTrackingResult {
  final int totalVehicles;
  final int freshVehicles;      // 0-29 days
  final int agingVehicles;      // 30-59 days
  final int warningVehicles;    // 60-89 days
  final int criticalVehicles;   // 90+ days
  final double averageStockAge;
  final Vehicle? oldestVehicle;
  final Vehicle? newestVehicle;
  final double freshValue;
  final double agingValue;
  final double warningValue;
  final double criticalValue;
  final double totalStockValue;

  const StockAgeTrackingResult({
    required this.totalVehicles,
    required this.freshVehicles,
    required this.agingVehicles,
    required this.warningVehicles,
    required this.criticalVehicles,
    required this.averageStockAge,
    required this.oldestVehicle,
    required this.newestVehicle,
    required this.freshValue,
    required this.agingValue,
    required this.warningValue,
    required this.criticalValue,
    required this.totalStockValue,
  });

  /// Returns percentage of vehicles in each category
  double get freshPercentage => totalVehicles > 0 ? (freshVehicles / totalVehicles) * 100 : 0;
  double get agingPercentage => totalVehicles > 0 ? (agingVehicles / totalVehicles) * 100 : 0;
  double get warningPercentage => totalVehicles > 0 ? (warningVehicles / totalVehicles) * 100 : 0;
  double get criticalPercentage => totalVehicles > 0 ? (criticalVehicles / totalVehicles) * 100 : 0;

  /// Returns overall stock health score (0-100)
  double get stockHealthScore {
    if (totalVehicles == 0) return 100;
    
    final freshScore = freshPercentage * 1.0;
    final agingScore = agingPercentage * 0.7;
    final warningScore = warningPercentage * 0.3;
    final criticalScore = criticalPercentage * 0.0;
    
    return freshScore + agingScore + warningScore + criticalScore;
  }

  /// Returns stock health status in Turkish
  String get stockHealthStatus {
    final score = stockHealthScore;
    if (score >= 80) return 'Mükemmel';
    if (score >= 60) return 'İyi';
    if (score >= 40) return 'Orta';
    if (score >= 20) return 'Kötü';
    return 'Kritik';
  }
}

/// Stock age alert for vehicles needing attention
class StockAgeAlert {
  final Vehicle vehicle;
  final StockAgeAlertType alertType;
  final String message;
  final AlertPriority priority;

  const StockAgeAlert({
    required this.vehicle,
    required this.alertType,
    required this.message,
    required this.priority,
  });
}

enum StockAgeFilter {
  all,      // All vehicles in stock
  fresh,    // 0-29 days
  aging,    // 30-59 days
  warning,  // 60-89 days
  critical, // 90+ days
}

enum StockAgeAlertType {
  warning,  // 60-89 days
  critical, // 90+ days
}

enum AlertPriority {
  low,
  medium,
  high,
}