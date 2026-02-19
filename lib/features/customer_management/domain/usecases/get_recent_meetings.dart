import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer.dart';
import '../repositories/meeting_repository.dart';

class GetRecentMeetings {
  final MeetingRepository repository;

  GetRecentMeetings(this.repository);

  /// Gets recent meetings (last N days), sorted chronologically (newest first)
  Future<Either<Failure, List<Meeting>>> call(int days) async {
    return await repository.getRecent(days);
  }

  /// Watches recent meetings in real-time
  Stream<Either<Failure, List<Meeting>>> watch(int days) {
    return repository.watchRecent(days);
  }

  /// Gets meetings within a specific date range
  Future<Either<Failure, List<Meeting>>> getByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    return await repository.getByDateRange(startDate, endDate);
  }
}