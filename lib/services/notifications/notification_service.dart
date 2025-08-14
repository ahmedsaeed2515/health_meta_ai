import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:health_meta/utils/nav.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  late AndroidNotificationChannel _channel;

  // Channel compile-time constants so we can build const NotificationDetails
  // EN: Using constants allows const NotificationDetails without runtime values
  // AR: استخدام ثوابت يسمح ببناء NotificationDetails كثابت دون قيم وقت التشغيل
  static const String kChannelId = 'high_importance_channel';
  static const String kChannelName = 'High Importance Notifications';
  static const String kChannelDesc = 'Used for important notifications.';

  // Prebuilt const NotificationDetails for reuse
  // EN: Reuse this to avoid recreating details each time
  // AR: أعد استخدامه لتفادي إنشاء الكائن في كل مرة
  static const NotificationDetails kDefaultNotifDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      kChannelId,
      kChannelName,
      channelDescription: kChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> init() async {
    if (!kIsWeb) {
      // Local notifications init (Android/iOS only)
      const AndroidInitializationSettings androidInit =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings darwinInit =
          DarwinInitializationSettings();
      const InitializationSettings initSettings =
          InitializationSettings(android: androidInit, iOS: darwinInit);
      await _local.initialize(initSettings);

      // Android channel (must be created once before showing notifications)
      _channel = const AndroidNotificationChannel(
        kChannelId,
        kChannelName,
        description: kChannelDesc,
        importance: Importance.high,
      );
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);
    }

    // Permissions
    await requestNotificationPermission();

    // Background handler (Android/iOS only)
    if (!kIsWeb) {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    }

    // iOS presentation options
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Save token
    await _saveFcmToken();

    // Foreground messages
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // Notification tap
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);
  }

  Future<void> requestNotificationPermission() async {
    final NotificationSettings settings = await _messaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      if (kDebugMode) debugPrint('Notifications permission denied');
    }
  }

  Future<void> _saveFcmToken() async {
    try {
      final User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      final String? token = await _messaging.getToken();
      if (token != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set(<String, dynamic>{
          'fcmToken': token,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      FirebaseMessaging.instance.onTokenRefresh.listen((String newToken) async {
        final User? u = FirebaseAuth.instance.currentUser;
        if (u != null) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(u.uid)
              .set(<String, dynamic>{
            'fcmToken': newToken,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      });
    } catch (_) {}
  }

  void _onForegroundMessage(RemoteMessage message) {
    final RemoteNotification? notification = message.notification;
    final AndroidNotification? android = notification?.android;
    // Avoid using dart:io Platform on web; rely on defaultTargetPlatform
    final bool isAndroid = defaultTargetPlatform == TargetPlatform.android;
    if (notification != null && (isAndroid ? android != null : true)) {
      if (!kIsWeb) {
        _local.show(
          notification.hashCode,
          notification.title ?? 'New message',
          notification.body ?? '',
          kDefaultNotifDetails,
          payload: message.data['roomId'],
        );
      } else {
        // On web: use in-app SnackBar as a fallback
        final BuildContext? context = appNavigatorKey.currentContext;
        if (context != null) {
          // import for ScaffoldMessenger is from material.dart, safe in web
          // ignore: use_build_context_synchronously
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                <String?>[notification.title, notification.body]
                    .whereType<String>()
                    .where((String s) => s.isNotEmpty)
                    .join(' — '),
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  void _onMessageOpenedApp(RemoteMessage message) {
    final roomId = message.data['roomId'];
    if (roomId != null) {
      appNavigatorKey.currentState?.pushNamed('/chat_room', arguments: roomId);
    }
  }
}
