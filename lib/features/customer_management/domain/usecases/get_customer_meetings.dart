import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer.dart';
import '../repositories/meeting_repository.dart';

class GetCustomerMeetings {
  final MeetingRepository repository;

  GetCustomerMeetings(this.repository);

  /// Gets all meetings for a specific customer, sorted chronologically (newest first)
  Future<Either<Failure, List<Meeting>>> call(String customerId) async {
    return await repository.getByCustomerId(customerId);
  }

  /// Gets meeting count for a specific customer
  Future<Either<Failure, int>> getCount(String customerId) async {
    return await repository.getCustomerMeetingCount(customerId);
  }

  /// Watches meetings for a specific customer in real-time
  Stream<Either<Failure, List<Meeting>>> watch(String customerId) {
    return repository.watchByCustomerId(customerId);
  }
}