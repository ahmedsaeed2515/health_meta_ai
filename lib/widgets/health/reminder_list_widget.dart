import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../models/health/reminder_model.dart';
import '../../screens/health/add_reminder_dialog.dart';
// TODO: Connect to Firebase and Bloc for real reminders

class ReminderListWidget extends StatelessWidget {
  final List<ReminderModel> reminders;
  final void Function(ReminderModel)? onAddReminder;
  const ReminderListWidget({
    super.key,
    required this.reminders,
    this.onAddReminder,
  });

  // Example usage:
  // ReminderListWidget(
  //   reminders: reminders,
  //   onAddReminder: (reminder) => // add to bloc/service
  // )

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 16.0,
                horizontal: 8.0,
              ),
              child: Text(
                tr('reminders'),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  shadows: <Shadow>[
                    Shadow(
                      blurRadius: 8,
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.5),
                    ),
                  ],
                ),
              ),
            ),
            ...reminders.map(
              (ReminderModel reminder) => Container(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: <Color>[
                      Theme.of(context)
                          .colorScheme
                          .primaryContainer
                          .withOpacity(0.25),
                      Theme.of(context)
                          .colorScheme
                          .secondaryContainer
                          .withOpacity(0.25),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.25),
                      blurRadius: 12,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color:
                        Theme.of(context).colorScheme.primary.withOpacity(0.35),
                    width: 1.5,
                  ),
                ),
                child: ListTile(
                  leading: Icon(
                    Icons.alarm,
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                    shadows: <Shadow>[
                      Shadow(
                        blurRadius: 12,
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.5),
                      ),
                    ],
                  ),
                  title: Text(
                    reminder.medicine,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Text(
                    '${reminder.time} • ${reminder.description}',
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7),
                      fontSize: 15,
                    ),
                  ),
                  trailing: Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.tertiary,
                    size: 28,
                  ),
                ),
              ),
            ),
          ],
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton(
            onPressed: () async {
              if (onAddReminder != null) {
                final reminder = await showDialog(
                  context: context,
                  builder: (BuildContext context) => AddReminderDialog(
                    onAdd: (ReminderModel reminder) =>
                        Navigator.of(context).pop(reminder),
                  ),
                );
                if (reminder != null) {
                  onAddReminder!(reminder);
                }
              }
            },
            backgroundColor: Theme.of(context).colorScheme.primary,
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
