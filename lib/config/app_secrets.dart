import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppSecrets {
  // OpenAI API Key
  static String get openaiApiKey => dotenv.env['OPENAI_API_KEY'] ?? '';

  // Google Maps API Key
  static String get googleMapsApiKey => dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';

  // FCM VAPID Key
  static String get fcmVapidKey => dotenv.env['FCM_VAPID_KEY'] ?? '';

  // Sentry DSN
  static String get sentryDsn => dotenv.env['SENTRY_DSN'] ?? '';

  // Firebase Config
  static String get firebaseProjectId =>
      dotenv.env['FIREBASE_PROJECT_ID'] ?? '';
  static String get firebaseAppId => dotenv.env['FIREBASE_APP_ID'] ?? '';
  static String get firebaseApiKey => dotenv.env['FIREBASE_API_KEY'] ?? '';

  // App Config
  static String get appName => dotenv.env['APP_NAME'] ?? 'Health Meta';
  static String get appVersion => dotenv.env['APP_VERSION'] ?? '1.0.0';

  // Check if OpenAI is configured
  static bool get hasOpenAI => openaiApiKey.isNotEmpty;

  // Check if Google Maps is configured
  static bool get hasGoogleMaps => googleMapsApiKey.isNotEmpty;

  // Check if Firebase is configured
  static bool get hasFirebase =>
      firebaseProjectId.isNotEmpty &&
      firebaseAppId.isNotEmpty &&
      firebaseApiKey.isNotEmpty;
}
