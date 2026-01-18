import 'package:cloud_firestore/cloud_firestore.dart';

class Shift {
  final String employeeEmail;
  final Timestamp startTime;
  final Timestamp endTime;
  final Timestamp dateAssigned;

  Shift({
    required this.employeeEmail,
    required this.startTime,
    required this.endTime,
    required this.dateAssigned,
  });

  Map<String, dynamic> toMap() {
    return {
      'employeeEmail': employeeEmail,
      'startTime': startTime,
      'endTime': endTime,
      'dateAssigned': dateAssigned,
    };
  }

  factory Shift.fromMap(Map<String, dynamic> map) {
    return Shift(
      employeeEmail: map['employeeEmail'],
      startTime: map['startTime'],
      endTime: map['endTime'],
      dateAssigned: map['dateAssigned'],
    );
  }
}
