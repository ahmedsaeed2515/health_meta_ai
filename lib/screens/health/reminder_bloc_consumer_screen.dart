import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/database/reminder_service.dart';
import '../../blocs/reminder_bloc.dart';
import '../../widgets/health/reminder_list_widget.dart';
import '../../models/health/reminder_model.dart';

class ReminderBlocConsumerScreen extends StatefulWidget {
  final String userId;
  const ReminderBlocConsumerScreen({super.key, required this.userId});

  @override
  State<ReminderBlocConsumerScreen> createState() =>
      _ReminderBlocConsumerScreenState();
}

class _ReminderBlocConsumerScreenState
    extends State<ReminderBlocConsumerScreen> {
  List<ReminderModel> localReminders = <ReminderModel>[];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (BuildContext context) =>
          ReminderBloc(ReminderService())..add(LoadReminders(widget.userId)),
      child: BlocConsumer<ReminderBloc, ReminderState>(
        listener: (BuildContext context, ReminderState state) {
          if (state is ReminderLoaded) {
            setState(() {
              localReminders = state.reminders;
            });
          }
        },
        builder: (BuildContext context, ReminderState state) {
          return Scaffold(
            appBar: AppBar(title: const Text('Reminders')),
            body: ReminderListWidget(
              reminders: localReminders,
              onAddReminder: (ReminderModel reminder) {
                BlocProvider.of<ReminderBloc>(
                  context,
                ).add(AddReminder(reminder, widget.userId));
              },
            ),
          );
        },
      ),
    );
  }
}
