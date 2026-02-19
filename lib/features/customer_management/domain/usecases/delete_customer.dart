import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/customer_repository.dart';
import '../repositories/meeting_repository.dart';

class DeleteCustomer {
  final CustomerRepository customerRepository;
  final MeetingRepository meetingRepository;

  DeleteCustomer({
    required this.customerRepository,
    required this.meetingRepository,
  });

  Future<Either<Failure, void>> call(String customerId) async {
    try {
      // Check if customer exists
      final customerResult = await customerRepository.getById(customerId);
      
      return customerResult.fold(
        (failure) => Left(failure),
        (customer) async {
          if (customer == null) {
            return Left(NotFoundFailure('Müşteri bulunamadı'));
          }

          // Check if customer has any meetings
          final meetingsResult = await meetingRepository.getByCustomerId(customerId);
          
          return meetingsResult.fold(
            (failure) => Left(failure),
            (meetings) async {
              if (meetings.isNotEmpty) {
                return Left(ValidationFailure(
                  'Bu müşterinin görüşme kayıtları bulunmaktadır. Önce görüşmeleri siliniz.',
                ));
              }

              // Safe to delete customer
              return await customerRepository.delete(customerId);
            },
          );
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}