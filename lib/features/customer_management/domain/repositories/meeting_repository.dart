import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/repositories/base_repository.dart';
import '../entities/customer.dart';

/// Repository interface for meeting data operations
abstract class MeetingRepository extends BaseRepository<Meeting, String> {
  /// Retrieves all meetings for a specific customer, sorted chronologically
  Future<Either<Failure, List<Meeting>>> getByCustomerId(String customerId);

  /// Retrieves all meetings for a specific vehicle, sorted chronologically
  Future<Either<Failure, List<Meeting>>> getByVehicleId(String vehicleId);

  /// Retrieves meetings between a specific customer and vehicle
  Future<Either<Failure, List<Meeting>>> getByCustomerAndVehicle(String customerId, String vehicleId);

  /// Retrieves meetings within a date range
  Future<Either<Failure, List<Meeting>>> getByDateRange(DateTime startDate, DateTime endDate);

  /// Retrieves recent meetings (last N days)
  Future<Either<Failure, List<Meeting>>> getRecent(int days);

  /// Creates a meeting with automatic timestamp
  Future<Either<Failure, Meeting>> createWithAutoTimestamp({
    required String customerId,
    required String vehicleId,
    required String notlar,
    String? pazarlikBilgisi,
  });

  /// Searches meetings by notes content
  Future<Either<Failure, List<Meeting>>> searchByNotes(String query);

  /// Gets meeting count for a specific customer
  Future<Either<Failure, int>> getCustomerMeetingCount(String customerId);

  /// Gets meeting count for a specific vehicle
  Future<Either<Failure, int>> getVehicleMeetingCount(String vehicleId);

  /// Validates meeting relationship integrity (customer and vehicle exist)
  Future<Either<Failure, bool>> validateRelationshipIntegrity(String customerId, String vehicleId);

  /// Watches meetings for a specific customer
  Stream<Either<Failure, List<Meeting>>> watchByCustomerId(String customerId);

  /// Watches meetings for a specific vehicle
  Stream<Either<Failure, List<Meeting>>> watchByVehicleId(String vehicleId);

  /// Watches recent meetings
  Stream<Either<Failure, List<Meeting>>> watchRecent(int days);
}