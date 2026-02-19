import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer.dart';
import '../repositories/meeting_repository.dart';

class SearchMeetings {
  final MeetingRepository repository;

  SearchMeetings(this.repository);

  /// Searches meetings by notes content
  Future<Either<Failure, List<Meeting>>> call(String query) async {
    if (query.trim().isEmpty) {
      return await repository.getAll();
    }
    
    return await repository.searchByNotes(query.trim());
  }
}