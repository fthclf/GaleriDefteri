import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer.dart';
import '../repositories/meeting_repository.dart';

class CreateMeeting {
  final MeetingRepository repository;

  CreateMeeting(this.repository);

  Future<Either<Failure, Meeting>> call({
    required String customerId,
    required String vehicleId,
    required String notlar,
    String? pazarlikBilgisi,
  }) async {
    return await repository.createWithAutoTimestamp(
      customerId: customerId,
      vehicleId: vehicleId,
      notlar: notlar.trim(),
      pazarlikBilgisi: pazarlikBilgisi?.trim(),
    );
  }
}