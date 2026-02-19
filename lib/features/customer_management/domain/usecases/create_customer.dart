import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer.dart';
import '../repositories/customer_repository.dart';

class CreateCustomer {
  final CustomerRepository repository;

  CreateCustomer(this.repository);

  Future<Either<Failure, Customer>> call({
    required String ad,
    required String telefon,
    required String galleryId,
    List<String>? ilgilenilenAraclar,
  }) async {
    try {
      // Generate unique ID
      final customerId = DateTime.now().millisecondsSinceEpoch.toString();
      
      final customer = Customer(
        id: customerId,
        ad: ad.trim(),
        telefon: telefon.trim(),
        galleryId: galleryId,
        olusturmaTarihi: DateTime.now(),
        ilgilenilenAraclar: ilgilenilenAraclar ?? [],
      );

      return await repository.create(customer);
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}