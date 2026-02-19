import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure([List properties = const <dynamic>[]]);
  
  @override
  List<Object> get props => [];
}

// General failures
class ServerFailure extends Failure {}

class CacheFailure extends Failure {}

class NetworkFailure extends Failure {}

// Authentication failures
class AuthenticationFailure extends Failure {
  final String message;
  
  const AuthenticationFailure(this.message);
  
  @override
  List<Object> get props => [message];
}

class InvalidOtpFailure extends Failure {}

class OtpExpiredFailure extends Failure {}

class RateLimitExceededFailure extends Failure {}

// Validation failures
class ValidationFailure extends Failure {
  final String message;
  
  const ValidationFailure(this.message);
  
  @override
  List<Object> get props => [message];
}

// Permission failures
class PermissionDeniedFailure extends Failure {}

class MultiTenantViolationFailure extends Failure {}