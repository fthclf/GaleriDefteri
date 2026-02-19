import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, void>> sendOTP(String phoneNumber);
  Future<Either<Failure, User>> verifyOTP(String phoneNumber, String otp);
  Future<Either<Failure, void>> signOut();
  Stream<User?> get authStateChanges;
  Future<Either<Failure, User?>> getCurrentUser();
}