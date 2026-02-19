import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class CreateVehicle {
  final VehicleRepository repository;

  CreateVehicle(this.repository);

  Future<Either<Failure, Vehicle>> call(CreateVehicleParams params) async {
    try {
      // Validate required fields
      Vehicle.validateRequired(
        plaka: params.plaka,
        marka: params.marka,
        model: params.model,
        modelYili: params.modelYili,
        alisFiyati: params.alisFiyati,
      );

      // Create vehicle with default values
      final vehicle = Vehicle(
        id: params.id,
        plaka: params.plaka,
        marka: params.marka,
        model: params.model,
        modelYili: params.modelYili,
        alisFiyati: params.alisFiyati,
        satisFiyati: params.satisFiyati,
        masraflar: params.masraflar ?? [],
        alisTarihi: DateTime.now(), // Auto-set to current timestamp
        durum: VehicleStatus.stokta, // Auto-set to "Stokta"
        notlar: params.notlar,
        fotograflar: params.fotograflar ?? [],
        galleryId: params.galleryId,
      );

      return await repository.create(vehicle);
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    }
  }
}

class CreateVehicleParams {
  final String id;
  final String plaka;
  final String marka;
  final String model;
  final int modelYili;
  final double alisFiyati;
  final double? satisFiyati;
  final List<Expense>? masraflar;
  final String? notlar;
  final List<String>? fotograflar;
  final String galleryId;

  CreateVehicleParams({
    required this.id,
    required this.plaka,
    required this.marka,
    required this.model,
    required this.modelYili,
    required this.alisFiyati,
    this.satisFiyati,
    this.masraflar,
    this.notlar,
    this.fotograflar,
    required this.galleryId,
  });
}