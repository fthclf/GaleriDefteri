import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/local_storage/local_storage_service.dart';
import '../../../../core/local_storage/hive_models.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';

class LocalVehicleRepository implements VehicleRepository {
  final String _galleryId;

  LocalVehicleRepository({
    required String galleryId,
  }) : _galleryId = galleryId;

  @override
  Future<Either<Failure, List<Vehicle>>> getAll() async {
    try {
      final box = LocalStorageService.vehiclesBox;
      final localVehicles = box.values
          .where((v) => v.galleryId == _galleryId && !v.isDeleted)
          .toList();
      
      final vehicles = localVehicles.map((v) => v.toDomain()).toList();
      return Right(vehicles);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle?>> getById(String id) async {
    try {
      final box = LocalStorageService.vehiclesBox;
      final localVehicle = box.get(id);
      
      if (localVehicle == null || localVehicle.isDeleted || localVehicle.galleryId != _galleryId) {
        return const Right(null);
      }
      
      return Right(localVehicle.toDomain());
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle>> create(Vehicle vehicle) async {
    try {
      // Validate required fields
      Vehicle.validateRequired(
        plaka: vehicle.plaka,
        marka: vehicle.marka,
        model: vehicle.model,
        modelYili: vehicle.modelYili,
        alisFiyati: vehicle.alisFiyati,
      );

      final box = LocalStorageService.vehiclesBox;
      final localVehicle = LocalVehicle.fromDomain(vehicle, needsSync: true);
      
      await box.put(vehicle.id, localVehicle);
      
      // Add to sync queue
      await LocalStorageService.addToSyncQueue(
        'create',
        'vehicle',
        vehicle.id,
        _vehicleToMap(vehicle),
      );
      
      return Right(vehicle);
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle>> update(Vehicle vehicle) async {
    try {
      // Validate required fields
      Vehicle.validateRequired(
        plaka: vehicle.plaka,
        marka: vehicle.marka,
        model: vehicle.model,
        modelYili: vehicle.modelYili,
        alisFiyati: vehicle.alisFiyati,
      );

      final box = LocalStorageService.vehiclesBox;
      final localVehicle = LocalVehicle.fromDomain(vehicle, needsSync: true);
      
      await box.put(vehicle.id, localVehicle);
      
      // Add to sync queue
      await LocalStorageService.addToSyncQueue(
        'update',
        'vehicle',
        vehicle.id,
        _vehicleToMap(vehicle),
      );
      
      return Right(vehicle);
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> delete(String id) async {
    try {
      final box = LocalStorageService.vehiclesBox;
      final localVehicle = box.get(id);
      
      if (localVehicle == null || localVehicle.galleryId != _galleryId) {
        return Left(ValidationFailure('Araç bulunamadı'));
      }
      
      // Mark as deleted instead of actually deleting
      localVehicle.isDeleted = true;
      localVehicle.needsSync = true;
      localVehicle.lastModified = DateTime.now();
      
      await localVehicle.save();
      
      // Add to sync queue
      await LocalStorageService.addToSyncQueue(
        'delete',
        'vehicle',
        id,
        {'id': id},
      );
      
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Stream<Either<Failure, List<Vehicle>>> watchAll() {
    try {
      final box = LocalStorageService.vehiclesBox;
      return box.watch().map((_) {
        try {
          final localVehicles = box.values
              .where((v) => v.galleryId == _galleryId && !v.isDeleted)
              .toList();
          
          final vehicles = localVehicles.map((v) => v.toDomain()).toList();
          return Right(vehicles);
        } catch (e) {
          return Left(CacheFailure());
        }
      });
    } catch (e) {
      return Stream.value(Left(CacheFailure()));
    }
  }

  @override
  Stream<Either<Failure, Vehicle?>> watchById(String id) {
    try {
      final box = LocalStorageService.vehiclesBox;
      return box.watch(key: id).map((_) {
        try {
          final localVehicle = box.get(id);
          
          if (localVehicle == null || localVehicle.isDeleted || localVehicle.galleryId != _galleryId) {
            return const Right(null);
          }
          
          return Right(localVehicle.toDomain());
        } catch (e) {
          return Left(CacheFailure());
        }
      });
    } catch (e) {
      return Stream.value(Left(CacheFailure()));
    }
  }

  @override
  Future<Either<Failure, bool>> exists(String id) async {
    try {
      final box = LocalStorageService.vehiclesBox;
      final localVehicle = box.get(id);
      
      final exists = localVehicle != null && 
                    !localVehicle.isDeleted && 
                    localVehicle.galleryId == _galleryId;
      
      return Right(exists);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, int>> count() async {
    try {
      final box = LocalStorageService.vehiclesBox;
      final count = box.values
          .where((v) => v.galleryId == _galleryId && !v.isDeleted)
          .length;
      
      return Right(count);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getByStatus(VehicleStatus status) async {
    try {
      final allResult = await getAll();
      return allResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          final filtered = vehicles.where((v) => v.durum == status).toList();
          return Right(filtered);
        },
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getSortedByPurchaseDate() async {
    try {
      final allResult = await getAll();
      return allResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          final sorted = List<Vehicle>.from(vehicles);
          sorted.sort((a, b) => b.alisTarihi.compareTo(a.alisTarihi));
          return Right(sorted);
        },
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }
  @override
  Future<Either<Failure, List<Vehicle>>> getOlderThan(int days) async {
    try {
      final allResult = await getByStatus(VehicleStatus.stokta);
      return allResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          final filtered = vehicles.where((v) => v.isOlderThan(days)).toList();
          return Right(filtered);
        },
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getByStockAgeRange(int minDays, int maxDays) async {
    try {
      final allResult = await getByStatus(VehicleStatus.stokta);
      return allResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          final filtered = vehicles.where((v) {
            final age = v.stokYasi;
            return age >= minDays && age <= maxDays;
          }).toList();
          return Right(filtered);
        },
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Vehicle>>> search(String query) async {
    try {
      final allResult = await getAll();
      return allResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          final searchQuery = query.toLowerCase();
          final filtered = vehicles.where((vehicle) {
            return vehicle.plaka.toLowerCase().contains(searchQuery) ||
                   vehicle.marka.toLowerCase().contains(searchQuery) ||
                   vehicle.model.toLowerCase().contains(searchQuery);
          }).toList();
          return Right(filtered);
        },
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle>> addExpense(String vehicleId, Expense expense) async {
    try {
      final vehicleResult = await getById(vehicleId);
      return await vehicleResult.fold(
        (failure) async => Left(failure),
        (vehicle) async {
          if (vehicle == null) {
            return Left(ValidationFailure('Araç bulunamadı'));
          }

          // Validate expense
          Expense.validateRequired(
            vehicleId: expense.vehicleId,
            aciklama: expense.aciklama,
            amount: expense.amount,
          );

          final updatedExpenses = List<Expense>.from(vehicle.masraflar);
          updatedExpenses.add(expense);

          final updatedVehicle = vehicle.copyWith(masraflar: updatedExpenses);
          return await update(updatedVehicle);
        },
      );
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle>> updateExpense(String vehicleId, Expense expense) async {
    try {
      final vehicleResult = await getById(vehicleId);
      return await vehicleResult.fold(
        (failure) async => Left(failure),
        (vehicle) async {
          if (vehicle == null) {
            return Left(ValidationFailure('Araç bulunamadı'));
          }

          final updatedExpenses = vehicle.masraflar.map((e) {
            return e.id == expense.id ? expense : e;
          }).toList();

          final updatedVehicle = vehicle.copyWith(masraflar: updatedExpenses);
          return await update(updatedVehicle);
        },
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle>> removeExpense(String vehicleId, String expenseId) async {
    try {
      final vehicleResult = await getById(vehicleId);
      return await vehicleResult.fold(
        (failure) async => Left(failure),
        (vehicle) async {
          if (vehicle == null) {
            return Left(ValidationFailure('Araç bulunamadı'));
          }

          final updatedExpenses = vehicle.masraflar.where((e) => e.id != expenseId).toList();
          final updatedVehicle = vehicle.copyWith(masraflar: updatedExpenses);
          return await update(updatedVehicle);
        },
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Expense>>> getVehicleExpenses(String vehicleId) async {
    try {
      final vehicleResult = await getById(vehicleId);
      return vehicleResult.fold(
        (failure) => Left(failure),
        (vehicle) {
          if (vehicle == null) {
            return Left(ValidationFailure('Araç bulunamadı'));
          }
          return Right(vehicle.masraflar);
        },
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, double>> getTotalStockValue() async {
    try {
      final vehiclesResult = await getByStatus(VehicleStatus.stokta);
      return vehiclesResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          final totalValue = vehicles.fold<double>(
            0.0,
            (sum, vehicle) => sum + vehicle.toplamMaliyet,
          );
          return Right(totalValue);
        },
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getSoldInMonth(int year, int month) async {
    try {
      final allResult = await getByStatus(VehicleStatus.satildi);
      return allResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          // Note: For local storage, we don't have sale date, so we use alisTarihi as approximation
          // This should be improved when sync with Firebase is implemented
          final filtered = vehicles.where((vehicle) {
            return vehicle.alisTarihi.year == year && vehicle.alisTarihi.month == month;
          }).toList();
          return Right(filtered);
        },
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, double>> getMonthlyProfit(int year, int month) async {
    try {
      final soldVehiclesResult = await getSoldInMonth(year, month);
      return soldVehiclesResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          final totalProfit = vehicles.fold<double>(
            0.0,
            (sum, vehicle) => sum + (vehicle.netKar ?? 0.0),
          );
          return Right(totalProfit);
        },
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, int>> getMonthlySalesCount(int year, int month) async {
    try {
      final soldVehiclesResult = await getSoldInMonth(year, month);
      return soldVehiclesResult.fold(
        (failure) => Left(failure),
        (vehicles) => Right(vehicles.length),
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> canTransitionStatus(String vehicleId, VehicleStatus newStatus) async {
    try {
      final vehicleResult = await getById(vehicleId);
      return vehicleResult.fold(
        (failure) => Left(failure),
        (vehicle) {
          if (vehicle == null) {
            return Left(ValidationFailure('Araç bulunamadı'));
          }
          return Right(vehicle.canTransitionTo(newStatus));
        },
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle>> updateStatus(String vehicleId, VehicleStatus newStatus, {double? satisFiyati}) async {
    try {
      final vehicleResult = await getById(vehicleId);
      return await vehicleResult.fold(
        (failure) async => Left(failure),
        (vehicle) async {
          if (vehicle == null) {
            return Left(ValidationFailure('Araç bulunamadı'));
          }

          if (!vehicle.canTransitionTo(newStatus)) {
            return Left(ValidationFailure('Geçersiz durum değişikliği'));
          }

          final updatedVehicle = vehicle.copyWith(
            durum: newStatus,
            satisFiyati: satisFiyati ?? vehicle.satisFiyati,
          );

          // Validate sold status
          if (newStatus == VehicleStatus.satildi) {
            try {
              updatedVehicle.validateSoldStatus(satisFiyati);
            } on ArgumentError catch (e) {
              return Left(ValidationFailure(e.message));
            }
          }

          return await update(updatedVehicle);
        },
      );
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Stream<Either<Failure, List<Vehicle>>> watchByStatus(VehicleStatus status) {
    try {
      return watchAll().map((result) {
        return result.fold(
          (failure) => Left(failure),
          (vehicles) {
            final filtered = vehicles.where((v) => v.durum == status).toList();
            return Right(filtered);
          },
        );
      });
    } catch (e) {
      return Stream.value(Left(CacheFailure()));
    }
  }

  @override
  Stream<Either<Failure, List<Vehicle>>> watchStockAgeWarnings() {
    try {
      return watchByStatus(VehicleStatus.stokta).map((result) {
        return result.fold(
          (failure) => Left(failure),
          (vehicles) {
            final warningVehicles = vehicles.where((v) => v.stockAgeWarningLevel > 0).toList();
            return Right(warningVehicles);
          },
        );
      });
    } catch (e) {
      return Stream.value(Left(CacheFailure()));
    }
  }

  // Helper methods
  Map<String, dynamic> _vehicleToMap(Vehicle vehicle) {
    return {
      'id': vehicle.id,
      'plaka': vehicle.plaka,
      'marka': vehicle.marka,
      'model': vehicle.model,
      'modelYili': vehicle.modelYili,
      'alisFiyati': vehicle.alisFiyati,
      'satisFiyati': vehicle.satisFiyati,
      'alisTarihi': vehicle.alisTarihi.toIso8601String(),
      'durum': vehicle.durum.name,
      'notlar': vehicle.notlar,
      'fotograflar': vehicle.fotograflar,
      'galleryId': vehicle.galleryId,
      'masraflar': vehicle.masraflar.map((e) => {
        'id': e.id,
        'vehicleId': e.vehicleId,
        'aciklama': e.aciklama,
        'amount': e.amount,
        'tarih': e.tarih.toIso8601String(),
        'tur': e.tur.name,
      }).toList(),
    };
  }
}