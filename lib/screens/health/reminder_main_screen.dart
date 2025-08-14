import 'package:flutter/material.dart';
import 'reminder_bloc_consumer_screen.dart';

class ReminderMainScreen extends StatelessWidget {
  final String userId;
  const ReminderMainScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return ReminderBlocConsumerScreen(userId: userId);
  }
}
