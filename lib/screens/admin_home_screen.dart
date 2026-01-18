ElevatedButton(
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(builder: (context) => const AdminAttendanceScreen()),
);
},
child: const Text('View Attendance Records'),
),
