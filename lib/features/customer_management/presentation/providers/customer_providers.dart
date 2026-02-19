import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/customer.dart';

// Placeholder customer providers - will be implemented in customer management task
final customersProvider = StreamProvider<List<Customer>>((ref) {
  // Return empty stream for now
  return Stream.value([]);
});

final customerNotifierProvider = StateNotifierProvider<CustomerNotifier, AsyncValue<List<Customer>>>((ref) {
  return CustomerNotifier();
});

class CustomerNotifier extends StateNotifier<AsyncValue<List<Customer>>> {
  CustomerNotifier() : super(const AsyncValue.data([]));
  
  // Placeholder methods - will be implemented later
  Future<void> addCustomer(Customer customer) async {
    // TODO: Implement
  }
  
  Future<void> updateCustomer(Customer customer) async {
    // TODO: Implement
  }
  
  Future<void> deleteCustomer(String customerId) async {
    // TODO: Implement
  }
}