import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/app_config.dart';
import 'core/config/firebase_config.dart';
import 'core/config/supabase_config.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait (can be unlocked for tablets later)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF080C0E),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Validate that required env vars are provided
  // In dev this soft-fails; in prod this is a hard assert
  if (AppConfig.isProd) {
    AppConfig.validate();
  }

  // Initialize backend services
  await SupabaseConfig.initialize();
  await FirebaseConfig.initialize();

  runApp(
    // ProviderScope enables Riverpod throughout the app
    const ProviderScope(
      child: SkillNetApp(),
    ),
  );
}
