import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/send_otp.dart';
import '../../domain/usecases/verify_otp.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/datasources/firebase_auth_datasource.dart';
import '../../data/services/session_manager.dart';
import '../../data/services/multi_tenant_security.dart';
import '../../data/services/user_authorization.dart';
import '../../domain/entities/user.dart';

// Core dependencies
final connectivityProvider = Provider<Connectivity>((ref) => Connectivity());

final networkInfoProvider = Provider<NetworkInfo>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  return NetworkInfoImpl(connectivity);
});

// Data sources
final firebaseAuthDatasourceProvider = Provider<FirebaseAuthDatasource>((ref) {
  return FirebaseAuthDatasourceImpl();
});

// Services
final sessionManagerProvider = Provider<SessionManager>((ref) {
  return SessionManager();
});

final multiTenantSecurityProvider = Provider<MultiTenantSecurity>((ref) {
  return MultiTenantSecurity();
});

final userAuthorizationProvider = Provider<UserAuthorization>((ref) {
  final multiTenantSecurity = ref.watch(multiTenantSecurityProvider);
  return UserAuthorization(multiTenantSecurity: multiTenantSecurity);
});

// Repository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final firebaseAuthDatasource = ref.watch(firebaseAuthDatasourceProvider);
  final networkInfo = ref.watch(networkInfoProvider);
  
  return AuthRepositoryImpl(
    firebaseAuthDatasource: firebaseAuthDatasource,
    networkInfo: networkInfo,
  );
});

// Use cases
final sendOtpProvider = Provider<SendOtp>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return SendOtp(authRepository);
});

final verifyOtpProvider = Provider<VerifyOtp>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return VerifyOtp(authRepository);
});

final signOutProvider = Provider<SignOut>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return SignOut(authRepository);
});

final getCurrentUserProvider = Provider<GetCurrentUser>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return GetCurrentUser(authRepository);
});

// Auth state
final authStateProvider = StreamProvider<User?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges;
});

// Current user
final currentUserProvider = FutureProvider<User?>((ref) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final result = await authRepository.getCurrentUser();
  
  return result.fold(
    (failure) => null,
    (user) => user,
  );
});

// Session events
final sessionEventsProvider = StreamProvider<SessionEvent>((ref) {
  final sessionManager = ref.watch(sessionManagerProvider);
  return sessionManager.sessionEvents;
});

// User role
final userRoleProvider = FutureProvider<UserRole>((ref) async {
  final userAuthorization = ref.watch(userAuthorizationProvider);
  return await userAuthorization.getUserRole();
});

// User permissions
final userPermissionsProvider = FutureProvider<Set<Permission>>((ref) async {
  final userAuthorization = ref.watch(userAuthorizationProvider);
  return await userAuthorization.getUserPermissions();
});

// Gallery ID
final currentGalleryIdProvider = FutureProvider<String?>((ref) async {
  final multiTenantSecurity = ref.watch(multiTenantSecurityProvider);
  try {
    return await multiTenantSecurity.getCurrentUserGalleryId();
  } catch (e) {
    return null;
  }
});

// Authentication status
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user != null,
    loading: () => false,
    error: (_, __) => false,
  );
});

// Session validity
final isSessionValidProvider = Provider<bool>((ref) {
  final sessionManager = ref.watch(sessionManagerProvider);
  return sessionManager.isSessionValid;
});