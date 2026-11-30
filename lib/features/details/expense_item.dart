import 'package:flutter/material.dart';
import '../../data/local/expense_entity.dart';
import '../../core/utils.dart';

class ExpenseItem extends StatelessWidget {
  final Expense expense;

  const ExpenseItem({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        radius: 20,
        child: Icon(_getCategoryIcon(expense.category), size: 16),
      ),
      title: Text(expense.title),
      subtitle: Text(expense.category),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppUtils.formatCurrency(expense.amount),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          expense.isSynced == 1
              ? const Icon(Icons.cloud_done, size: 16, color: Colors.green)
              : const Icon(Icons.cloud_off, size: 16, color: Colors.grey),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_bus;
      case 'hotel':
        return Icons.hotel;
      default:
        return Icons.attach_money;
    }
  }
}
