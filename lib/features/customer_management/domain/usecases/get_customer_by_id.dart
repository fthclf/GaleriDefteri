import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer.dart';
import '../repositories/customer_repository.dart';

class GetCustomerById {
  final CustomerRepository repository;

  GetCustomerById(this.repository);

  Future<Either<Failure, Customer?>> call(String customerId) async {
    return await repository.getById(customerId);
  }
}