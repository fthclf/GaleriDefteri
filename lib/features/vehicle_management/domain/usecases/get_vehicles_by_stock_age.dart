import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class GetVehiclesByStockAge {
  final VehicleRepository repository;

  GetVehiclesByStockAge(this.repository);

  Future<Either<Failure, List<Vehicle>>> call(GetVehiclesByStockAgeParams params) async {
    try {
      switch (params.filter) {
        case StockAgeFilter.olderThan30Days:
          return await repository.getOlderThan(30);
        case StockAgeFilter.olderThan60Days:
          return await repository.getOlderThan(60);
        case StockAgeFilter.olderThan90Days:
          return await repository.getOlderThan(90);
        case StockAgeFilter.between30And60Days:
          return await repository.getByStockAgeRange(30, 60);
        case StockAgeFilter.between60And90Days:
          return await repository.getByStockAgeRange(60, 90);
        case StockAgeFilter.over90Days:
          return await repository.getByStockAgeRange(90, 999);
        case StockAgeFilter.warningLevel:
          return await _getWarningLevelVehicles();
        case StockAgeFilter.criticalLevel:
          return await _getCriticalLevelVehicles();
        case StockAgeFilter.fresh:
          return await _getFreshVehicles();
        case StockAgeFilter.needsAttention:
          return await _getVehiclesNeedingAttention();
      }
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  Future<Either<Failure, List<Vehicle>>> _getWarningLevelVehicles() async {
    final stockVehiclesResult = await repository.getByStatus(VehicleStatus.stokta);
    
    return stockVehiclesResult.fold(
      (failure) => Left(failure),
      (vehicles) {
        final warningVehicles = vehicles
            .where((vehicle) => vehicle.stockAgeWarningLevel == 1)
            .toList();
        return Right(warningVehicles);
      },
    );
  }

  Future<Either<Failure, List<Vehicle>>> _getCriticalLevelVehicles() async {
    final stockVehiclesResult = await repository.getByStatus(VehicleStatus.stokta);
    
    return stockVehiclesResult.fold(
      (failure) => Left(failure),
      (vehicles) {
        final criticalVehicles = vehicles
            .where((vehicle) => vehicle.stockAgeWarningLevel == 2)
            .toList();
        return Right(criticalVehicles);
      },
    );
  }

  Future<Either<Failure, List<Vehicle>>> _getFreshVehicles() async {
    final stockVehiclesResult = await repository.getByStatus(VehicleStatus.stokta);
    
    return stockVehiclesResult.fold(
      (failure) => Left(failure),
      (vehicles) {
        final freshVehicles = vehicles
            .where((vehicle) => vehicle.stokYasi < 30)
            .toList();
        return Right(freshVehicles);
      },
    );
  }

  Future<Either<Failure, List<Vehicle>>> _getVehiclesNeedingAttention() async {
    final stockVehiclesResult = await repository.getByStatus(VehicleStatus.stokta);
    
    return stockVehiclesResult.fold(
      (failure) => Left(failure),
      (vehicles) {
        final needsAttention = vehicles
            .where((vehicle) => vehicle.stockAgeWarningLevel > 0)
            .toList();
        // Sort by stock age descending (oldest first)
        needsAttention.sort((a, b) => b.stokYasi.compareTo(a.stokYasi));
        return Right(needsAttention);
      },
    );
  }
}

class GetVehiclesByStockAgeParams {
  final StockAgeFilter filter;

  GetVehiclesByStockAgeParams({
    required this.filter,
  });
}

enum StockAgeFilter {
  olderThan30Days,
  olderThan60Days,
  olderThan90Days,
  between30And60Days,
  between60And90Days,
  over90Days,
  warningLevel,
  criticalLevel,
  fresh,              // New: vehicles less than 30 days old
  needsAttention,     // New: vehicles with warning or critical age
}