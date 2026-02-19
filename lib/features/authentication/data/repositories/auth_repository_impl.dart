import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDatasource _firebaseAuthDatasource;
  final NetworkInfo _networkInfo;

  AuthRepositoryImpl({
    required FirebaseAuthDatasource firebaseAuthDatasource,
    required NetworkInfo networkInfo,
  })  : _firebaseAuthDatasource = firebaseAuthDatasource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, void>> sendOTP(String phoneNumber) async {
    try {
      // Check network connectivity
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      await _firebaseAuthDatasource.sendOTP(phoneNumber);
      return const Right(null);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on AuthenticationException catch (e) {
      // Check for specific authentication failures
      if (e.message.contains('Çok fazla hatalı deneme') || 
          e.message.contains('Çok sık OTP talebi')) {
        return Left(RateLimitExceededFailure());
      }
      return Left(AuthenticationFailure(e.message));
    } on NetworkException {
      return Left(NetworkFailure());
    } on ServerException {
      return Left(ServerFailure());
    } catch (e) {
      return Left(AuthenticationFailure('Beklenmeyen hata: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User>> verifyOTP(String phoneNumber, String otp) async {
    try {
      // Check network connectivity
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure());
      }

      final user = await _firebaseAuthDatasource.verifyOTP(phoneNumber, otp);
      return Right(user);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on AuthenticationException catch (e) {
      // Check for specific authentication failures
      if (e.message.contains('Geçersiz doğrulama kodu')) {
        return Left(InvalidOtpFailure());
      }
      if (e.message.contains('süresi doldu')) {
        return Left(OtpExpiredFailure());
      }
      if (e.message.contains('Çok fazla hatalı deneme')) {
        return Left(RateLimitExceededFailure());
      }
      return Left(AuthenticationFailure(e.message));
    } on NetworkException {
      return Left(NetworkFailure());
    } on ServerException {
      return Left(ServerFailure());
    } catch (e) {
      return Left(AuthenticationFailure('Beklenmeyen hata: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _firebaseAuthDatasource.signOut();
      return const Right(null);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(e.message));
    } catch (e) {
      return Left(AuthenticationFailure('Çıkış yapılamadı: ${e.toString()}'));
    }
  }

  @override
  Stream<User?> get authStateChanges {
    return _firebaseAuthDatasource.authStateChanges;
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      final user = await _firebaseAuthDatasource.getCurrentUser();
      return Right(user);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(e.message));
    } catch (e) {
      return Left(AuthenticationFailure('Kullanıcı bilgisi alınamadı: ${e.toString()}'));
    }
  }
}