import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../../../core/errors/exceptions.dart';

class SessionManager {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  
  // Session timeout duration (24 hours)
  static const Duration _sessionTimeout = Duration(hours: 24);
  
  // Timer for session timeout
  Timer? _sessionTimer;
  
  // Stream controller for session events
  final StreamController<SessionEvent> _sessionEventController = 
      StreamController<SessionEvent>.broadcast();

  SessionManager({
    firebase_auth.FirebaseAuth? firebaseAuth,
  }) : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance {
    _initializeSessionMonitoring();
  }

  /// Stream of session events
  Stream<SessionEvent> get sessionEvents => _sessionEventController.stream;

  /// Check if current session is valid
  bool get isSessionValid {
    final user = _firebaseAuth.currentUser;
    if (user == null) return false;
    
    // Check if token is still valid
    return !_isTokenExpired(user);
  }

  /// Refresh the current session
  Future<void> refreshSession() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthenticationException('Kullanıcı oturumu bulunamadı');
      }

      // Force token refresh
      await user.getIdToken(true);
      
      // Reset session timer
      _resetSessionTimer();
      
      _sessionEventController.add(SessionEvent.refreshed);
    } catch (e) {
      _sessionEventController.add(SessionEvent.expired);
      throw AuthenticationException('Oturum yenilenemedi: ${e.toString()}');
    }
  }

  /// Validate session before sensitive operations
  Future<bool> validateSessionForSensitiveOperation() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return false;

      // Check if token is expired
      if (_isTokenExpired(user)) {
        _sessionEventController.add(SessionEvent.expired);
        return false;
      }

      // For sensitive operations, require recent authentication
      final metadata = user.metadata;
      final lastSignIn = metadata.lastSignInTime;
      
      if (lastSignIn != null) {
        final timeSinceSignIn = DateTime.now().difference(lastSignIn);
        
        // Require re-authentication if last sign-in was more than 1 hour ago
        if (timeSinceSignIn > const Duration(hours: 1)) {
          _sessionEventController.add(SessionEvent.reauthRequired);
          return false;
        }
      }

      return true;
    } catch (e) {
      _sessionEventController.add(SessionEvent.expired);
      return false;
    }
  }

  /// Invalidate current session
  Future<void> invalidateSession() async {
    try {
      await _firebaseAuth.signOut();
      _cancelSessionTimer();
      _sessionEventController.add(SessionEvent.invalidated);
    } catch (e) {
      throw AuthenticationException('Oturum sonlandırılamadı: ${e.toString()}');
    }
  }

  /// Get current session info
  SessionInfo? getCurrentSessionInfo() {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;

    return SessionInfo(
      userId: user.uid,
      phoneNumber: user.phoneNumber ?? '',
      isValid: isSessionValid,
      lastRefresh: DateTime.now(),
      expiresAt: _getTokenExpirationTime(user),
    );
  }

  /// Dispose resources
  void dispose() {
    _cancelSessionTimer();
    _sessionEventController.close();
  }

  // Private methods

  void _initializeSessionMonitoring() {
    // Listen to auth state changes
    _firebaseAuth.authStateChanges().listen((user) {
      if (user != null) {
        _resetSessionTimer();
        _sessionEventController.add(SessionEvent.started);
      } else {
        _cancelSessionTimer();
        _sessionEventController.add(SessionEvent.ended);
      }
    });
  }

  void _resetSessionTimer() {
    _cancelSessionTimer();
    
    _sessionTimer = Timer(_sessionTimeout, () {
      _sessionEventController.add(SessionEvent.expired);
    });
  }

  void _cancelSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = null;
  }

  bool _isTokenExpired(firebase_auth.User user) {
    try {
      final expirationTime = _getTokenExpirationTime(user);
      return DateTime.now().isAfter(expirationTime);
    } catch (e) {
      // If we can't determine expiration, assume expired for safety
      return true;
    }
  }

  DateTime _getTokenExpirationTime(firebase_auth.User user) {
    // Firebase tokens typically expire after 1 hour
    // We use metadata.lastSignInTime as a reference point
    final lastSignIn = user.metadata.lastSignInTime;
    if (lastSignIn != null) {
      return lastSignIn.add(const Duration(hours: 1));
    }
    
    // Fallback: assume token expires 1 hour from now
    return DateTime.now().add(const Duration(hours: 1));
  }
}

/// Session events that can occur
enum SessionEvent {
  started,
  refreshed,
  expired,
  invalidated,
  ended,
  reauthRequired,
}

/// Information about the current session
class SessionInfo {
  final String userId;
  final String phoneNumber;
  final bool isValid;
  final DateTime lastRefresh;
  final DateTime expiresAt;

  const SessionInfo({
    required this.userId,
    required this.phoneNumber,
    required this.isValid,
    required this.lastRefresh,
    required this.expiresAt,
  });

  /// Time remaining until session expires
  Duration get timeUntilExpiration {
    final now = DateTime.now();
    if (now.isAfter(expiresAt)) {
      return Duration.zero;
    }
    return expiresAt.difference(now);
  }

  /// Whether session will expire soon (within 5 minutes)
  bool get willExpireSoon {
    return timeUntilExpiration.inMinutes <= 5;
  }
}