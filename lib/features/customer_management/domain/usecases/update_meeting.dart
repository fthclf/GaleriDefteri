import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer.dart';
import '../repositories/meeting_repository.dart';

class UpdateMeeting {
  final MeetingRepository repository;

  UpdateMeeting(this.repository);

  Future<Either<Failure, Meeting>> call({
    required String meetingId,
    String? notlar,
    String? pazarlikBilgisi,
  }) async {
    try {
      // Get existing meeting
      final existingResult = await repository.getById(meetingId);
      
      return existingResult.fold(
        (failure) => Left(failure),
        (existingMeeting) async {
          if (existingMeeting == null) {
            return Left(NotFoundFailure('Görüşme bulunamadı'));
          }

          final updatedMeeting = existingMeeting.copyWith(
            notlar: notlar?.trim(),
            pazarlikBilgisi: pazarlikBilgisi?.trim(),
          );

          return await repository.update(updatedMeeting);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}