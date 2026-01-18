import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../models/task_model.dart';

class TaskAssignmentScreen extends StatefulWidget {
  const TaskAssignmentScreen({super.key});

  @override
  State<TaskAssignmentScreen> createState() => _TaskAssignmentScreenState();
}

class _TaskAssignmentScreenState extends State<TaskAssignmentScreen> {
  final DbService _db = DbService();
  final _taskController = TextEditingController();
  final _emailController = TextEditingController(); // <-- changed from UID to email

  void assignTask() async {
    final taskText = _taskController.text.trim();
    final email = _emailController.text.trim().toLowerCase();

    if (taskText.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enter Task and Employee Email")));
      return;
    }

    // Get UID by email
    final uid = await _db.getUidByEmail(email);
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Employee not found")));
      return;
    }

    // Add task
    await _db.addTask(TaskModel(
      id: '', // Firestore will generate
      uid: uid,
      task: taskText,
      completed: false,
      date: DateTime.now(),
    ));

    _taskController.clear();
    _emailController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Task assigned successfully")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Assign Task")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                  labelText: "Employee Email", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _taskController,
              decoration: const InputDecoration(
                  labelText: "Task Description", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: assignTask,
              child: const Text("Assign Task"),
            )
          ],
        ),
      ),
    );
  }
}
