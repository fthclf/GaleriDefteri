import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class SearchVehicles {
  final VehicleRepository repository;

  SearchVehicles(this.repository);

  Future<Either<Failure, List<Vehicle>>> call(SearchVehiclesParams params) async {
    try {
      if (params.query.trim().isEmpty) {
        // Return all vehicles if query is empty
        return await repository.getSortedByPurchaseDate();
      }

      // Search by plaka, marka, or model
      final searchResult = await repository.search(params.query);
      
      return searchResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          // Apply additional filters if specified
          var filteredVehicles = vehicles;

          if (params.status != null) {
            filteredVehicles = filteredVehicles
                .where((vehicle) => vehicle.durum == params.status)
                .toList();
          }

          if (params.stockAgeFilter != null) {
            filteredVehicles = _applyStockAgeFilter(filteredVehicles, params.stockAgeFilter!);
          }

          // Sort results by purchase date (newest first)
          filteredVehicles.sort((a, b) => b.alisTarihi.compareTo(a.alisTarihi));

          return Right(filteredVehicles);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  List<Vehicle> _applyStockAgeFilter(List<Vehicle> vehicles, StockAgeFilter filter) {
    switch (filter) {
      case StockAgeFilter.thirtyDays:
        return vehicles.where((v) => v.stokYasi > 30).toList();
      case StockAgeFilter.sixtyDays:
        return vehicles.where((v) => v.stokYasi > 60).toList();
      case StockAgeFilter.ninetyDays:
        return vehicles.where((v) => v.stokYasi > 90).toList();
      case StockAgeFilter.thirtyToSixtyDays:
        return vehicles.where((v) => v.stokYasi >= 30 && v.stokYasi <= 60).toList();
      case StockAgeFilter.sixtyToNinetyDays:
        return vehicles.where((v) => v.stokYasi >= 60 && v.stokYasi <= 90).toList();
      case StockAgeFilter.overNinetyDays:
        return vehicles.where((v) => v.stokYasi > 90).toList();
    }
  }
}

class SearchVehiclesParams {
  final String query;
  final VehicleStatus? status;
  final StockAgeFilter? stockAgeFilter;

  SearchVehiclesParams({
    required this.query,
    this.status,
    this.stockAgeFilter,
  });
}

enum StockAgeFilter {
  thirtyDays,
  sixtyDays,
  ninetyDays,
  thirtyToSixtyDays,
  sixtyToNinetyDays,
  overNinetyDays,
}