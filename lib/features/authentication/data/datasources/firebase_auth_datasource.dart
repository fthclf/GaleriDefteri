import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/user.dart' as domain;

abstract class FirebaseAuthDatasource {
  Future<void> sendOTP(String phoneNumber);
  Future<domain.User> verifyOTP(String phoneNumber, String otp);
  Future<void> signOut();
  Stream<domain.User?> get authStateChanges;
  Future<domain.User?> getCurrentUser();
}

class FirebaseAuthDatasourceImpl implements FirebaseAuthDatasource {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  
  // Store verification ID for OTP verification
  String? _verificationId;
  
  // Rate limiting tracking
  static final Map<String, DateTime> _lastOtpRequest = {};
  static final Map<String, int> _otpAttempts = {};
  static const int _maxOtpAttempts = 3;
  static const Duration _rateLimitDuration = Duration(minutes: 15);

  FirebaseAuthDatasourceImpl({
    firebase_auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<void> sendOTP(String phoneNumber) async {
    try {
      // Validate phone number format
      domain.User.validatePhoneNumber(phoneNumber);
      
      // Format phone number
      final formattedPhone = domain.User.formatPhoneNumber(phoneNumber);
      
      // Check rate limiting
      _checkRateLimit(formattedPhone);
      
      // Send OTP via Firebase Auth
      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        verificationCompleted: (firebase_auth.PhoneAuthCredential credential) {
          // Auto-verification completed (Android only)
          // This callback is not used in our flow
        },
        verificationFailed: (firebase_auth.FirebaseAuthException e) {
          throw AuthenticationException(
            _getErrorMessage(e.code),
          );
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _lastOtpRequest[formattedPhone] = DateTime.now();
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
        timeout: const Duration(seconds: 60),
      );
    } on ArgumentError catch (e) {
      throw ValidationException(e.message);
    } catch (e) {
      if (e is AuthenticationException) rethrow;
      throw AuthenticationException('OTP gönderimi başarısız: ${e.toString()}');
    }
  }

  @override
  Future<domain.User> verifyOTP(String phoneNumber, String otp) async {
    try {
      if (_verificationId == null) {
        throw const AuthenticationException('Önce OTP gönderimi yapılmalı');
      }
      
      // Format phone number
      final formattedPhone = domain.User.formatPhoneNumber(phoneNumber);
      
      // Check OTP attempts
      _checkOtpAttempts(formattedPhone);
      
      // Create credential
      final credential = firebase_auth.PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );
      
      // Sign in with credential
      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      
      if (userCredential.user == null) {
        throw const AuthenticationException('Kimlik doğrulama başarısız');
      }
      
      // Reset OTP attempts on successful verification
      _otpAttempts.remove(formattedPhone);
      
      // Get or create user document
      final user = await _getOrCreateUser(userCredential.user!);
      
      return user;
    } on firebase_auth.FirebaseAuthException catch (e) {
      // Increment OTP attempts on failure
      final formattedPhone = domain.User.formatPhoneNumber(phoneNumber);
      _otpAttempts[formattedPhone] = (_otpAttempts[formattedPhone] ?? 0) + 1;
      
      throw AuthenticationException(_getErrorMessage(e.code));
    } catch (e) {
      if (e is AuthenticationException) rethrow;
      throw AuthenticationException('OTP doğrulama başarısız: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw AuthenticationException('Çıkış yapılamadı: ${e.toString()}');
    }
  }

  @override
  Stream<domain.User?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      
      try {
        return await _getOrCreateUser(firebaseUser);
      } catch (e) {
        // Log error but don't throw to avoid breaking the stream
        return null;
      }
    });
  }

  @override
  Future<domain.User?> getCurrentUser() async {
    try {
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser == null) return null;
      
      return await _getOrCreateUser(firebaseUser);
    } catch (e) {
      throw AuthenticationException('Kullanıcı bilgisi alınamadı: ${e.toString()}');
    }
  }

  // Private helper methods
  
  void _checkRateLimit(String phoneNumber) {
    final lastRequest = _lastOtpRequest[phoneNumber];
    if (lastRequest != null) {
      final timeSinceLastRequest = DateTime.now().difference(lastRequest);
      if (timeSinceLastRequest < const Duration(minutes: 1)) {
        throw const AuthenticationException(
          'Çok sık OTP talebi. Lütfen 1 dakika bekleyin.',
        );
      }
    }
  }

  void _checkOtpAttempts(String phoneNumber) {
    final attempts = _otpAttempts[phoneNumber] ?? 0;
    if (attempts >= _maxOtpAttempts) {
      final lastRequest = _lastOtpRequest[phoneNumber];
      if (lastRequest != null) {
        final timeSinceBlock = DateTime.now().difference(lastRequest);
        if (timeSinceBlock < _rateLimitDuration) {
          final remainingMinutes = _rateLimitDuration.inMinutes - timeSinceBlock.inMinutes;
          throw AuthenticationException(
            'Çok fazla hatalı deneme. $remainingMinutes dakika sonra tekrar deneyin.',
          );
        } else {
          // Reset attempts after rate limit period
          _otpAttempts.remove(phoneNumber);
        }
      }
    }
  }

  Future<domain.User> _getOrCreateUser(firebase_auth.User firebaseUser) async {
    try {
      // Try to get existing user document
      final userDoc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (userDoc.exists) {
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
      } else {
        // Create new user document
        final now = DateTime.now();
        final galleryId = _generateGalleryId(firebaseUser.uid);
        
        final userData = {
          'phoneNumber': firebaseUser.phoneNumber!,
          'galleryId': galleryId,
          'createdAt': Timestamp.fromDate(now),
          'lastLoginAt': Timestamp.fromDate(now),
        };
        
        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .set(userData);
        
        // Create gallery document
        await _firestore
            .collection('galleries')
            .doc(galleryId)
            .set({
          'ownerId': firebaseUser.uid,
          'createdAt': Timestamp.fromDate(now),
          'authorizedUsers': [firebaseUser.phoneNumber!],
        });
        
        return domain.User(
          id: firebaseUser.uid,
          phoneNumber: firebaseUser.phoneNumber!,
          galleryId: galleryId,
          createdAt: now,
          lastLoginAt: now,
        );
      }
    } catch (e) {
      throw AuthenticationException('Kullanıcı verisi işlenemedi: ${e.toString()}');
    }
  }

  String _generateGalleryId(String userId) {
    // Generate a unique gallery ID based on user ID and timestamp
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'gallery_${userId.substring(0, 8)}_$timestamp';
  }

  String _getErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'invalid-phone-number':
        return 'Geçersiz telefon numarası formatı';
      case 'too-many-requests':
        return 'Çok fazla istek. Lütfen daha sonra tekrar deneyin';
      case 'invalid-verification-code':
        return 'Geçersiz doğrulama kodu';
      case 'invalid-verification-id':
        return 'Doğrulama oturumu geçersiz. Yeniden OTP gönderin';
      case 'code-expired':
        return 'Doğrulama kodu süresi doldu';
      case 'session-expired':
        return 'Oturum süresi doldu. Yeniden giriş yapın';
      case 'network-request-failed':
        return 'Ağ bağlantısı hatası. İnternet bağlantınızı kontrol edin';
      default:
        return 'Kimlik doğrulama hatası: $errorCode';
    }
  }
}