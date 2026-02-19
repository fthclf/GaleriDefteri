import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer.dart';
import '../repositories/customer_repository.dart';

class SearchCustomers {
  final CustomerRepository repository;

  SearchCustomers(this.repository);

  Future<Either<Failure, List<Customer>>> call(String query) async {
    if (query.trim().isEmpty) {
      return await repository.getSortedByCreationDate();
    }
    
    return await repository.search(query.trim());
  }
}