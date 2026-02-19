import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../errors/exceptions.dart';
import '../errors/failures.dart';
import '../constants/app_strings.dart';

/// Comprehensive error handling service with retry logic and Turkish error messages
class ErrorHandlingService {
  static const int _defaultMaxRetries = 3;
  static const Duration _defaultRetryDelay = Duration(seconds: 2);
  static const Duration _maxRetryDelay = Duration(seconds: 30);

  /// Execute operation with automatic retry logic
  static Future<T> executeWithRetry<T>(
    Future<T> Function() operation, {
    int maxRetries = _defaultMaxRetries,
    Duration initialDelay = _defaultRetryDelay,
    bool Function(dynamic error)? shouldRetry,
    void Function(int attempt, dynamic error)? onRetry,
  }) async {
    int attempt = 0;
    Duration currentDelay = initialDelay;

    while (attempt <= maxRetries) {
      try {
        return await operation();
      } catch (error) {
        attempt++;
        
        // Check if we should retry this error
        final shouldRetryError = shouldRetry?.call(error) ?? _shouldRetryByDefault(error);
        
        if (attempt > maxRetries || !shouldRetryError) {
          rethrow;
        }

        // Call retry callback
        onRetry?.call(attempt, error);

        // Wait before retry with exponential backoff
        await Future.delayed(currentDelay);
        currentDelay = Duration(
          milliseconds: (currentDelay.inMilliseconds * 1.5).round(),
        );
        
        // Cap the delay at maximum
        if (currentDelay > _maxRetryDelay) {
          currentDelay = _maxRetryDelay;
        }
      }
    }

    throw StateError('This should never be reached');
  }

  /// Execute operation with timeout and retry
  static Future<T> executeWithTimeoutAndRetry<T>(
    Future<T> Function() operation, {
    Duration timeout = const Duration(seconds: 30),
    int maxRetries = _defaultMaxRetries,
    Duration initialDelay = _defaultRetryDelay,
    bool Function(dynamic error)? shouldRetry,
    void Function(int attempt, dynamic error)? onRetry,
  }) async {
    return executeWithRetry(
      () => operation().timeout(timeout),
      maxRetries: maxRetries,
      initialDelay: initialDelay,
      shouldRetry: shouldRetry,
      onRetry: onRetry,
    );
  }

  /// Determine if error should be retried by default
  static bool _shouldRetryByDefault(dynamic error) {
    if (error is NetworkException) return true;
    if (error is ServerException) return true;
    if (error is TimeoutException) return true;
    if (error is SocketException) return true;
    if (error is HttpException && error.message.contains('500')) return true;
    
    // Don't retry authentication or validation errors
    if (error is AuthenticationException) return false;
    if (error is ValidationException) return false;
    if (error is PermissionDeniedException) return false;
    if (error is MultiTenantViolationException) return false;
    
    return false;
  }

  /// Convert exception to user-friendly Turkish error message
  static String getErrorMessage(dynamic error) {
    if (error is AuthenticationException) {
      return _getAuthenticationErrorMessage(error);
    }
    
    if (error is ValidationException) {
      return error.message.isNotEmpty ? error.message : AppStrings.validationError;
    }
    
    if (error is NetworkException || error is SocketException) {
      return AppStrings.networkError;
    }
    
    if (error is ServerException || error is HttpException) {
      return AppStrings.serverError;
    }
    
    if (error is TimeoutException) {
      return 'İşlem zaman aşımına uğradı. Lütfen tekrar deneyin.';
    }
    
    if (error is PermissionDeniedException) {
      return 'Bu işlem için yetkiniz yok.';
    }
    
    if (error is MultiTenantViolationException) {
      return 'Veri güvenliği ihlali tespit edildi.';
    }
    
    if (error is CacheException) {
      return 'Yerel veri hatası. Uygulama yeniden başlatılıyor.';
    }
    
    // Handle specific Firebase errors
    if (error.toString().contains('firebase')) {
      return _getFirebaseErrorMessage(error.toString());
    }
    
    // Handle specific network errors
    if (error.toString().contains('connection')) {
      return 'Bağlantı hatası. İnternet bağlantınızı kontrol edin.';
    }
    
    if (error.toString().contains('timeout')) {
      return 'İşlem zaman aşımına uğradı. Lütfen tekrar deneyin.';
    }
    
    // Log unknown errors in debug mode
    if (kDebugMode) {
      debugPrint('Unknown error: $error');
    }
    
    return AppStrings.unknownError;
  }

