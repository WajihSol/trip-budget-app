import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/local/trip_entity.dart';
import '../../data/local/expense_entity.dart';
import '../../data/repositories/trip_repository.dart';
import '../../core/utils.dart';
import 'expense_item.dart';

class TripDetailScreen extends StatelessWidget {
  final Trip trip;

  const TripDetailScreen({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final tripRepo = Provider.of<TripRepository>(context);

    return Scaffold(
      appBar: AppBar(title: Text(trip.title)),
      body: Column(
        children: [
          // Static Map Image Placeholder
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.grey[300],
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.map, size: 50, color: Colors.grey),
                  Text('Static Map View'),
                ],
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<List<Expense>>(
              stream: tripRepo.getExpensesForTrip(trip.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());

                final expenses = snapshot.data!;
                final totalSpent = expenses.fold(
                  0.0,
                  (sum, e) => sum + e.amount,
                );

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Total Spent: ${AppUtils.formatCurrency(totalSpent)} / ${AppUtils.formatCurrency(trip.budget)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          LinearProgressIndicator(
                            value: trip.budget > 0
                                ? (totalSpent / trip.budget).clamp(0.0, 1.0)
                                : 0,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: expenses.length,
                        itemBuilder: (context, index) =>
                            ExpenseItem(expense: expenses[index]),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showAddExpenseDialog(context, trip.id),
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context, String tripId) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String category = 'Food';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Expense'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: amountController,
                  decoration: const InputDecoration(labelText: 'Amount'),
                  keyboardType: TextInputType.number,
                ),
                DropdownButton<String>(
                  value: category,
                  items: ['Food', 'Transport', 'Hotel', 'Other']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => category = v!),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty &&
                  amountController.text.isNotEmpty) {
                final newExpense = Expense(
                  id: const Uuid().v4(),
                  tripId: tripId,
                  title: titleController.text,
                  amount: double.parse(amountController.text),
                  category: category,
                  isSynced: 0,
                );
                Provider.of<TripRepository>(
                  context,
                  listen: false,
                ).addExpense(newExpense);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
