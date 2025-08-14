import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/health/reminder_model.dart';

class ReminderService {
  final CollectionReference remindersCollection =
      FirebaseFirestore.instance.collection('reminders');

  Future<List<ReminderModel>> fetchReminders(String userId) async {
    final QuerySnapshot<Object?> snapshot =
        await remindersCollection.where('userId', isEqualTo: userId).get();
    return snapshot.docs
        .map((QueryDocumentSnapshot<Object?> doc) =>
            ReminderModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> addReminder(ReminderModel reminder, String userId) async {
    await remindersCollection.add(<String, String>{
      'id': reminder.id,
      'medicine': reminder.medicine,
      'time': reminder.time,
      'description': reminder.description,
      'userId': userId,
    });
  }

  Future<void> deleteReminder(String reminderId) async {
    final QuerySnapshot<Object?> snapshot =
        await remindersCollection.where('id', isEqualTo: reminderId).get();
    for (QueryDocumentSnapshot<Object?> doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}
