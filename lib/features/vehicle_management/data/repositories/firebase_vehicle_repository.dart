import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';

class FirebaseVehicleRepository implements VehicleRepository {
  final FirebaseFirestore _firestore;
  final NetworkInfo _networkInfo;
  final String _galleryId;

  FirebaseVehicleRepository({
    required FirebaseFirestore firestore,
    required NetworkInfo networkInfo,
    required String galleryId,
  })  : _firestore = firestore,
        _networkInfo = networkInfo,
        _galleryId = galleryId;

  CollectionReference get _vehiclesCollection =>
      _firestore.collection('galleries').doc(_galleryId).collection('vehicles');

  CollectionReference get _expensesCollection =>
      _firestore.collection('galleries').doc(_galleryId).collection('expenses');

  @override
  Future<Either<Failure, List<Vehicle>>> getAll() async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _vehiclesCollection.get();
      final vehicles = await _mapDocumentsToVehicles(querySnapshot.docs);
      return Right(vehicles);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle?>> getById(String id) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final doc = await _vehiclesCollection.doc(id).get();
      if (!doc.exists) {
        return const Right(null);
      }

      final vehicle = await _mapDocumentToVehicle(doc);
      return Right(vehicle);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle>> create(Vehicle vehicle) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      // Validate required fields
      Vehicle.validateRequired(
        plaka: vehicle.plaka,
        marka: vehicle.marka,
        model: vehicle.model,
        modelYili: vehicle.modelYili,
        alisFiyati: vehicle.alisFiyati,
      );

      final vehicleData = _vehicleToMap(vehicle);
      await _vehiclesCollection.doc(vehicle.id).set(vehicleData);

      // Create expenses if any
      for (final expense in vehicle.masraflar) {
        await _expensesCollection.doc(expense.id).set(_expenseToMap(expense));
      }

      return Right(vehicle);
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle>> update(Vehicle vehicle) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      // Validate required fields
      Vehicle.validateRequired(
        plaka: vehicle.plaka,
        marka: vehicle.marka,
        model: vehicle.model,
        modelYili: vehicle.modelYili,
        alisFiyati: vehicle.alisFiyati,
      );

      final vehicleData = _vehicleToMap(vehicle);
      await _vehiclesCollection.doc(vehicle.id).update(vehicleData);

      return Right(vehicle);
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, void>> delete(String id) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      // Delete vehicle and all its expenses in a batch
      final batch = _firestore.batch();
      
      // Delete vehicle
      batch.delete(_vehiclesCollection.doc(id));
      
      // Delete all expenses for this vehicle
      final expensesQuery = await _expensesCollection
          .where('vehicleId', isEqualTo: id)
          .get();
      
      for (final doc in expensesQuery.docs) {
        batch.delete(doc.reference);
      }
      
      await batch.commit();
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Stream<Either<Failure, List<Vehicle>>> watchAll() {
    try {
      return _vehiclesCollection.snapshots().asyncMap((snapshot) async {
        try {
          final vehicles = await _mapDocumentsToVehicles(snapshot.docs);
          return Right(vehicles);
        } catch (e) {
          return Left(ServerFailure());
        }
      });
    } catch (e) {
      return Stream.value(Left(ServerFailure()));
    }
  }

  @override
  Stream<Either<Failure, Vehicle?>> watchById(String id) {
    try {
      return _vehiclesCollection.doc(id).snapshots().asyncMap((snapshot) async {
        try {
          if (!snapshot.exists) {
            return const Right(null);
          }
          final vehicle = await _mapDocumentToVehicle(snapshot);
          return Right(vehicle);
        } catch (e) {
          return Left(ServerFailure());
        }
      });
    } catch (e) {
      return Stream.value(Left(ServerFailure()));
    }
  }

  @override
  Future<Either<Failure, bool>> exists(String id) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final doc = await _vehiclesCollection.doc(id).get();
      return Right(doc.exists);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, int>> count() async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _vehiclesCollection.get();
      return Right(querySnapshot.docs.length);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getByStatus(VehicleStatus status) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _vehiclesCollection
          .where('durum', isEqualTo: status.name)
          .get();
      
      final vehicles = await _mapDocumentsToVehicles(querySnapshot.docs);
      return Right(vehicles);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getSortedByPurchaseDate() async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _vehiclesCollection
          .orderBy('alisTarihi', descending: true)
          .get();
      
