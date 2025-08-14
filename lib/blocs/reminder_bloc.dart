import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/health/reminder_model.dart';
import '../services/database/reminder_service.dart';

abstract class ReminderEvent {}

class LoadReminders extends ReminderEvent {
  final String userId;
  LoadReminders(this.userId);
}

class AddReminder extends ReminderEvent {
  final ReminderModel reminder;
  final String userId;
  AddReminder(this.reminder, this.userId);
}

class DeleteReminder extends ReminderEvent {
  final String reminderId;
  DeleteReminder(this.reminderId);
}

abstract class ReminderState {}

class ReminderInitial extends ReminderState {}

class ReminderLoading extends ReminderState {}

class ReminderLoaded extends ReminderState {
  final List<ReminderModel> reminders;
  ReminderLoaded(this.reminders);
}

class ReminderError extends ReminderState {
  final String message;
  ReminderError(this.message);
}

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  final ReminderService service;
  ReminderBloc(this.service) : super(ReminderInitial()) {
    on<LoadReminders>((LoadReminders event, Emitter<ReminderState> emit) async {
      emit(ReminderLoading());
      try {
        final List<ReminderModel> reminders =
            await service.fetchReminders(event.userId);
        emit(ReminderLoaded(reminders));
      } catch (e) {
        emit(ReminderError(e.toString()));
      }
    });
    on<AddReminder>((AddReminder event, Emitter<ReminderState> emit) async {
      try {
        await service.addReminder(event.reminder, event.userId);
        add(LoadReminders(event.userId));
      } catch (e) {
        emit(ReminderError(e.toString()));
      }
    });
    on<DeleteReminder>(
        (DeleteReminder event, Emitter<ReminderState> emit) async {
      try {
        await service.deleteReminder(event.reminderId);
        // You may want to reload reminders here
      } catch (e) {
        emit(ReminderError(e.toString()));
      }
    });
  }
}
