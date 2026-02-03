class AttendanceModel {
  final String id;
  final String uid;
  final DateTime date;
  final String status; // e.g., "checked-in"

  AttendanceModel({
    required this.id,
    required this.uid,
    required this.date,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'date': date.toIso8601String(),
      'status': status,
    };
  }

  factory AttendanceModel.fromMap(String id, Map<String, dynamic> map) {
    return AttendanceModel(
      id: id,
      uid: map['uid'],
      date: DateTime.parse(map['date']),
      status: map['status'],
    );
  }
}
