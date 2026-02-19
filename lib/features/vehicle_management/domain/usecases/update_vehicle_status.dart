import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class UpdateVehicleStatus {
  final VehicleRepository repository;

  UpdateVehicleStatus(this.repository);

  Future<Either<Failure, Vehicle>> call(UpdateVehicleStatusParams params) async {
    try {
      // Validate status transition
      final canTransitionResult = await repository.canTransitionStatus(params.vehicleId, params.newStatus);
      
      return await canTransitionResult.fold(
        (failure) async => Left(failure),
        (canTransition) async {
          if (!canTransition) {
            return Left(ValidationFailure('Geçersiz durum değişikliği'));
          }

          // If transitioning to sold, validate sale price
          if (params.newStatus == VehicleStatus.satildi) {
            if (params.satisFiyati == null || params.satisFiyati! <= 0) {
              return Left(ValidationFailure('Satıldı durumundaki araç için geçerli satış fiyatı gerekli'));
            }
          }

          return await repository.updateStatus(
            params.vehicleId,
            params.newStatus,
            satisFiyati: params.satisFiyati,
          );
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}

class UpdateVehicleStatusParams {
  final String vehicleId;
  final VehicleStatus newStatus;
  final double? satisFiyati;

  UpdateVehicleStatusParams({
    required this.vehicleId,
    required this.newStatus,
    this.satisFiyati,
  });
}