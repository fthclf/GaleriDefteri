import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/vehicle.dart';

class VehicleExpensesCard extends StatelessWidget {
  final Vehicle vehicle;

  const VehicleExpensesCard({
    super.key,
    required this.vehicle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormatter = NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '₺',
      decimalDigits: 2,
    );
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Masraflar',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (vehicle.masraflar.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${vehicle.masraflar.length} adet',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            if (vehicle.masraflar.isEmpty) ...[
              // Empty state
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 48,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Henüz masraf eklenmemiş',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Araç için yapılan masrafları buradan takip edebilirsiniz',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Expenses list
              ...vehicle.masraflar.map((expense) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ExpenseItem(
                  expense: expense,
                  currencyFormatter: currencyFormatter,
                ),
              )),
              
              const SizedBox(height: 8),
              const Divider(),
              const SizedBox(height: 8),
              
              // Total expenses
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Toplam Masraf',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    currencyFormatter.format(
                      vehicle.masraflar.fold(0.0, (sum, expense) => sum + expense.amount),
                    ),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ],
            
            const SizedBox(height: 16),
            
            // Add expense button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  _showAddExpenseDialog(context);
                },
                icon: const Icon(Icons.add),
                label: const Text('Masraf Ekle'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context) {
    // TODO: Implement add expense dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Masraf ekleme özelliği yakında eklenecek'),
      ),
    );
  }
}

class _ExpenseItem extends StatelessWidget {
  final Expense expense;
  final NumberFormat currencyFormatter;

  const _ExpenseItem({
    required this.expense,
    required this.currencyFormatter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getExpenseTypeColor(expense.tur).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getExpenseTypeIcon(expense.tur),
              color: _getExpenseTypeColor(expense.tur),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.aciklama,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      _getExpenseTypeText(expense.tur),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: _getExpenseTypeColor(expense.tur),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '•',
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('dd/MM/yyyy').format(expense.tarih),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            currencyFormatter.format(expense.amount),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _getExpenseTypeColor(expense.tur),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getExpenseTypeIcon(ExpenseType type) {
    switch (type) {
      case ExpenseType.ekspertiz:
        return Icons.assignment;
      case ExpenseType.bakim:
        return Icons.build;
      case ExpenseType.vergi:
        return Icons.account_balance;
      case ExpenseType.sigorta:
        return Icons.security;
      case ExpenseType.diger:
        return Icons.more_horiz;
    }
  }

  Color _getExpenseTypeColor(ExpenseType type) {
    switch (type) {
      case ExpenseType.ekspertiz:
        return Colors.blue;
      case ExpenseType.bakim:
        return Colors.orange;
      case ExpenseType.vergi:
        return Colors.red;
      case ExpenseType.sigorta:
        return Colors.green;
      case ExpenseType.diger:
        return Colors.grey;
    }
  }

  String _getExpenseTypeText(ExpenseType type) {
    switch (type) {
      case ExpenseType.ekspertiz:
        return 'Ekspertiz';
      case ExpenseType.bakim:
        return 'Bakım';
      case ExpenseType.vergi:
        return 'Vergi';
      case ExpenseType.sigorta:
        return 'Sigorta';
      case ExpenseType.diger:
        return 'Diğer';
    }
  }
}