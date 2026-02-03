import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/task_model.dart';
import '../models/shift_model.dart';

class DbService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------------- USERS ----------------
  Future<void> saveUser(UserModel user) async {
    try {
      await _db.collection('users').doc(user.uid).set({
        ...user.toMap(),
        'email': user.email.toLowerCase(),
      });
      print("User saved: ${user.uid}");
    } catch (e) {
      print("Error saving user: $e");
    }
  }

  Future<String> getUserRole(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        final role = doc.get('role');
        if (role != null && role is String) return role.toLowerCase();
      }
    } catch (e) {
      print("Error in getUserRole: $e");
    }
    return 'employee';
  }

  Future<UserModel?> getUserDetails(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['uid'] = uid;
        return UserModel.fromMap(data);
      }
    } catch (e) {
      print("Error in getUserDetails: $e");
    }
    return UserModel(
      uid: uid,
      email: 'unknown',
      role: 'employee',
      name: 'Employee',
    );
  }

  Future<bool> checkUserExists(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      return doc.exists;
    } catch (e) {
      print("Error checking user existence: $e");
      return false;
    }
  }

  Future<String?> getUidByEmail(String email) async {
    try {
      final normalizedEmail = email.toLowerCase().trim();
      QuerySnapshot query = await _db
          .collection('users')
          .where('email', isEqualTo: normalizedEmail)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) return query.docs.first.id;
    } catch (e) {
      print("Error getting UID by email: $e");
    }
    return null;
  }

  Future<String?> getEmailByUid(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) return doc.data()?['email'];
    } catch (e) {
      print("Error getting email by UID: $e");
    }
    return null;
  }

  // ---------------- ATTENDANCE ----------------
  Future<void> markAttendance(String uid, String name, String status) async {
    try {
      // Check if already checked in today
      if (status == 'Check In' && await hasCheckedInToday(uid)) {
        print("User $uid already checked in today.");
        return; // Block repeated check-in
      }

      await _db.collection('attendance').add({
        'uid': uid,
        'name': name,
        'status': status,
        'timestamp': FieldValue.serverTimestamp(),
        'date': DateTime.now().toIso8601String().split('T')[0],
      });
      print("$status marked for $name");
    } catch (e) {
      print("Error marking attendance: $e");
    }
  }

  Stream<QuerySnapshot> getAllAttendance() {
    return _db.collection('attendance').orderBy('timestamp', descending: true).snapshots();
  }

  Stream<QuerySnapshot> getUserAttendance(String uid) {
    return _db
        .collection('attendance')
        .where('uid', isEqualTo: uid)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<bool> hasCheckedInToday(String uid) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final query = await _db
        .collection('attendance')
        .where('uid', isEqualTo: uid)
        .where('date', isEqualTo: today)
        .where('status', isEqualTo: 'Check In')
        .get();
    return query.docs.isNotEmpty;
  }

  // ---------------- TASKS ----------------
  Future<void> addTask(TaskModel task) async {
    await _db.collection('tasks').add(task.toMap());
  }

  Stream<List<TaskModel>> getTasksForUser(String uid) {
    return _db
        .collection('tasks')
        .where('uid', isEqualTo: uid)
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => TaskModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Future<void> updateTaskStatus(String taskId, bool completed) async {
    await _db.collection('tasks').doc(taskId).update({'completed': completed});
  }

  // ---------------- SHIFTS ----------------
  Future<void> addShift(ShiftModel shift) async {
    await _db.collection('shifts').add(shift.toMap());
  }

  Stream<List<ShiftModel>> getShiftsForUser(String uid) {
    return _db
        .collection('shifts')
        .where('uid', isEqualTo: uid)
        .orderBy('date')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => ShiftModel.fromMap(doc.id, doc.data()))
        .toList());
  }
}
