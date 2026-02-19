import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../../../core/errors/exceptions.dart';
import 'multi_tenant_security.dart';

/// Service for managing user authorization and permissions
class UserAuthorization {
  final MultiTenantSecurity _multiTenantSecurity;
  final FirebaseFirestore _firestore;
  final firebase_auth.FirebaseAuth _firebaseAuth;

  UserAuthorization({
    required MultiTenantSecurity multiTenantSecurity,
    FirebaseFirestore? firestore,
    firebase_auth.FirebaseAuth? firebaseAuth,
  })  : _multiTenantSecurity = multiTenantSecurity,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance;

  /// Check if current user can perform a specific operation
  Future<bool> canPerformOperation(Operation operation) async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) return false;

      final galleryId = await _multiTenantSecurity.getCurrentUserGalleryId();
      
      switch (operation) {
        case Operation.readVehicles:
        case Operation.readCustomers:
        case Operation.readMeetings:
        case Operation.readReports:
          return await _multiTenantSecurity.isAuthorizedForGallery(galleryId);
          
        case Operation.writeVehicles:
        case Operation.writeCustomers:
        case Operation.writeMeetings:
          return await _multiTenantSecurity.isAuthorizedForGallery(galleryId);
          
        case Operation.manageUsers:
        case Operation.exportData:
        case Operation.manageGallerySettings:
          return await _isGalleryOwner(galleryId);
          
        case Operation.deleteVehicles:
        case Operation.deleteCustomers:
          return await _isGalleryOwner(galleryId);
      }
    } catch (e) {
      return false;
    }
  }

  /// Require specific permission for an operation
  Future<void> requirePermission(Operation operation) async {
    final hasPermission = await canPerformOperation(operation);
    if (!hasPermission) {
      throw PermissionDeniedException();
    }
  }

  /// Check if current user is the gallery owner
  Future<bool> isGalleryOwner() async {
    try {
      final galleryId = await _multiTenantSecurity.getCurrentUserGalleryId();
      return await _isGalleryOwner(galleryId);
    } catch (e) {
      return false;
    }
  }

  /// Get user role in the current gallery
  Future<UserRole> getUserRole() async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) return UserRole.none;

      final galleryId = await _multiTenantSecurity.getCurrentUserGalleryId();
      
      if (await _isGalleryOwner(galleryId)) {
        return UserRole.owner;
      }
      
      if (await _multiTenantSecurity.isAuthorizedForGallery(galleryId)) {
        return UserRole.user;
      }
      
      return UserRole.none;
    } catch (e) {
      return UserRole.none;
    }
  }

  /// Get permissions for current user
  Future<Set<Permission>> getUserPermissions() async {
    final role = await getUserRole();
    
    switch (role) {
      case UserRole.owner:
        return {
          Permission.readData,
          Permission.writeData,
          Permission.deleteData,
          Permission.manageUsers,
          Permission.exportData,
          Permission.manageSettings,
        };
        
      case UserRole.user:
        return {
          Permission.readData,
          Permission.writeData,
        };
        
      case UserRole.none:
        return {};
    }
  }

  /// Check if user has specific permission
  Future<bool> hasPermission(Permission permission) async {
    final permissions = await getUserPermissions();
    return permissions.contains(permission);
  }

  /// Validate operation with detailed error messages
  Future<void> validateOperation(Operation operation) async {
    try {
      await requirePermission(operation);
    } on PermissionDeniedException {
      final role = await getUserRole();
      final operationName = _getOperationDisplayName(operation);
      
      switch (role) {
        case UserRole.none:
          throw AuthenticationException('Bu işlem için giriş yapmalısınız');
        case UserRole.user:
          throw AuthenticationException('$operationName için yetkiniz bulunmuyor');
        case UserRole.owner:
          throw AuthenticationException('Beklenmeyen yetki hatası');
      }
    }
  }

  /// Create authorization context for repository operations
  Future<AuthorizationContext> createAuthorizationContext() async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) {
      throw PermissionDeniedException();
    }

    final galleryId = await _multiTenantSecurity.getCurrentUserGalleryId();
    final role = await getUserRole();
    final permissions = await getUserPermissions();

    return AuthorizationContext(
      userId: currentUser.uid,
      phoneNumber: currentUser.phoneNumber!,
      galleryId: galleryId,
      role: role,
      permissions: permissions,
    );
  }

  // Private helper methods

  Future<bool> _isGalleryOwner(String galleryId) async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) return false;

      final galleryDoc = await _firestore
          .collection('galleries')
          .doc(galleryId)
          .get();

      if (!galleryDoc.exists) return false;

      final data = galleryDoc.data()!;
      return data['ownerId'] == currentUser.uid;
    } catch (e) {
      return false;
    }
  }

  String _getOperationDisplayName(Operation operation) {
    switch (operation) {
      case Operation.readVehicles:
        return 'Araç listesi görüntüleme';
      case Operation.writeVehicles:
        return 'Araç ekleme/düzenleme';
      case Operation.deleteVehicles:
        return 'Araç silme';
      case Operation.readCustomers:
        return 'Müşteri listesi görüntüleme';
      case Operation.writeCustomers:
        return 'Müşteri ekleme/düzenleme';
      case Operation.deleteCustomers:
        return 'Müşteri silme';
      case Operation.readMeetings:
        return 'Görüşme kayıtları görüntüleme';
      case Operation.writeMeetings:
        return 'Görüşme kaydı ekleme/düzenleme';
      case Operation.readReports:
        return 'Rapor görüntüleme';
      case Operation.exportData:
        return 'Veri dışa aktarma';
      case Operation.manageUsers:
        return 'Kullanıcı yönetimi';
      case Operation.manageGallerySettings:
        return 'Galeri ayarları yönetimi';
    }
  }
}

/// Available operations in the system
enum Operation {
  readVehicles,
  writeVehicles,
  deleteVehicles,
  readCustomers,
  writeCustomers,
  deleteCustomers,
  readMeetings,
  writeMeetings,
  readReports,
  exportData,
  manageUsers,
  manageGallerySettings,
}

/// User roles in the gallery system
enum UserRole {
  none,
  user,
  owner,
}

/// Specific permissions
enum Permission {
  readData,
  writeData,
  deleteData,
  manageUsers,
  exportData,
  manageSettings,
}

/// Authorization context for operations
class AuthorizationContext {
  final String userId;
  final String phoneNumber;
  final String galleryId;
  final UserRole role;
  final Set<Permission> permissions;

  const AuthorizationContext({
    required this.userId,
    required this.phoneNumber,
    required this.galleryId,
    required this.role,
    required this.permissions,
  });

  bool hasPermission(Permission permission) {
    return permissions.contains(permission);
  }

  bool canPerform(Operation operation) {
    switch (operation) {
      case Operation.readVehicles:
      case Operation.readCustomers:
      case Operation.readMeetings:
      case Operation.readReports:
        return hasPermission(Permission.readData);
        
      case Operation.writeVehicles:
      case Operation.writeCustomers:
      case Operation.writeMeetings:
        return hasPermission(Permission.writeData);
        
      case Operation.deleteVehicles:
      case Operation.deleteCustomers:
        return hasPermission(Permission.deleteData);
        
      case Operation.manageUsers:
        return hasPermission(Permission.manageUsers);
        
      case Operation.exportData:
        return hasPermission(Permission.exportData);
        
      case Operation.manageGallerySettings:
        return hasPermission(Permission.manageSettings);
    }
  }
}