import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/customer.dart';

class CustomerInfoCard extends StatelessWidget {
  final Customer customer;

  const CustomerInfoCard({
    super.key,
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Müşteri Bilgileri',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Customer details
            _InfoRow(
              icon: Icons.person,
              label: 'Ad Soyad',
              value: customer.ad,
              color: theme.colorScheme.primary,
            ),
            
            const SizedBox(height: 12),
            
            _InfoRow(
              icon: Icons.phone,
              label: 'Telefon',
              value: _formatPhoneNumber(customer.telefon),
              color: Colors.green,
              onTap: () => _callCustomer(context, customer.telefon),
            ),
            
            const SizedBox(height: 12),
            
            _InfoRow(
              icon: Icons.calendar_today,
              label: 'Kayıt Tarihi',
              value: DateFormat('dd/MM/yyyy').format(customer.olusturmaTarihi),
              color: theme.colorScheme.secondary,
            ),
            
            const SizedBox(height: 12),
            
            _InfoRow(
              icon: Icons.access_time,
              label: 'Müşteri Süresi',
              value: _getCustomerDuration(customer.olusturmaTarihi),
              color: Colors.blue,
            ),
            
            const SizedBox(height: 16),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _callCustomer(context, customer.telefon),
                    icon: const Icon(Icons.call, size: 18),
                    label: const Text('Ara'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _messageCustomer(context, customer.telefon),
                    icon: const Icon(Icons.message, size: 18),
                    label: const Text('Mesaj'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      side: const BorderSide(color: Colors.blue),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatPhoneNumber(String phoneNumber) {
    // Remove all non-digit characters
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    if (cleanPhone.length == 10) {
      // Format as (5XX) XXX XX XX
      return '(${cleanPhone.substring(0, 3)}) ${cleanPhone.substring(3, 6)} ${cleanPhone.substring(6, 8)} ${cleanPhone.substring(8)}';
    } else if (cleanPhone.length == 11 && cleanPhone.startsWith('0')) {
      // Format as (05XX) XXX XX XX
      return '(${cleanPhone.substring(0, 4)}) ${cleanPhone.substring(4, 7)} ${cleanPhone.substring(7, 9)} ${cleanPhone.substring(9)}';
    }
    
    return phoneNumber; // Return as-is if format is unclear
  }

  String _getCustomerDuration(DateTime creationDate) {
    final now = DateTime.now();
    final difference = now.difference(creationDate);
    
    if (difference.inDays == 0) {
      return 'Bugün eklendi';
    } else if (difference.inDays == 1) {
      return '1 gün';
    } else if (difference.inDays < 30) {
      return '${difference.inDays} gün';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months ay';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years yıl';
    }
  }

  void _callCustomer(BuildContext context, String phoneNumber) {
    // TODO: Implement phone call functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Arama özelliği yakında eklenecek'),
      ),
    );
  }

  void _messageCustomer(BuildContext context, String phoneNumber) {
    // TODO: Implement SMS functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mesaj özelliği yakında eklenecek'),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    Widget content = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right,
              color: color,
              size: 20,
            ),
        ],
      ),
    );
    
    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: content,
      );
    }
    
    return content;
  }
}