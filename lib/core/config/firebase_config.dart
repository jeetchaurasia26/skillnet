import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'app_config.dart';

/// Firebase initialization and service access.
/// 
/// SETUP REQUIRED:
/// 1. Create a Firebase project at console.firebase.google.com
/// 2. Add Android app with package: com.onelayer.skillnet
/// 3. Add iOS app with bundle ID: com.onelayer.skillnet
/// 4. Download google-services.json → android/app/
/// 5. Download GoogleService-Info.plist → ios/Runner/
/// 6. Run: flutterfire configure
abstract final class FirebaseConfig {
  // ── Initialization ────────────────────────────────────────────
  static Future<void> initialize() async {
    await Firebase.initializeApp();
    await _configureCrashlytics();
    await _configureFCM();
  }

  // ── Crashlytics ───────────────────────────────────────────────
  static Future<void> _configureCrashlytics() async {
    if (!kIsWeb) {
      // Pass all uncaught errors to Crashlytics
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
      // Disable Crashlytics in dev
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
        AppConfig.isProd,
      );
    }
  }

  // ── FCM ───────────────────────────────────────────────────────
  static Future<void> _configureFCM() async {
    if (kIsWeb) return;
    final messaging = FirebaseMessaging.instance;

    // Request permission (iOS)
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  // ── Service shortcuts ─────────────────────────────────────────
  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseMessaging get messaging => FirebaseMessaging.instance;
  static FirebaseStorage get storage => FirebaseStorage.instance;
  static FirebaseAnalytics get analytics => FirebaseAnalytics.instance;
  static FirebaseCrashlytics get crashlytics => FirebaseCrashlytics.instance;

  // ── Current user ──────────────────────────────────────────────
  static User? get currentUser => auth.currentUser;
  static bool get isAuthenticated => currentUser != null;
  static Stream<User?> get authStateChanges => auth.authStateChanges();

  // ── FCM Token ─────────────────────────────────────────────────
  static Future<String?> getFCMToken() async {
    try {
      if (kIsWeb) return null;
      return await messaging.getToken();
    } catch (_) {
      return null;
    }
  }

  // ── Analytics events ──────────────────────────────────────────
  static Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    if (kIsWeb) return;
    await analytics.logEvent(name: name, parameters: parameters);
  }

  static Future<void> setUserProperty(String name, String value) async {
    if (kIsWeb) return;
    await analytics.setUserProperty(name: name, value: value);
  }

  // ── Crash reporting ───────────────────────────────────────────
  static Future<void> recordError(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  }) async {
    if (kIsWeb || !AppConfig.isProd) return;
    await crashlytics.recordError(error, stack, fatal: fatal);
  }

  // ── Storage paths ─────────────────────────────────────────────
  static Reference avatarRef(String userId, String fileName) =>
      storage.ref('avatars/$userId/$fileName');

  static Reference portfolioRef(String profileId, String fileName) =>
      storage.ref('portfolio/$profileId/$fileName');

  static Reference verificationRef(String userId, String fileName) =>
      storage.ref('verification/$userId/$fileName');

  static Reference chatFileRef(String chatId, String fileName) =>
      storage.ref('chat_files/$chatId/$fileName');
}

/// Top-level background message handler (must be a top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Handle background notification data
  debugPrint('FCM background: ${message.messageId}');
}
