import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/meeting_repository.dart';

class DeleteMeeting {
  final MeetingRepository repository;

  DeleteMeeting(this.repository);

  Future<Either<Failure, void>> call(String meetingId) async {
    try {
      // Check if meeting exists
      final meetingResult = await repository.getById(meetingId);
      
      return meetingResult.fold(
        (failure) => Left(failure),
        (meeting) async {
          if (meeting == null) {
            return Left(NotFoundFailure('Görüşme bulunamadı'));
          }

          return await repository.delete(meetingId);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}