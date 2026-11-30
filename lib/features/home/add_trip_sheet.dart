import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:uuid/uuid.dart'; // Add uuid to pubspec if not there, wait I added it.
import 'package:uuid/uuid.dart';
import '../../data/repositories/trip_repository.dart';
import '../../data/local/trip_entity.dart';
import '../auth/auth_provider.dart';
import '../../core/utils.dart';

class AddTripSheet extends StatefulWidget {
  const AddTripSheet({super.key});

  @override
  State<AddTripSheet> createState() => _AddTripSheetState();
}

class _AddTripSheetState extends State<AddTripSheet> {
  final _titleController = TextEditingController();
  final _destController = TextEditingController();
  final _budgetController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'New Trip',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Trip Title'),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: _destController,
              decoration: const InputDecoration(labelText: 'Destination'),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: _budgetController,
              decoration: const InputDecoration(labelText: 'Budget'),
              keyboardType: TextInputType.number,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            ListTile(
              title: Text(
                _selectedDate == null
                    ? 'Select Date'
                    : AppUtils.formatDate(_selectedDate!),
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                );
                if (date != null) {
                  setState(() => _selectedDate = date);
                }
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate() &&
                    _selectedDate != null) {
                  final authProvider = Provider.of<AuthProvider>(
                    context,
                    listen: false,
                  );
                  final tripRepo = Provider.of<TripRepository>(
                    context,
                    listen: false,
                  );

                  final newTrip = Trip(
                    id: const Uuid().v4(),
                    userId: authProvider.user!.uid,
                    title: _titleController.text,
                    destination: _destController.text,
                    budget: double.parse(_budgetController.text),
                    startDate: AppUtils.formatDate(_selectedDate!),
                    isSynced: 0,
                  );

                  await tripRepo.addTrip(newTrip);
                  if (mounted) Navigator.pop(context);
                }
              },
              child: const Text('Add Trip'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
