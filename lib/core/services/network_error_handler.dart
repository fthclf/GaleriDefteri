import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../errors/exceptions.dart';
import '../network/network_info.dart';
import 'error_handling_service.dart';

/// Specialized network error handler with connectivity monitoring
class NetworkErrorHandler {
  static final Connectivity _connectivity = Connectivity();
  static final StreamController<NetworkStatus> _statusController = 
      StreamController<NetworkStatus>.broadcast();
  
  static StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  static NetworkStatus _currentStatus = NetworkStatus.unknown;
  
  /// Stream of network status changes
  static Stream<NetworkStatus> get statusStream => _statusController.stream;
  
  /// Current network status
  static NetworkStatus get currentStatus => _currentStatus;
  
  /// Initialize network monitoring
  static void initialize() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (ConnectivityResult result) {
        final newStatus = _mapConnectivityResult(result);
        if (newStatus != _currentStatus) {
          _currentStatus = newStatus;
          _statusController.add(newStatus);
        }
      },
    );
    
    // Check initial connectivity
    _checkInitialConnectivity();
  }
  
  /// Dispose resources
  static void dispose() {
    _connectivitySubscription?.cancel();
    _statusController.close();
  }
  
  /// Check initial connectivity status
  static Future<void> _checkInitialConnectivity() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      final isConnected = connectivityResult != ConnectivityResult.none;
      _currentStatus = isConnected ? NetworkStatus.connected : NetworkStatus.disconnected;
      _statusController.add(_currentStatus);
    } catch (e) {
      _currentStatus = NetworkStatus.unknown;
      _statusController.add(_currentStatus);
    }
  }
  
  /// Map connectivity result to network status
  static NetworkStatus _mapConnectivityResult(ConnectivityResult result) {
    switch (result) {
      case ConnectivityResult.wifi:
      case ConnectivityResult.mobile:
      case ConnectivityResult.ethernet:
        return NetworkStatus.connected;
      case ConnectivityResult.none:
        return NetworkStatus.disconnected;
      default:
        return NetworkStatus.unknown;
    }
  }
  
  /// Execute network operation with comprehensive error handling
  static Future<T> executeNetworkOperation<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 2),
    Duration timeout = const Duration(seconds: 30),
    bool requiresConnection = true,
    String? operationName,
  }) async {
    // Check connectivity if required
    if (requiresConnection) {
      final connectivityResult = await _connectivity.checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        throw NetworkException();
      }
    }
    
    return ErrorHandlingService.executeWithTimeoutAndRetry(
      operation,
      timeout: timeout,
      maxRetries: maxRetries,
      initialDelay: initialDelay,
      shouldRetry: (error) => _shouldRetryNetworkError(error),
      onRetry: (attempt, error) {
        if (kDebugMode && operationName != null) {
          debugPrint('Retrying $operationName (attempt $attempt): $error');
        }
      },
    );
  }
  
  /// Determine if network error should be retried
  static bool _shouldRetryNetworkError(dynamic error) {
    // Always retry network connectivity issues
    if (error is NetworkException) return true;
    if (error is SocketException) return true;
    if (error is TimeoutException) return true;
    
    // Retry specific HTTP errors
    if (error is HttpException) {
      final statusCode = _extractStatusCode(error.message);
      return _isRetryableHttpStatus(statusCode);
    }
    
    // Retry server errors but not client errors
    if (error.toString().contains('500') || 
        error.toString().contains('502') ||
        error.toString().contains('503') ||
        error.toString().contains('504')) {
      return true;
    }
    
    // Don't retry authentication or permission errors
    if (error.toString().contains('401') ||
        error.toString().contains('403') ||
        error.toString().contains('404')) {
      return false;
    }
    
    return false;
  }
  
  /// Extract HTTP status code from error message
  static int? _extractStatusCode(String message) {
    final regex = RegExp(r'(\d{3})');
    final match = regex.firstMatch(message);
    return match != null ? int.tryParse(match.group(1)!) : null;
  }
  
  /// Check if HTTP status code is retryable
  static bool _isRetryableHttpStatus(int? statusCode) {
    if (statusCode == null) return false;
    
    // Retry server errors (5xx)
    if (statusCode >= 500 && statusCode < 600) return true;
    
    // Retry specific client errors
    if (statusCode == 408 || // Request Timeout
        statusCode == 429) {  // Too Many Requests
      return true;
    }
    
    return false;
  }
  
  /// Handle network error and provide user-friendly message
  static String handleNetworkError(dynamic error, {String? operationContext}) {
    ErrorHandlingService.handleError(error, context: operationContext);
    
    if (error is SocketException) {
      if (error.osError?.errorCode == 7) {
        return 'Sunucuya bağlanılamıyor. İnternet bağlantınızı kontrol edin.';
      }
      if (error.osError?.errorCode == 61) {
        return 'Sunucu bağlantısı reddedildi. Lütfen daha sonra tekrar deneyin.';
      }
      return 'Ağ bağlantısı hatası. İnternet bağlantınızı kontrol edin.';
    }
    
    if (error is TimeoutException) {
      return 'Bağlantı zaman aşımına uğradı. İnternet hızınızı kontrol edin.';
    }
    
    if (error is HttpException) {
      final statusCode = _extractStatusCode(error.message);
      return _getHttpErrorMessage(statusCode);
    }
    
    return ErrorHandlingService.getErrorMessage(error);
  }
  
  /// Get user-friendly HTTP error message
  static String _getHttpErrorMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Geçersiz istek. Lütfen girdiğiniz bilgileri kontrol edin.';
      case 401:
        return 'Oturumunuz sona erdi. Lütfen tekrar giriş yapın.';
      case 403:
        return 'Bu işlem için yetkiniz yok.';
      case 404:
        return 'İstenen veri bulunamadı.';
      case 408:
        return 'İstek zaman aşımına uğradı. Lütfen tekrar deneyin.';
      case 429:
        return 'Çok fazla istek gönderildi. Lütfen biraz bekleyin.';
      case 500:
        return 'Sunucu hatası. Lütfen daha sonra tekrar deneyin.';
      case 502:
        return 'Sunucu geçici olarak kullanılamıyor.';
      case 503:
        return 'Servis şu anda bakımda. Lütfen daha sonra tekrar deneyin.';
      case 504:
        return 'Sunucu yanıt vermiyor. Lütfen tekrar deneyin.';
      default:
        return 'Sunucu hatası oluştu. Lütfen tekrar deneyin.';
    }
  }
  
  /// Wait for network connection to be restored
  static Future<void> waitForConnection({
    Duration timeout = const Duration(minutes: 2),
    Duration checkInterval = const Duration(seconds: 5),
  }) async {
    final completer = Completer<void>();
    Timer? timeoutTimer;
    Timer? checkTimer;
    StreamSubscription<NetworkStatus>? statusSubscription;
    
    // Set up timeout
    timeoutTimer = Timer(timeout, () {
      if (!completer.isCompleted) {
        completer.completeError(TimeoutException('Network connection timeout'));
      }
    });
    
    // Listen for status changes
    statusSubscription = statusStream.listen((status) {
      if (status == NetworkStatus.connected && !completer.isCompleted) {
        completer.complete();
      }
    });
    
    // Periodic connectivity check
    checkTimer = Timer.periodic(checkInterval, (timer) async {
      final connectivityResult = await _connectivity.checkConnectivity();
      final isConnected = connectivityResult != ConnectivityResult.none;
      if (isConnected && !completer.isCompleted) {
        completer.complete();
      }
    });
    
    try {
      // Check if already connected
      final connectivityResult = await _connectivity.checkConnectivity();
      final isConnected = connectivityResult != ConnectivityResult.none;
      if (isConnected) {
        completer.complete();
      }
      
      await completer.future;
    } finally {
      timeoutTimer?.cancel();
      checkTimer?.cancel();
      statusSubscription?.cancel();
    }
  }
  
  /// Execute operation when network is available
  static Future<T> executeWhenOnline<T>(
    Future<T> Function() operation, {
    Duration waitTimeout = const Duration(minutes: 2),
    int maxRetries = 3,
    String? operationName,
  }) async {
    // Wait for connection if not available
    final connectivityResult = await _connectivity.checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      await waitForConnection(timeout: waitTimeout);
    }
    
    return executeNetworkOperation(
      operation,
      maxRetries: maxRetries,
      operationName: operationName,
    );
  }
  
  /// Check if device has internet connection
  static Future<bool> hasInternetConnection() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }
  
  /// Get network connection type
  static Future<String> getConnectionType() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    switch (connectivityResult) {
      case ConnectivityResult.wifi:
        return 'WiFi';
      case ConnectivityResult.mobile:
        return 'Mobil Veri';
      case ConnectivityResult.ethernet:
        return 'Ethernet';
      case ConnectivityResult.none:
        return 'Bağlantı Yok';
      default:
        return 'Bilinmeyen';
    }
  }
}

/// Network status enumeration
enum NetworkStatus {
  connected,
  disconnected,
  unknown,
}