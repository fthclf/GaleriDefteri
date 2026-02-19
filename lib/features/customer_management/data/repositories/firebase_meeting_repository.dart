import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/meeting_repository.dart';

class FirebaseMeetingRepository implements MeetingRepository {
  final FirebaseFirestore _firestore;
  final NetworkInfo _networkInfo;
  final String _galleryId;

  FirebaseMeetingRepository({
    required FirebaseFirestore firestore,
    required NetworkInfo networkInfo,
    required String galleryId,
  })  : _firestore = firestore,
        _networkInfo = networkInfo,
        _galleryId = galleryId;

  CollectionReference get _meetingsCollection =>
      _firestore.collection('galleries').doc(_galleryId).collection('meetings');

  CollectionReference get _customersCollection =>
      _firestore.collection('galleries').doc(_galleryId).collection('customers');

  CollectionReference get _vehiclesCollection =>
      _firestore.collection('galleries').doc(_galleryId).collection('vehicles');

  @override
  Future<Either<Failure, List<Meeting>>> getAll() async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _meetingsCollection
          .orderBy('gorusmeTarihi', descending: true)
          .get();
      
      final meetings = querySnapshot.docs.map(_mapDocumentToMeeting).toList();
      return Right(meetings);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Meeting?>> getById(String id) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final doc = await _meetingsCollection.doc(id).get();
      if (!doc.exists) {
        return const Right(null);
      }

      final meeting = _mapDocumentToMeeting(doc);
      return Right(meeting);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Meeting>> create(Meeting meeting) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      // Validate required fields
      Meeting.validateRequired(
        customerId: meeting.customerId,
        vehicleId: meeting.vehicleId,
        notlar: meeting.notlar,
      );

      // Validate relationship integrity
      final integrityResult = await validateRelationshipIntegrity(
        meeting.customerId,
        meeting.vehicleId,
      );
      
      final isValid = integrityResult.fold((failure) => false, (valid) => valid);
      if (!isValid) {
        return Left(ValidationFailure('Müşteri veya araç bulunamadı'));
      }

      final meetingData = _meetingToMap(meeting);
      await _meetingsCollection.doc(meeting.id).set(meetingData);

