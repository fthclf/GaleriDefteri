import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../network/network_info.dart';
import '../services/cache_service.dart';
import '../services/image_compression_service.dart';
import '../sync/sync_manager.dart';
import '../local_storage/local_storage_service.dart';

// Core Firebase providers
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final firebaseStorageProvider = Provider<FirebaseStorage>((ref) {
  return FirebaseStorage.instance;
});

// Network providers
final connectivityProvider = Provider<Connectivity>((ref) {
  return Connectivity();
});

final networkInfoProvider = Provider<NetworkInfo>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  return NetworkInfoImpl(connectivity);
});

// Current user provider
final currentUserProvider = StreamProvider<User?>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return auth.authStateChanges();
});

// Gallery ID provider - gets the current user's gallery ID
final currentGalleryIdProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider);
  return user.when(
    data: (user) => user?.uid, // For now, use user ID as gallery ID
    loading: () => null,
    error: (_, __) => null,
  );
});

// Performance and caching providers
final cacheServiceProvider = Provider<CacheService>((ref) {
  return CacheService();
});

final imageCompressionServiceProvider = Provider<ImageCompressionService>((ref) {
  return ImageCompressionService();
});

// Sync manager provider
final syncManagerProvider = Provider<SyncManager>((ref) {
  // This would need to be properly implemented with actual repository instances
  // For now, returning a placeholder
  throw UnimplementedError('SyncManager provider needs repository implementations');
});