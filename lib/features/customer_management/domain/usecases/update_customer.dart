import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer.dart';
import '../repositories/customer_repository.dart';

class UpdateCustomer {
  final CustomerRepository repository;

  UpdateCustomer(this.repository);

  Future<Either<Failure, Customer>> call({
    required String customerId,
    String? ad,
    String? telefon,
    List<String>? ilgilenilenAraclar,
  }) async {
    try {
      // Get existing customer
      final existingResult = await repository.getById(customerId);
      
      return existingResult.fold(
        (failure) => Left(failure),
        (existingCustomer) async {
          if (existingCustomer == null) {
            return Left(NotFoundFailure('Müşteri bulunamadı'));
          }

          final updatedCustomer = existingCustomer.copyWith(
            ad: ad?.trim(),
            telefon: telefon?.trim(),
            ilgilenilenAraclar: ilgilenilenAraclar,
          );

          return await repository.update(updatedCustomer);
        },
      );
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}