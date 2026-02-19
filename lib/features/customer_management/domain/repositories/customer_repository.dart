import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/repositories/base_repository.dart';
import '../entities/customer.dart';

/// Repository interface for customer data operations
abstract class CustomerRepository extends BaseRepository<Customer, String> {
  /// Searches customers by name or phone number
  Future<Either<Failure, List<Customer>>> search(String query);

  /// Retrieves customers who have shown interest in a specific vehicle
  Future<Either<Failure, List<Customer>>> getInterestedInVehicle(String vehicleId);

  /// Adds a vehicle to customer's interested vehicles list
  Future<Either<Failure, Customer>> addInterestedVehicle(String customerId, String vehicleId);

  /// Removes a vehicle from customer's interested vehicles list
  Future<Either<Failure, Customer>> removeInterestedVehicle(String customerId, String vehicleId);

  /// Gets customers sorted by creation date (newest first)
  Future<Either<Failure, List<Customer>>> getSortedByCreationDate();

  /// Validates customer phone number format
  Future<Either<Failure, bool>> validatePhoneNumber(String phoneNumber);

  /// Checks if a customer with the given phone number already exists
  Future<Either<Failure, bool>> existsByPhoneNumber(String phoneNumber);

  /// Retrieves customer by phone number
  Future<Either<Failure, Customer?>> getByPhoneNumber(String phoneNumber);
}