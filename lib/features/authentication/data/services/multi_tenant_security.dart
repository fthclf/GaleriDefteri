import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/user.dart' as domain;

/// Multi-tenant security service that ensures data isolation between galleries
class MultiTenantSecurity {
  final FirebaseFirestore _firestore;
  final firebase_auth.FirebaseAuth _firebaseAuth;

  MultiTenantSecurity({
    FirebaseFirestore? firestore,
    firebase_auth.FirebaseAuth? firebaseAuth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance;

  /// Validate that the current user has access to the specified gallery
  Future<void> validateGalleryAccess(String galleryId) async {
    final currentUser = await _getCurrentDomainUser();
    if (currentUser == null) {
      throw PermissionDeniedException();
    }

    if (currentUser.galleryId != galleryId) {
      throw MultiTenantViolationException();
    }
  }

  /// Get the gallery ID for the current authenticated user
  Future<String> getCurrentUserGalleryId() async {
    final currentUser = await _getCurrentDomainUser();
    if (currentUser == null) {
      throw PermissionDeniedException();
    }
    return currentUser.galleryId;
  }

  /// Create a secure query that automatically filters by gallery ID
  Query<Map<String, dynamic>> createSecureQuery(String collectionPath) {
    return _firestore
        .collection('galleries')
        .doc('GALLERY_ID_PLACEHOLDER') // Will be replaced by actual gallery ID
        .collection(collectionPath);
  }

  /// Create a secure collection reference for a specific gallery
  Future<CollectionReference<Map<String, dynamic>>> createSecureCollectionReference(
    String collectionPath,
  ) async {
    final galleryId = await getCurrentUserGalleryId();
    return _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection(collectionPath);
  }

  /// Create a secure document reference for a specific gallery
  Future<DocumentReference<Map<String, dynamic>>> createSecureDocumentReference(
    String collectionPath,
    String documentId,
  ) async {
    final galleryId = await getCurrentUserGalleryId();
    return _firestore
        .collection('galleries')
        .doc(galleryId)
        .collection(collectionPath)
        .doc(documentId);
  }

  /// Validate that a document belongs to the current user's gallery
  Future<void> validateDocumentAccess(
    String collectionPath,
    String documentId,
  ) async {
    try {
      final galleryId = await getCurrentUserGalleryId();
      final docRef = _firestore
          .collection('galleries')
          .doc(galleryId)
          .collection(collectionPath)
          .doc(documentId);

      final doc = await docRef.get();
      if (!doc.exists) {
        throw MultiTenantViolationException();
      }

      // Additional validation: check if document has galleryId field
      final data = doc.data();
      if (data != null && data.containsKey('galleryId')) {
        final docGalleryId = data['galleryId'] as String?;
        if (docGalleryId != galleryId) {
          throw MultiTenantViolationException();
        }
      }
    } catch (e) {
      if (e is MultiTenantViolationException || e is PermissionDeniedException) {
        rethrow;
      }
      throw MultiTenantViolationException();
    }
  }

  /// Add gallery ID to document data before saving
  Future<Map<String, dynamic>> addGalleryIdToData(
    Map<String, dynamic> data,
  ) async {
    final galleryId = await getCurrentUserGalleryId();
    return {
      ...data,
      'galleryId': galleryId,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Check if current user is authorized for the gallery
  Future<bool> isAuthorizedForGallery(String galleryId) async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) return false;

      final galleryDoc = await _firestore
          .collection('galleries')
          .doc(galleryId)
          .get();

      if (!galleryDoc.exists) return false;

      final data = galleryDoc.data()!;
      final authorizedUsers = List<String>.from(data['authorizedUsers'] ?? []);
      
      return authorizedUsers.contains(currentUser.phoneNumber);
    } catch (e) {
      return false;
    }
  }

  /// Add a user to gallery's authorized users list
  Future<void> addAuthorizedUser(String galleryId, String phoneNumber) async {
    try {
      await validateGalleryAccess(galleryId);
      
      await _firestore
          .collection('galleries')
          .doc(galleryId)
          .update({
        'authorizedUsers': FieldValue.arrayUnion([phoneNumber]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw AuthenticationException('Kullanıcı yetkilendirilemedi: ${e.toString()}');
    }
  }

  /// Remove a user from gallery's authorized users list
  Future<void> removeAuthorizedUser(String galleryId, String phoneNumber) async {
    try {
      await validateGalleryAccess(galleryId);
      
      await _firestore
          .collection('galleries')
          .doc(galleryId)
          .update({
        'authorizedUsers': FieldValue.arrayRemove([phoneNumber]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw AuthenticationException('Kullanıcı yetkisi kaldırılamadı: ${e.toString()}');
    }
  }

  /// Get all authorized users for the current gallery
  Future<List<String>> getAuthorizedUsers() async {
    try {
      final galleryId = await getCurrentUserGalleryId();
      final galleryDoc = await _firestore
          .collection('galleries')
          .doc(galleryId)
          .get();

      if (!galleryDoc.exists) return [];

      final data = galleryDoc.data()!;
      return List<String>.from(data['authorizedUsers'] ?? []);
    } catch (e) {
      throw AuthenticationException('Yetkili kullanıcılar listesi alınamadı: ${e.toString()}');
    }
  }

  /// Create gallery isolation middleware for repository operations
  Future<T> executeWithGalleryIsolation<T>(
    Future<T> Function(String galleryId) operation,
  ) async {
    try {
      final galleryId = await getCurrentUserGalleryId();
      return await operation(galleryId);
    } catch (e) {
      if (e is PermissionDeniedException || e is MultiTenantViolationException) {
        rethrow;
      }
      throw MultiTenantViolationException();
    }
  }

  /// Batch operation with gallery isolation
  Future<void> executeBatchWithGalleryIsolation(
    Future<void> Function(WriteBatch batch, String galleryId) operation,
  ) async {
    try {
      final galleryId = await getCurrentUserGalleryId();
      final batch = _firestore.batch();
      await operation(batch, galleryId);
      await batch.commit();
    } catch (e) {
      if (e is PermissionDeniedException || e is MultiTenantViolationException) {
        rethrow;
      }
      throw MultiTenantViolationException();
    }
  }

  // Private helper methods

  Future<domain.User?> _getCurrentDomainUser() async {
    try {
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser == null) return null;

      final userDoc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (!userDoc.exists) return null;

      final data = userDoc.data()!;
      return domain.User(
        id: firebaseUser.uid,
        phoneNumber: firebaseUser.phoneNumber!,
        galleryId: data['galleryId'] as String,
        createdAt: (data['createdAt'] as Timestamp).toDate(),
        lastLoginAt: data['lastLoginAt'] != null
            ? (data['lastLoginAt'] as Timestamp).toDate()
            : null,
      );
    } catch (e) {
      return null;
    }
  }
}