      final vehicles = await _mapDocumentsToVehicles(querySnapshot.docs);
      return Right(vehicles);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  // Additional methods implementation continues...
  // Due to length constraints, I'll implement the remaining methods in the next part
  @override
  Future<Either<Failure, List<Vehicle>>> getOlderThan(int days) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final cutoffDate = DateTime.now().subtract(Duration(days: days));
      final querySnapshot = await _vehiclesCollection
          .where('durum', isEqualTo: VehicleStatus.stokta.name)
          .where('alisTarihi', isLessThan: Timestamp.fromDate(cutoffDate))
          .get();
      
      final vehicles = await _mapDocumentsToVehicles(querySnapshot.docs);
      return Right(vehicles);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getByStockAgeRange(int minDays, int maxDays) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final maxDate = DateTime.now().subtract(Duration(days: minDays));
      final minDate = DateTime.now().subtract(Duration(days: maxDays));
      
      final querySnapshot = await _vehiclesCollection
          .where('durum', isEqualTo: VehicleStatus.stokta.name)
          .where('alisTarihi', isLessThanOrEqualTo: Timestamp.fromDate(maxDate))
          .where('alisTarihi', isGreaterThanOrEqualTo: Timestamp.fromDate(minDate))
          .get();
      
      final vehicles = await _mapDocumentsToVehicles(querySnapshot.docs);
      return Right(vehicles);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Vehicle>>> search(String query) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _vehiclesCollection.get();
      final allVehicles = await _mapDocumentsToVehicles(querySnapshot.docs);
      
      // Client-side filtering for search
      final searchQuery = query.toLowerCase();
      final filteredVehicles = allVehicles.where((vehicle) {
        return vehicle.plaka.toLowerCase().contains(searchQuery) ||
               vehicle.marka.toLowerCase().contains(searchQuery) ||
               vehicle.model.toLowerCase().contains(searchQuery);
      }).toList();
      
      return Right(filteredVehicles);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle>> addExpense(String vehicleId, Expense expense) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      // Validate expense
      Expense.validateRequired(
        vehicleId: expense.vehicleId,
        aciklama: expense.aciklama,
        amount: expense.amount,
      );

      // Add expense to expenses collection
      await _expensesCollection.doc(expense.id).set(_expenseToMap(expense));

      // Get updated vehicle
      final vehicleResult = await getById(vehicleId);
      return vehicleResult.fold(
        (failure) => Left(failure),
        (vehicle) => vehicle != null ? Right(vehicle) : Left(ServerFailure()),
      );
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle>> updateExpense(String vehicleId, Expense expense) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      await _expensesCollection.doc(expense.id).update(_expenseToMap(expense));

      final vehicleResult = await getById(vehicleId);
      return vehicleResult.fold(
        (failure) => Left(failure),
        (vehicle) => vehicle != null ? Right(vehicle) : Left(ServerFailure()),
      );
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle>> removeExpense(String vehicleId, String expenseId) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      await _expensesCollection.doc(expenseId).delete();

      final vehicleResult = await getById(vehicleId);
      return vehicleResult.fold(
        (failure) => Left(failure),
        (vehicle) => vehicle != null ? Right(vehicle) : Left(ServerFailure()),
      );
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Expense>>> getVehicleExpenses(String vehicleId) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _expensesCollection
          .where('vehicleId', isEqualTo: vehicleId)
          .orderBy('tarih', descending: true)
          .get();
      
