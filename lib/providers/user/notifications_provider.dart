import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../models/notification/app_notification.dart';
import '../../services/database/notification_service.dart';

class NotificationsProvider extends ChangeNotifier {
  final NotificationService _service;
  final String? uid;
  NotificationsProvider(this._service, {required this.uid});

  Stream<List<AppNotification>>? get notificationsStream =>
      uid == null ? const Stream.empty() : _service.streamForUser(uid!);

  Future<void> markAsRead(String id) async {
    final String? u = uid ?? FirebaseAuth.instance.currentUser?.uid;
    if (u == null) return;
    await _service.markAsRead(u, id);
  }

  Future<void> delete(String id) async {
    final String? u = uid ?? FirebaseAuth.instance.currentUser?.uid;
    if (u == null) return;
    await _service.delete(u, id);
  }
}
