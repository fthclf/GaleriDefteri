import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_repository.dart';

class FirebaseCustomerRepository implements CustomerRepository {
  final FirebaseFirestore _firestore;
  final NetworkInfo _networkInfo;
  final String _galleryId;

  FirebaseCustomerRepository({
    required FirebaseFirestore firestore,
    required NetworkInfo networkInfo,
    required String galleryId,
  })  : _firestore = firestore,
        _networkInfo = networkInfo,
        _galleryId = galleryId;

  CollectionReference get _customersCollection =>
      _firestore.collection('galleries').doc(_galleryId).collection('customers');

  @override
  Future<Either<Failure, List<Customer>>> getAll() async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _customersCollection.get();
      final customers = querySnapshot.docs.map(_mapDocumentToCustomer).toList();
      return Right(customers);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Customer?>> getById(String id) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final doc = await _customersCollection.doc(id).get();
      if (!doc.exists) {
        return const Right(null);
      }

      final customer = _mapDocumentToCustomer(doc);
      return Right(customer);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Customer>> create(Customer customer) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      // Validate required fields
      Customer.validateRequired(
        ad: customer.ad,
        telefon: customer.telefon,
      );

      // Check if customer with same phone number already exists
      final existsResult = await existsByPhoneNumber(customer.telefon);
      final exists = existsResult.fold((failure) => false, (exists) => exists);
      
      if (exists) {
        return Left(ValidationFailure('Bu telefon numarasıyla kayıtlı müşteri zaten mevcut'));
      }

      final customerData = _customerToMap(customer);
      await _customersCollection.doc(customer.id).set(customerData);

      return Right(customer);
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Customer>> update(Customer customer) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      // Validate required fields
      Customer.validateRequired(
        ad: customer.ad,
        telefon: customer.telefon,
      );

      final customerData = _customerToMap(customer);
      await _customersCollection.doc(customer.id).update(customerData);

      return Right(customer);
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

      await _customersCollection.doc(id).delete();
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Stream<Either<Failure, List<Customer>>> watchAll() {
    try {
      return _customersCollection.snapshots().map((snapshot) {
        try {
          final customers = snapshot.docs.map(_mapDocumentToCustomer).toList();
          return Right(customers);
        } catch (e) {
          return Left(ServerFailure());
        }
      });
    } catch (e) {
      return Stream.value(Left(ServerFailure()));
    }
  }

  @override
  Stream<Either<Failure, Customer?>> watchById(String id) {
    try {
      return _customersCollection.doc(id).snapshots().map((snapshot) {
        try {
          if (!snapshot.exists) {
            return const Right(null);
          }
          final customer = _mapDocumentToCustomer(snapshot);
          return Right(customer);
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

      final doc = await _customersCollection.doc(id).get();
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

      final querySnapshot = await _customersCollection.get();
      return Right(querySnapshot.docs.length);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }
  @override
  Future<Either<Failure, List<Customer>>> search(String query) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _customersCollection.get();
      final allCustomers = querySnapshot.docs.map(_mapDocumentToCustomer).toList();
      
      // Client-side filtering for search
      final searchQuery = query.toLowerCase();
      final filteredCustomers = allCustomers.where((customer) {
        return customer.ad.toLowerCase().contains(searchQuery) ||
               customer.telefon.contains(searchQuery);
      }).toList();
      
      return Right(filteredCustomers);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Customer>>> getInterestedInVehicle(String vehicleId) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _customersCollection
          .where('ilgilenilenAraclar', arrayContains: vehicleId)
          .get();
      
      final customers = querySnapshot.docs.map(_mapDocumentToCustomer).toList();
      return Right(customers);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Customer>> addInterestedVehicle(String customerId, String vehicleId) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      await _customersCollection.doc(customerId).update({
        'ilgilenilenAraclar': FieldValue.arrayUnion([vehicleId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final customerResult = await getById(customerId);
      return customerResult.fold(
        (failure) => Left(failure),
        (customer) => customer != null ? Right(customer) : Left(ServerFailure()),
      );
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Customer>> removeInterestedVehicle(String customerId, String vehicleId) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      await _customersCollection.doc(customerId).update({
        'ilgilenilenAraclar': FieldValue.arrayRemove([vehicleId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final customerResult = await getById(customerId);
      return customerResult.fold(
        (failure) => Left(failure),
        (customer) => customer != null ? Right(customer) : Left(ServerFailure()),
      );
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Customer>>> getSortedByCreationDate() async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _customersCollection
          .orderBy('olusturmaTarihi', descending: true)
          .get();
      
      final customers = querySnapshot.docs.map(_mapDocumentToCustomer).toList();
      return Right(customers);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> validatePhoneNumber(String phoneNumber) async {
    try {
      Customer.validateRequired(ad: 'test', telefon: phoneNumber);
      return const Right(true);
    } on ArgumentError {
      return const Right(false);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> existsByPhoneNumber(String phoneNumber) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _customersCollection
          .where('telefon', isEqualTo: phoneNumber)
          .limit(1)
          .get();
      
      return Right(querySnapshot.docs.isNotEmpty);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Customer?>> getByPhoneNumber(String phoneNumber) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _customersCollection
          .where('telefon', isEqualTo: phoneNumber)
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isEmpty) {
        return const Right(null);
      }

      final customer = _mapDocumentToCustomer(querySnapshot.docs.first);
      return Right(customer);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  // Private helper methods

  Customer _mapDocumentToCustomer(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Customer(
      id: doc.id,
      ad: data['ad'] as String,
      telefon: data['telefon'] as String,
      galleryId: _galleryId,
      olusturmaTarihi: (data['olusturmaTarihi'] as Timestamp).toDate(),
      ilgilenilenAraclar: List<String>.from(data['ilgilenilenAraclar'] ?? []),
    );
  }

  Map<String, dynamic> _customerToMap(Customer customer) {
    return {
      'ad': customer.ad,
      'telefon': customer.telefon,
      'galleryId': customer.galleryId,
      'olusturmaTarihi': Timestamp.fromDate(customer.olusturmaTarihi),
      'ilgilenilenAraclar': customer.ilgilenilenAraclar,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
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