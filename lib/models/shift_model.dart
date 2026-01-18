class ShiftModel {
  final String id;
  final String uid;
  final String shiftTime;
  final DateTime date;

  ShiftModel({
    required this.id,
    required this.uid,
    required this.shiftTime,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'shiftTime': shiftTime,
      'date': date.toIso8601String(),
    };
  }

  factory ShiftModel.fromMap(String id, Map<String, dynamic> map) {
    return ShiftModel(
      id: id,
      uid: map['uid'],
      shiftTime: map['shiftTime'],
      date: DateTime.parse(map['date']),
    );
  }
}
