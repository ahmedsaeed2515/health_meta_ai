import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Top-level old imports removed in favor of new structured ones
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:health_meta/firebase_options.dart';
import 'package:nested/nested.dart';
// Old screens removed; use structured imports below
import './screens/chat/chat_rooms_screen.dart';
import './screens/chat/chat_room_screen.dart';
import 'package:health_meta/screens/doctor/doctor_chat_room_screen.dart';
// Old map import removed; use structured import below
// import 'package:health_meta/screens/profile_screen.dart';
import './screens/profile/user_info_screen.dart';
import './screens/chat/ai_screen.dart';
import 'package:provider/provider.dart';
import 'package:health_meta/providers/settings_provider.dart';
// import 'package:health_meta/providers/chat_provider.dart';
import './providers/chat/chat_provider.dart';

import './screens/home/home_screen.dart';
import 'core/theme/app_theme.dart';
import 'providers/health/facilities_provider.dart';
import './screens/home/map_screen.dart';
import './screens/home/main_nav_screen.dart';
import './screens/auth/auth_screen.dart';
import 'package:flutter/foundation.dart'; // لـ kIsWeb
// import 'package:firebase_auth/firebase_auth.dart';
import 'package:health_meta/services/notifications/notification_service.dart';
import 'utils/nav.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  if (!kIsWeb) {
    await dotenv.load();
  }
  // متغير لتعطيل فايربيز مؤقتًا
  const bool firebaseDisabled = true; // اجعلها false لإعادة التفعيل

  if (!firebaseDisabled) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Ensure we have an authenticated user (fixes AI chat and reminders write rules)
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
    // Firestore offline persistence (safe to set once after init)
    try {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: -1,
      );
    } catch (_) {}
    await NotificationService.instance.init();
  }
  runApp(
    EasyLocalization(
      supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: MultiProvider(
        providers: <SingleChildWidget>[
          ChangeNotifierProvider(create: (_) => SettingsProvider()..load()),
          ChangeNotifierProvider(create: (_) => ChatProvider()),
          ChangeNotifierProvider(create: (_) => FacilitiesProvider()),
        ],
        child: const HealthMetaApp(),
      ),
    ),
  );
}

class HealthMetaApp extends StatelessWidget {
  const HealthMetaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsProvider settings = context.watch<SettingsProvider>();
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: tr('app_name'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      routes: <String, WidgetBuilder>{
        '/main': (_) => const MainNavScreen(),
        '/home': (_) => const HomeScreen(),
        '/ai': (_) => const AiScreen(),
        '/map': (_) => const MapScreen(),
        '/profile': (_) => const UserInfoScreen(),
        '/chat_rooms': (_) => const ChatRoomsScreen(),
        '/chat_room': (BuildContext ctx) {
          final String? id = ModalRoute.of(ctx)?.settings.arguments as String?;
          return ChatRoomScreen(roomId: id ?? 'default');
        },
        '/doctor_chat_room': (BuildContext ctx) {
          final Map<String, dynamic>? args =
              ModalRoute.of(ctx)?.settings.arguments as Map<String, dynamic>?;
          final String roomId = args?['roomId'] as String? ?? 'default';
          final doctor = args?['doctor'];
          final String currentUserId =
              args?['currentUserId'] as String? ?? 'user_demo';
          return DoctorChatRoomScreen(
              roomId: roomId, doctor: doctor, currentUserId: currentUserId);
        },
        '/auth': (_) => const AuthScreen(),
      },
      home: const MainNavScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AuthScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Text(
          tr('app_name'),
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: scheme.primary,
            shadows: <Shadow>[
              Shadow(
                blurRadius: 20.0,
                color: scheme.primary.withOpacity(0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
