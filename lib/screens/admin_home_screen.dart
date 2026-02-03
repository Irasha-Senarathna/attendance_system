ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminAttendanceScreen(),
      ),
    );
  },
  child: const Text('View Attendance Records'),
),
