import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> attendance = [];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    final supabase = Supabase.instance.client;
    final usersResponse = await supabase.from('face_embeddings').select();
    final today = DateTime.now();
    final todayStr =
        "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
    final attendanceResponse = await supabase
        .from('attendance')
        .select()
        .eq('date', todayStr);
    if (!mounted) return;
    setState(() {
      users = List<Map<String, dynamic>>.from(usersResponse);
      attendance = List<Map<String, dynamic>>.from(attendanceResponse);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Attendance Records')),
      body: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          final isPresent = attendance.any(
            (a) => a['user_id'] == user['user_id'],
          );
          return ListTile(
            title: Text(user['name'] ?? user['user_id']),
            trailing: isPresent
                ? Icon(Icons.check_circle, color: Colors.green)
                : Icon(Icons.cancel, color: Colors.red),
            subtitle: isPresent
                ? Text(
                    'Present on ${attendance.firstWhere((a) => a['user_id'] == user['user_id'])['date']}',
                  )
                : Text(
                    'Absent on ${attendance.firstWhere((a) => a['user_id'] == user['user_id'])['date']}',
                  ),
          );
        },
      ),
    );
  }
}
