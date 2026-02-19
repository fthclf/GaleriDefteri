import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class UpdateVehicle {
  final VehicleRepository repository;

  UpdateVehicle(this.repository);

  Future<Either<Failure, Vehicle>> call(UpdateVehicleParams params) async {
    try {
      // Get existing vehicle
      final existingResult = await repository.getById(params.id);
      
      return await existingResult.fold(
        (failure) async => Left(failure),
        (existingVehicle) async {
          if (existingVehicle == null) {
            return Left(ValidationFailure('Araç bulunamadı'));
          }

          // Create updated vehicle with new values
          final updatedVehicle = existingVehicle.copyWith(
            plaka: params.plaka ?? existingVehicle.plaka,
            marka: params.marka ?? existingVehicle.marka,
            model: params.model ?? existingVehicle.model,
            modelYili: params.modelYili ?? existingVehicle.modelYili,
            alisFiyati: params.alisFiyati ?? existingVehicle.alisFiyati,
            satisFiyati: params.satisFiyati ?? existingVehicle.satisFiyati,
            masraflar: params.masraflar ?? existingVehicle.masraflar,
            notlar: params.notlar ?? existingVehicle.notlar,
            fotograflar: params.fotograflar ?? existingVehicle.fotograflar,
          );

          // Validate required fields
          Vehicle.validateRequired(
            plaka: updatedVehicle.plaka,
            marka: updatedVehicle.marka,
            model: updatedVehicle.model,
            modelYili: updatedVehicle.modelYili,
            alisFiyati: updatedVehicle.alisFiyati,
          );

          return await repository.update(updatedVehicle);
        },
      );
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    }
  }
}

class UpdateVehicleParams {
  final String id;
  final String? plaka;
  final String? marka;
  final String? model;
  final int? modelYili;
  final double? alisFiyati;
  final double? satisFiyati;
  final List<Expense>? masraflar;
  final String? notlar;
  final List<String>? fotograflar;

  UpdateVehicleParams({
    required this.id,
    this.plaka,
    this.marka,
    this.model,
    this.modelYili,
    this.alisFiyati,
    this.satisFiyati,
    this.masraflar,
    this.notlar,
    this.fotograflar,
  });
}