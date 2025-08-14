import 'package:flutter/material.dart';
import 'reminder_main_screen.dart';

class ReminderTab extends StatelessWidget {
  final String userId;
  const ReminderTab({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: ReminderMainScreen(userId: userId),
    );
  }
}
