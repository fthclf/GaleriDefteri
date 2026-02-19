class ServerException implements Exception {}

class CacheException implements Exception {}

class NetworkException implements Exception {}

class AuthenticationException implements Exception {
  final String message;
  
  const AuthenticationException(this.message);
}

class ValidationException implements Exception {
  final String message;
  
  const ValidationException(this.message);
}

class PermissionDeniedException implements Exception {}

class MultiTenantViolationException implements Exception {}