      final expenses = querySnapshot.docs.map((doc) => _mapDocumentToExpense(doc)).toList();
      return Right(expenses);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }
  @override
  Future<Either<Failure, double>> getTotalStockValue() async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final vehiclesResult = await getByStatus(VehicleStatus.stokta);
      return vehiclesResult.fold(
        (failure) => Left(failure),
        (vehicles) {
          final totalValue = vehicles.fold<double>(
            0.0,
            (total, vehicle) => total + vehicle.toplamMaliyet,
          );
          return Right(totalValue);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getSoldInMonth(int year, int month) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 1);

      final querySnapshot = await _vehiclesCollection
          .where('durum', isEqualTo: VehicleStatus.satildi.name)
          .where('satisTarihi', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('satisTarihi', isLessThan: Timestamp.fromDate(endDate))
          .get();
      
      final vehicles = await _mapDocumentsToVehicles(querySnapshot.docs);
      return Right(vehicles);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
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
            (total, vehicle) => total + (vehicle.netKar ?? 0.0),
          );
          return Right(totalProfit);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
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
      return Left(ServerFailure());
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
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Vehicle>> updateStatus(String vehicleId, VehicleStatus newStatus, {double? satisFiyati}) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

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

          final updateData = <String, dynamic>{
            'durum': newStatus.name,
          };

          if (satisFiyati != null) {
            updateData['satisFiyati'] = satisFiyati;
          }

          if (newStatus == VehicleStatus.satildi) {
            updateData['satisTarihi'] = Timestamp.now();
          }

          await _vehiclesCollection.doc(vehicleId).update(updateData);
          return Right(updatedVehicle);
        },
      );
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Stream<Either<Failure, List<Vehicle>>> watchByStatus(VehicleStatus status) {
    try {
      return _vehiclesCollection
          .where('durum', isEqualTo: status.name)
          .snapshots()
          .asyncMap((snapshot) async {
        try {
          final vehicles = await _mapDocumentsToVehicles(snapshot.docs);
          return Right(vehicles);
        } catch (e) {
          return Left(ServerFailure());
        }
      });
    } catch (e) {
      return Stream.value(Left(ServerFailure()));
    }
  }

  @override
  Stream<Either<Failure, List<Vehicle>>> watchStockAgeWarnings() {
    try {
      return _vehiclesCollection
          .where('durum', isEqualTo: VehicleStatus.stokta.name)
          .snapshots()
          .asyncMap((snapshot) async {
        try {
          final vehicles = await _mapDocumentsToVehicles(snapshot.docs);
          final warningVehicles = vehicles.where((v) => v.stockAgeWarningLevel > 0).toList();
          return Right(warningVehicles);
        } catch (e) {
          return Left(ServerFailure());
        }
      });
    } catch (e) {
      return Stream.value(Left(ServerFailure()));
    }
  }
  // Private helper methods

  Future<List<Vehicle>> _mapDocumentsToVehicles(List<QueryDocumentSnapshot> docs) async {
    final vehicles = <Vehicle>[];
    for (final doc in docs) {
      final vehicle = await _mapDocumentToVehicle(doc);
      vehicles.add(vehicle);
    }
    return vehicles;
  }

  Future<Vehicle> _mapDocumentToVehicle(DocumentSnapshot doc) async {
    final data = doc.data() as Map<String, dynamic>;
    
    // Get expenses for this vehicle
    final expensesSnapshot = await _expensesCollection
        .where('vehicleId', isEqualTo: doc.id)
        .get();
    
    final expenses = expensesSnapshot.docs
        .map((expenseDoc) => _mapDocumentToExpense(expenseDoc))
        .toList();

    return Vehicle(
      id: doc.id,
      plaka: data['plaka'] as String,
      marka: data['marka'] as String,
      model: data['model'] as String,
      modelYili: data['modelYili'] as int,
      alisFiyati: (data['alisFiyati'] as num).toDouble(),
      satisFiyati: data['satisFiyati'] != null ? (data['satisFiyati'] as num).toDouble() : null,
      masraflar: expenses,
      alisTarihi: (data['alisTarihi'] as Timestamp).toDate(),
      durum: VehicleStatus.values.firstWhere((e) => e.name == data['durum']),
      notlar: data['notlar'] as String?,
      fotograflar: List<String>.from(data['fotograflar'] ?? []),
      galleryId: _galleryId,
    );
  }

  Expense _mapDocumentToExpense(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Expense(
      id: doc.id,
      vehicleId: data['vehicleId'] as String,
      aciklama: data['aciklama'] as String,
      amount: (data['amount'] as num).toDouble(),
      tarih: (data['tarih'] as Timestamp).toDate(),
      tur: ExpenseType.values.firstWhere((e) => e.name == data['tur']),
    );
  }

  Map<String, dynamic> _vehicleToMap(Vehicle vehicle) {
    return {
      'plaka': vehicle.plaka,
      'marka': vehicle.marka,
      'model': vehicle.model,
      'modelYili': vehicle.modelYili,
      'alisFiyati': vehicle.alisFiyati,
      'satisFiyati': vehicle.satisFiyati,
      'alisTarihi': Timestamp.fromDate(vehicle.alisTarihi),
      'durum': vehicle.durum.name,
      'notlar': vehicle.notlar,
      'fotograflar': vehicle.fotograflar,
      'galleryId': vehicle.galleryId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> _expenseToMap(Expense expense) {
    return {
      'vehicleId': expense.vehicleId,
      'aciklama': expense.aciklama,
      'amount': expense.amount,
      'tarih': Timestamp.fromDate(expense.tarih),
      'tur': expense.tur.name,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  Failure _mapFirebaseException(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return PermissionDeniedFailure();
      case 'unavailable':
        return NetworkFailure();
      case 'deadline-exceeded':
        return NetworkFailure();
      default:
        return ServerFailure();
    }
  }
}