import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../services/database/reminder_service.dart';
import '../../blocs/reminder_bloc.dart';
import '../../widgets/health/reminder_list_widget.dart';
import '../../models/health/reminder_model.dart';
import 'add_reminder_dialog.dart';

class ReminderScreen extends StatelessWidget {
  final String userId;
  const ReminderScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (BuildContext context) =>
          ReminderBloc(ReminderService())..add(LoadReminders(userId)),
      child: Scaffold(
        appBar: AppBar(title: Text('Reminders'.tr())),
        body: BlocBuilder<ReminderBloc, ReminderState>(
          builder: (BuildContext context, ReminderState state) {
            if (state is ReminderLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ReminderLoaded) {
              return ReminderListWidget(reminders: state.reminders);
            } else if (state is ReminderError) {
              return Center(child: Text(state.message));
            }
            return Center(child: Text('No reminders found.'.tr()));
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final ReminderModel? reminder = await showDialog<ReminderModel>(
              context: context,
              builder: (BuildContext context) => AddReminderDialog(
                onAdd: (ReminderModel reminder) =>
                    Navigator.of(context).pop(reminder),
              ),
            );
            if (reminder != null) {
              context.read<ReminderBloc>().add(AddReminder(reminder, userId));
            }
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
