import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/shift.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Assign shift to an employee
  Future<void> assignShift(Shift shift) async {
    try {
      await _db.collection('shifts').add(shift.toMap());
    } catch (e) {
      print("Error assigning shift: $e");
      throw e;
    }
  }

  // Fetch shifts for an employee
  Stream<List<Shift>> getShiftsForEmployee(String email) {
    return _db
        .collection('shifts')
        .where('employeeEmail', isEqualTo: email)
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Shift.fromMap(doc.data()))
        .toList());
  }

  // Fetch all shifts for admin view
  Stream<List<Shift>> getAllShifts() {
    return _db
        .collection('shifts')
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Shift.fromMap(doc.data()))
        .toList());
  }
}
