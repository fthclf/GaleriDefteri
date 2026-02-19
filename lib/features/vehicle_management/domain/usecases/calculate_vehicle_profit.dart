import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

/// Use case for calculating vehicle profit with enhanced loss handling
class CalculateVehicleProfit {
  final VehicleRepository repository;

  CalculateVehicleProfit(this.repository);

  /// Calculates profit for a specific vehicle
  Future<Either<Failure, VehicleProfitResult>> call(String vehicleId) async {
    try {
      final vehicleResult = await repository.getById(vehicleId);
      
      return vehicleResult.fold(
        (failure) => Left(failure),
        (vehicle) {
          if (vehicle == null) {
            return Left(ServerFailure());
          }
          
          final totalCost = _calculateTotalCost(vehicle);
          final profit = _calculateNetProfit(vehicle, totalCost);
          final profitMargin = _calculateProfitMargin(vehicle, totalCost, profit);
          
          return Right(VehicleProfitResult(
            vehicleId: vehicleId,
            totalCost: totalCost,
            salePrice: vehicle.satisFiyati,
            netProfit: profit,
            profitMargin: profitMargin,
            isLoss: profit != null && profit < 0,
            isProfitable: profit != null && profit > 0,
            canCalculateProfit: vehicle.satisFiyati != null,
          ));
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Calculates total cost (purchase price + all expenses)
  double _calculateTotalCost(Vehicle vehicle) {
    return vehicle.alisFiyati + vehicle.masraflar.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  /// Calculates net profit (sale price - total cost)
  double? _calculateNetProfit(Vehicle vehicle, double totalCost) {
    if (vehicle.satisFiyati == null) return null;
    return vehicle.satisFiyati! - totalCost;
  }

  /// Calculates profit margin percentage
  double? _calculateProfitMargin(Vehicle vehicle, double totalCost, double? profit) {
    if (profit == null || vehicle.satisFiyati == null || vehicle.satisFiyati == 0) return null;
    return (profit / vehicle.satisFiyati!) * 100;
  }
}

/// Result object for vehicle profit calculations
class VehicleProfitResult {
  final String vehicleId;
  final double totalCost;
  final double? salePrice;
  final double? netProfit;
  final double? profitMargin;
  final bool isLoss;
  final bool isProfitable;
  final bool canCalculateProfit;

  const VehicleProfitResult({
    required this.vehicleId,
    required this.totalCost,
    required this.salePrice,
    required this.netProfit,
    required this.profitMargin,
    required this.isLoss,
    required this.isProfitable,
    required this.canCalculateProfit,
  });

  /// Returns formatted profit display text in Turkish
  String get formattedProfitDisplay {
    if (!canCalculateProfit) {
      return 'Satış fiyatı girilmemiş';
    }
    
    if (isLoss) {
      return 'Zarar: ${netProfit!.abs().toStringAsFixed(2)} TL';
    } else if (isProfitable) {
      return 'Kar: ${netProfit!.toStringAsFixed(2)} TL';
    } else {
      return 'Başabaş: 0.00 TL';
    }
  }

  /// Returns formatted profit margin display
  String get formattedProfitMarginDisplay {
    if (profitMargin == null) return 'Hesaplanamıyor';
    
    if (isLoss) {
      return 'Zarar Marjı: %${profitMargin!.abs().toStringAsFixed(1)}';
    } else {
      return 'Kar Marjı: %${profitMargin!.toStringAsFixed(1)}';
    }
  }

  /// Returns color indicator for UI display
  ProfitColorIndicator get colorIndicator {
    if (!canCalculateProfit) return ProfitColorIndicator.neutral;
    if (isLoss) return ProfitColorIndicator.loss;
    if (isProfitable) return ProfitColorIndicator.profit;
    return ProfitColorIndicator.breakeven;
  }
}

enum ProfitColorIndicator {
  profit,    // Green - positive profit
  loss,      // Red - negative profit (loss)
  breakeven, // Yellow - zero profit
  neutral,   // Gray - cannot calculate
}