  /// Get authentication-specific error messages
  static String _getAuthenticationErrorMessage(AuthenticationException error) {
    final message = error.message.toLowerCase();
    
    if (message.contains('invalid-phone-number')) {
      return AppStrings.invalidPhoneNumber;
    }
    
    if (message.contains('invalid-verification-code')) {
      return AppStrings.invalidOtpCode;
    }
    
    if (message.contains('too-many-requests')) {
      return AppStrings.tooManyAttempts;
    }
    
    if (message.contains('session-expired')) {
      return 'Oturumunuz sona erdi. Lütfen tekrar giriş yapın.';
    }
    
    if (message.contains('user-disabled')) {
      return 'Hesabınız devre dışı bırakıldı. Destek ile iletişime geçin.';
    }
    
    return error.message.isNotEmpty ? error.message : AppStrings.authenticationFailed;
  }

  /// Get Firebase-specific error messages
  static String _getFirebaseErrorMessage(String error) {
    if (error.contains('permission-denied')) {
      return 'Bu işlem için yetkiniz yok.';
    }
    
    if (error.contains('unavailable')) {
      return 'Sunucu şu anda kullanılamıyor. Lütfen daha sonra tekrar deneyin.';
    }
    
    if (error.contains('deadline-exceeded')) {
      return 'İşlem zaman aşımına uğradı. Lütfen tekrar deneyin.';
    }
    
    if (error.contains('resource-exhausted')) {
      return 'Sistem yoğunluğu nedeniyle işlem gerçekleştirilemedi.';
    }
    
    if (error.contains('not-found')) {
      return 'İstenen veri bulunamadı.';
    }
    
    if (error.contains('already-exists')) {
      return AppStrings.duplicateEntry;
    }
    
    return AppStrings.serverError;
  }

