import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class GetVehicles {
  final VehicleRepository repository;

  GetVehicles(this.repository);

  Future<Either<Failure, List<Vehicle>>> call(GetVehiclesParams params) async {
    try {
      switch (params.sortBy) {
        case VehicleSortBy.purchaseDate:
          return await repository.getSortedByPurchaseDate();
        case VehicleSortBy.status:
          if (params.status != null) {
            return await repository.getByStatus(params.status!);
          }
          return await repository.getAll();
        case VehicleSortBy.stockAge:
          if (params.stockAgeFilter != null) {
            return await _getByStockAgeFilter(params.stockAgeFilter!);
          }
          return await repository.getAll();
        case VehicleSortBy.none:
        default:
          return await repository.getAll();
      }
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  Future<Either<Failure, List<Vehicle>>> _getByStockAgeFilter(StockAgeFilter filter) async {
    switch (filter) {
      case StockAgeFilter.thirtyDays:
        return await repository.getOlderThan(30);
      case StockAgeFilter.sixtyDays:
        return await repository.getOlderThan(60);
      case StockAgeFilter.ninetyDays:
        return await repository.getOlderThan(90);
      case StockAgeFilter.thirtyToSixtyDays:
        return await repository.getByStockAgeRange(30, 60);
      case StockAgeFilter.sixtyToNinetyDays:
        return await repository.getByStockAgeRange(60, 90);
      case StockAgeFilter.overNinetyDays:
        return await repository.getByStockAgeRange(90, 999);
    }
  }
}

class GetVehiclesParams {
  final VehicleSortBy sortBy;
  final VehicleStatus? status;
  final StockAgeFilter? stockAgeFilter;

  GetVehiclesParams({
    this.sortBy = VehicleSortBy.purchaseDate,
    this.status,
    this.stockAgeFilter,
  });
}

enum VehicleSortBy {
  none,
  purchaseDate,
  status,
  stockAge,
}

enum StockAgeFilter {
  thirtyDays,
  sixtyDays,
  ninetyDays,
  thirtyToSixtyDays,
  sixtyToNinetyDays,
  overNinetyDays,
}