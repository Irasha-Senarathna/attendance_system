import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String uid;
  final String task;
  bool completed; // <-- changed to mutable
  final DateTime date;

  TaskModel({
    required this.id,
    required this.uid,
    required this.task,
    required this.completed,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'task': task,
      'completed': completed,
      'date': Timestamp.fromDate(date), // store as Firestore Timestamp
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map, String id) {
    return TaskModel(
      id: id,
      uid: map['uid'] ?? '',
      task: map['task'] ?? '',
      completed: map['completed'] ?? false,
      date: map['date'] is Timestamp
          ? (map['date'] as Timestamp).toDate()
          : DateTime.parse(map['date']), // fallback for older data
    );
  }
}