  /// Validate field and return Turkish error message
  static String? validateField(String? value, FieldValidationType type, {Map<String, dynamic>? options}) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.requiredField;
    }

    switch (type) {
      case FieldValidationType.phoneNumber:
        return _validatePhoneNumber(value);
      case FieldValidationType.plaka:
        return _validatePlaka(value);
      case FieldValidationType.price:
        return _validatePrice(value);
      case FieldValidationType.year:
        return _validateYear(value);
      case FieldValidationType.name:
        return _validateName(value);
      case FieldValidationType.otpCode:
        return _validateOtpCode(value);
      case FieldValidationType.custom:
        final validator = options?['validator'] as String? Function(String)?;
        return validator?.call(value);
    }
  }

  /// Validate Turkish phone number
  static String? _validatePhoneNumber(String value) {
    final cleanValue = value.replaceAll(RegExp(r'[^\d]'), '');
    
    if (cleanValue.length != 10) {
      return 'Telefon numarası 10 haneli olmalı';
    }
    
    if (!cleanValue.startsWith('5')) {
      return 'Telefon numarası 5 ile başlamalı';
    }
    
    return null;
  }

  /// Validate Turkish license plate
  static String? _validatePlaka(String value) {
    final cleanValue = value.trim().toUpperCase();
    
    // Turkish plate format: 34 ABC 123 or 34ABC123
    final plateRegex = RegExp(r'^\d{2}\s?[A-Z]{1,3}\s?\d{1,4}$');
    
    if (!plateRegex.hasMatch(cleanValue)) {
      return 'Geçersiz plaka formatı (örn: 34 ABC 123)';
    }
    
    return null;
  }

  /// Validate price field
  static String? _validatePrice(String value) {
    final cleanValue = value.replaceAll(RegExp(r'[^\d,.]'), '');
    final numericValue = double.tryParse(cleanValue.replaceAll(',', '.'));
    
    if (numericValue == null) {
      return 'Geçersiz fiyat formatı';
    }
    
    if (numericValue <= 0) {
      return 'Fiyat sıfırdan büyük olmalı';
    }
    
    if (numericValue > 10000000) {
      return 'Fiyat çok yüksek';
    }
    
    return null;
  }

  /// Validate year field
  static String? _validateYear(String value) {
    final year = int.tryParse(value);
    final currentYear = DateTime.now().year;
    
    if (year == null) {
      return 'Geçersiz yıl formatı';
    }
    
    if (year < 1950) {
      return 'Yıl 1950\'den küçük olamaz';
    }
    
    if (year > currentYear + 1) {
      return 'Yıl gelecek yıldan büyük olamaz';
    }
    
    return null;
  }

  /// Validate name field
  static String? _validateName(String value) {
    final cleanValue = value.trim();
    
    if (cleanValue.length < 2) {
      return 'Ad en az 2 karakter olmalı';
    }
    
    if (cleanValue.length > 50) {
      return 'Ad en fazla 50 karakter olabilir';
    }
    
    // Check for valid Turkish characters
    final nameRegex = RegExp(r'^[a-zA-ZçğıöşüÇĞIİÖŞÜ\s]+$');
    if (!nameRegex.hasMatch(cleanValue)) {
      return 'Ad sadece harf içerebilir';
    }
    
    return null;
  }

  /// Validate OTP code
  static String? _validateOtpCode(String value) {
    final cleanValue = value.replaceAll(RegExp(r'[^\d]'), '');
    
    if (cleanValue.length != 6) {
      return 'Doğrulama kodu 6 haneli olmalı';
    }
    
    return null;
  }

  /// Create validation exception with Turkish message
  static ValidationException createValidationException(String field, String message) {
    return ValidationException('$field: $message');
  }

  /// Handle and log error appropriately
  static void handleError(dynamic error, {String? context, bool shouldLog = true}) {
    if (shouldLog) {
      _logError(error, context);
    }
    
    // Report critical errors in production
    if (kReleaseMode && _isCriticalError(error)) {
      _reportCriticalError(error, context);
    }
  }

  /// Log error with context
  static void _logError(dynamic error, String? context) {
    final timestamp = DateTime.now().toIso8601String();
    final contextInfo = context != null ? ' [Context: $context]' : '';
    
    if (kDebugMode) {
      debugPrint('[$timestamp] ERROR$contextInfo: $error');
      if (error is Error) {
        debugPrint('Stack trace: ${error.stackTrace}');
      }
    }
  }

  /// Check if error is critical and should be reported
  static bool _isCriticalError(dynamic error) {
    return error is MultiTenantViolationException ||
           error is PermissionDeniedException ||
           (error is ServerException && error.toString().contains('500'));
  }

  /// Report critical error to monitoring service
  static void _reportCriticalError(dynamic error, String? context) {
    // In a real app, this would send to Firebase Crashlytics or similar
    // For now, we'll just log it
    debugPrint('CRITICAL ERROR: $error${context != null ? ' [Context: $context]' : ''}');
  }

  /// Create network error with retry suggestion
  static NetworkException createNetworkError([String? message]) {
    return NetworkException();
  }

  /// Create server error with appropriate message
  static ServerException createServerError([String? message]) {
    return ServerException();
  }

  /// Create authentication error with specific message
  static AuthenticationException createAuthError(String message) {
    return AuthenticationException(message);
  }

  /// Create validation error with field-specific message
  static ValidationException createValidationError(String message) {
    return ValidationException(message);
  }
}

/// Field validation types
enum FieldValidationType {
  phoneNumber,
  plaka,
  price,
  year,
  name,
  otpCode,
  custom,
}