import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../models/shift_model.dart';

class AssignShiftScreen extends StatefulWidget {
  const AssignShiftScreen({super.key});

  @override
  State<AssignShiftScreen> createState() => _AssignShiftScreenState();
}

class _AssignShiftScreenState extends State<AssignShiftScreen> {
  final _db = DbService();
  final _emailController = TextEditingController();
  final _shiftController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Assign Shift")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: "Employee Email",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _shiftController,
              decoration: const InputDecoration(
                labelText: "Shift Time (e.g., 9AM - 5PM)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text("Date: ${_selectedDate.toLocal().toString().split(' ')[0]}"),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) setState(() => _selectedDate = picked);
                  },
                  child: const Text("Select Date"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final email = _emailController.text.trim().toLowerCase();
                final shiftTime = _shiftController.text.trim();

                if (email.isEmpty || shiftTime.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please fill all fields")));
                  return;
                }

                final uid = await _db.getUidByEmail(email);
                if (uid == null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text("Employee not found")));
                  return;
                }

                await _db.addShift(ShiftModel(
                  id: '',
                  uid: uid,
                  shiftTime: shiftTime,
                  date: _selectedDate,
                ));

                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text("Shift assigned successfully")));
                _emailController.clear();
                _shiftController.clear();
              },
              child: const Text("Assign Shift"),
            ),
          ],
        ),
      ),
    );
  }
}
