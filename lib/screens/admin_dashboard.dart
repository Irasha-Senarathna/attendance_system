import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/db_service.dart';
import 'manage_employees_screen.dart';
import 'attendance_reports_screen.dart';
import '../models/task_model.dart';
import 'assign_shift_screen.dart'; // new import

class AdminDashboard extends StatelessWidget {
  final UserModel user;
  const AdminDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final _db = DbService();
    final _taskController = TextEditingController();
    final _emailController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: Text('Hello Admin ${user.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              ElevatedButton(
                onPressed: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const ManageEmployeesScreen())),
                child: const Text('Manage Employees'),
              ),
              const SizedBox(height: 20),

              // ------------------- Assign Task -------------------
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: "Employee Email",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _taskController,
                decoration: const InputDecoration(
                  labelText: "Task Description",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () async {
                  final email = _emailController.text.trim().toLowerCase();
                  final taskDesc = _taskController.text.trim();
                  if (email.isEmpty || taskDesc.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Please fill email and task")));
                    return;
                  }

                  final uid = await _db.getUidByEmail(email);
                  if (uid == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Employee not found")));
                    return;
                  }

                  await _db.addTask(TaskModel(
                    id: '',
                    uid: uid,
                    task: taskDesc,
                    completed: false,
                    date: DateTime.now(),
                  ));

                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text("Task assigned successfully")));
                  _taskController.clear();
                  _emailController.clear();
                },
                child: const Text('Assign Task'),
              ),

              const SizedBox(height: 20),

              // ------------------- Assign Shifts -------------------
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AssignShiftScreen()),
                  );
                },
                child: const Text("Assign Shifts"),
              ),

              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const AttendanceReportsScreen())),
                child: const Text('View Attendance'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