      return Right(meeting);
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(e.message));
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Meeting>> update(Meeting meeting) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      // Validate required fields
      Meeting.validateRequired(
        customerId: meeting.customerId,
        vehicleId: meeting.vehicleId,
        notlar: meeting.notlar,
      );

      final meetingData = _meetingToMap(meeting);
      await _meetingsCollection.doc(meeting.id).update(meetingData);

      return Right(meeting);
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

      await _meetingsCollection.doc(id).delete();
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Stream<Either<Failure, List<Meeting>>> watchAll() {
    try {
      return _meetingsCollection
          .orderBy('gorusmeTarihi', descending: true)
          .snapshots()
          .map((snapshot) {
        try {
          final meetings = snapshot.docs.map(_mapDocumentToMeeting).toList();
          return Right(meetings);
        } catch (e) {
          return Left(ServerFailure());
        }
      });
    } catch (e) {
      return Stream.value(Left(ServerFailure()));
    }
  }

  @override
  Stream<Either<Failure, Meeting?>> watchById(String id) {
    try {
      return _meetingsCollection.doc(id).snapshots().map((snapshot) {
        try {
          if (!snapshot.exists) {
            return const Right(null);
          }
          final meeting = _mapDocumentToMeeting(snapshot);
          return Right(meeting);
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

      final doc = await _meetingsCollection.doc(id).get();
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

      final querySnapshot = await _meetingsCollection.get();
      return Right(querySnapshot.docs.length);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }
  @override
  Future<Either<Failure, List<Meeting>>> getByCustomerId(String customerId) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _meetingsCollection
          .where('customerId', isEqualTo: customerId)
          .orderBy('gorusmeTarihi', descending: true)
          .get();
      
      final meetings = querySnapshot.docs.map(_mapDocumentToMeeting).toList();
      return Right(meetings);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Meeting>>> getByVehicleId(String vehicleId) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _meetingsCollection
          .where('vehicleId', isEqualTo: vehicleId)
          .orderBy('gorusmeTarihi', descending: true)
          .get();
      
      final meetings = querySnapshot.docs.map(_mapDocumentToMeeting).toList();
      return Right(meetings);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Meeting>>> getByCustomerAndVehicle(String customerId, String vehicleId) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _meetingsCollection
          .where('customerId', isEqualTo: customerId)
          .where('vehicleId', isEqualTo: vehicleId)
          .orderBy('gorusmeTarihi', descending: true)
          .get();
      
      final meetings = querySnapshot.docs.map(_mapDocumentToMeeting).toList();
      return Right(meetings);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Meeting>>> getByDateRange(DateTime startDate, DateTime endDate) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _meetingsCollection
          .where('gorusmeTarihi', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('gorusmeTarihi', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('gorusmeTarihi', descending: true)
          .get();
      
      final meetings = querySnapshot.docs.map(_mapDocumentToMeeting).toList();
      return Right(meetings);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Meeting>>> getRecent(int days) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final cutoffDate = DateTime.now().subtract(Duration(days: days));
      final querySnapshot = await _meetingsCollection
          .where('gorusmeTarihi', isGreaterThanOrEqualTo: Timestamp.fromDate(cutoffDate))
          .orderBy('gorusmeTarihi', descending: true)
          .get();
      
      final meetings = querySnapshot.docs.map(_mapDocumentToMeeting).toList();
      return Right(meetings);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Meeting>> createWithAutoTimestamp({
    required String customerId,
    required String vehicleId,
    required String notlar,
    String? pazarlikBilgisi,
  }) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      // Generate unique ID
      final meetingId = _meetingsCollection.doc().id;

      final meeting = Meeting.createWithAutoTimestamp(
        id: meetingId,
        customerId: customerId,
        vehicleId: vehicleId,
        notlar: notlar,
        pazarlikBilgisi: pazarlikBilgisi,
        galleryId: _galleryId,
      );

      return await create(meeting);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Meeting>>> searchByNotes(String query) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _meetingsCollection.get();
      final allMeetings = querySnapshot.docs.map(_mapDocumentToMeeting).toList();
      
      // Client-side filtering for search
      final searchQuery = query.toLowerCase();
      final filteredMeetings = allMeetings.where((meeting) {
        return meeting.notlar.toLowerCase().contains(searchQuery) ||
               (meeting.pazarlikBilgisi?.toLowerCase().contains(searchQuery) ?? false);
      }).toList();
      
      return Right(filteredMeetings);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, int>> getCustomerMeetingCount(String customerId) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _meetingsCollection
          .where('customerId', isEqualTo: customerId)
          .get();
      
      return Right(querySnapshot.docs.length);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, int>> getVehicleMeetingCount(String vehicleId) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final querySnapshot = await _meetingsCollection
          .where('vehicleId', isEqualTo: vehicleId)
          .get();
      
      return Right(querySnapshot.docs.length);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> validateRelationshipIntegrity(String customerId, String vehicleId) async {
    try {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      // Check if customer exists
      final customerDoc = await _customersCollection.doc(customerId).get();
      if (!customerDoc.exists) {
        return const Right(false);
      }

      // Check if vehicle exists
      final vehicleDoc = await _vehiclesCollection.doc(vehicleId).get();
      if (!vehicleDoc.exists) {
        return const Right(false);
      }

      return const Right(true);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Stream<Either<Failure, List<Meeting>>> watchByCustomerId(String customerId) {
    try {
      return _meetingsCollection
          .where('customerId', isEqualTo: customerId)
          .orderBy('gorusmeTarihi', descending: true)
          .snapshots()
          .map((snapshot) {
        try {
          final meetings = snapshot.docs.map(_mapDocumentToMeeting).toList();
          return Right(meetings);
        } catch (e) {
          return Left(ServerFailure());
        }
      });
    } catch (e) {
      return Stream.value(Left(ServerFailure()));
    }
  }

  @override
  Stream<Either<Failure, List<Meeting>>> watchByVehicleId(String vehicleId) {
    try {
      return _meetingsCollection
          .where('vehicleId', isEqualTo: vehicleId)
          .orderBy('gorusmeTarihi', descending: true)
          .snapshots()
          .map((snapshot) {
        try {
          final meetings = snapshot.docs.map(_mapDocumentToMeeting).toList();
          return Right(meetings);
        } catch (e) {
          return Left(ServerFailure());
        }
      });
    } catch (e) {
      return Stream.value(Left(ServerFailure()));
    }
  }

  @override
  Stream<Either<Failure, List<Meeting>>> watchRecent(int days) {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: days));
      return _meetingsCollection
          .where('gorusmeTarihi', isGreaterThanOrEqualTo: Timestamp.fromDate(cutoffDate))
          .orderBy('gorusmeTarihi', descending: true)
          .snapshots()
          .map((snapshot) {
        try {
          final meetings = snapshot.docs.map(_mapDocumentToMeeting).toList();
          return Right(meetings);
        } catch (e) {
          return Left(ServerFailure());
        }
      });
    } catch (e) {
      return Stream.value(Left(ServerFailure()));
    }
  }

  // Private helper methods

  Meeting _mapDocumentToMeeting(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Meeting(
      id: doc.id,
      customerId: data['customerId'] as String,
      vehicleId: data['vehicleId'] as String,
      gorusmeTarihi: (data['gorusmeTarihi'] as Timestamp).toDate(),
      notlar: data['notlar'] as String,
      pazarlikBilgisi: data['pazarlikBilgisi'] as String?,
      galleryId: _galleryId,
    );
  }

  Map<String, dynamic> _meetingToMap(Meeting meeting) {
    return {
      'customerId': meeting.customerId,
      'vehicleId': meeting.vehicleId,
      'gorusmeTarihi': Timestamp.fromDate(meeting.gorusmeTarihi),
      'notlar': meeting.notlar,
      'pazarlikBilgisi': meeting.pazarlikBilgisi,
      'galleryId': meeting.galleryId,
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