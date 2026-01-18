import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/db_service.dart';

class AttendanceReportsScreen extends StatelessWidget {
  const AttendanceReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Attendance Reports")),
      body: StreamBuilder<QuerySnapshot>(
        stream: DbService().getAllAttendance(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          var docs = snapshot.data!.docs;

          if (docs.isEmpty) return const Center(child: Text("No records found"));

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              return ListTile(
                leading: Icon(
                  data['status'] == 'Check In' ? Icons.login : Icons.logout,
                  color: data['status'] == 'Check In' ? Colors.green : Colors.red,
                ),
                title: Text(data['name'] ?? 'Unknown'),
                subtitle: Text("${data['status']} at ${data['timestamp']?.toDate().toString() ?? 'Now'}"),
              );
            },
          );
        },
      ),
    );
  }
}