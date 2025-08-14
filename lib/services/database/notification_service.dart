import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/notification/app_notification.dart';

class NotificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('notifications');

  Stream<List<AppNotification>> streamForUser(String uid) {
    return _col(uid).orderBy('createdAt', descending: true).snapshots().map(
        (QuerySnapshot<Map<String, dynamic>> s) => s.docs
            .map((QueryDocumentSnapshot<Map<String, dynamic>> d) =>
                AppNotification.fromMap(d.id, d.data()))
            .toList());
  }

  Future<void> markAsRead(String uid, String id) {
    return _col(uid)
        .doc(id)
        .set(<String, dynamic>{'read': true}, SetOptions(merge: true));
  }

  Future<void> delete(String uid, String id) {
    return _col(uid).doc(id).delete();
  }
}
