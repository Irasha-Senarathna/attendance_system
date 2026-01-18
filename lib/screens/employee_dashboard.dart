import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../models/task_model.dart';
import '../models/shift_model.dart';
import '../models/user_model.dart';
import 'login_screen.dart'; // <-- Import login screen

class EmployeeDashboard extends StatefulWidget {
  final UserModel user;
  const EmployeeDashboard({super.key, required this.user});

  @override
  State<EmployeeDashboard> createState() => _EmployeeDashboardState();
}

class _EmployeeDashboardState extends State<EmployeeDashboard> {
  final DbService _db = DbService();
  bool hasCheckedIn = false;

  @override
  void initState() {
    super.initState();
    _checkTodayStatus();
  }

  // ---------------- CHECK TODAY STATUS ----------------
  void _checkTodayStatus() async {
    bool checkedInToday = await _db.hasCheckedInToday(widget.user.uid);
    setState(() => hasCheckedIn = checkedInToday);
  }

  // ---------------- CHECK IN ----------------
  void _handleCheckIn() async {
    await _db.markAttendance(widget.user.uid, widget.user.name, 'Check In');
    setState(() => hasCheckedIn = true);
  }

  // ---------------- CHECK OUT ----------------
  void _handleCheckOut() async {
    await _db.markAttendance(widget.user.uid, widget.user.name, 'Check Out');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Check Out successful! Logging out...")),
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Hello ${widget.user.name}, Employee Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Buttons for Check In / Check Out
            hasCheckedIn
                ? ElevatedButton(
              onPressed: _handleCheckOut,
              child: const Text('Check Out'),
            )
                : ElevatedButton(
              onPressed: _handleCheckIn,
              child: const Text('Check In'),
            ),

            const SizedBox(height: 20),

            // Show tasks only after check-in
            hasCheckedIn
                ? const Text(
              "Your Tasks for today:",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            )
                : Container(),

            const SizedBox(height: 10),

            hasCheckedIn
                ? Expanded(
              child: StreamBuilder<List<TaskModel>>(
                stream: _db.getTasksForUser(widget.user.uid),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final tasks = snapshot.data!;
                  if (tasks.isEmpty) return const Text("No tasks assigned today.");
                  return ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return CheckboxListTile(
                        title: Text(task.task),
                        value: task.completed,
                        onChanged: (val) => _db.updateTaskStatus(task.id, val ?? false),
                      );
                    },
                  );
                },
              ),
            )
                : Container(),

            const SizedBox(height: 20),

            // ---------------- SHIFTS ----------------
            hasCheckedIn
                ? const Text(
              "Your Assigned Shifts:",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            )
                : Container(),

            hasCheckedIn
                ? Expanded(
              child: StreamBuilder<List<ShiftModel>>(
                stream: _db.getShiftsForUser(widget.user.uid),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final shifts = snapshot.data!;
                  if (shifts.isEmpty) return const Text("No shifts assigned yet.");
                  return ListView.builder(
                    itemCount: shifts.length,
                    itemBuilder: (context, index) {
                      final s = shifts[index];
                      return ListTile(
                        leading: const Icon(Icons.schedule),
                        title: Text(s.shiftTime),
                        subtitle: Text(
                            "Date: ${s.date.toLocal().toString().split(' ')[0]}"),
                      );
                    },
                  );
                },
              ),
            )
                : Container(),
          ],
        ),
      ),
    );
  }
}
