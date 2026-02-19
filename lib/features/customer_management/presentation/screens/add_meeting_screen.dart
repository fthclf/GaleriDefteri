import 'package:flutter/material.dart';
import '../../domain/entities/customer.dart';

class AddMeetingScreen extends StatelessWidget {
  final Customer customer;

  const AddMeetingScreen({
    super.key,
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${customer.ad} - Görüşme Ekle'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: const Center(
        child: Text(
          'Görüşme Ekleme Formu\n(Yakında)',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}