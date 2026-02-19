import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer.dart';
import '../repositories/meeting_repository.dart';

class GetMeetingById {
  final MeetingRepository repository;

  GetMeetingById(this.repository);

  Future<Either<Failure, Meeting?>> call(String meetingId) async {
    return await repository.getById(meetingId);
  }
}