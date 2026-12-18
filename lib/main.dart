import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app/app.dart';
import 'core/services/notification_service.dart';
import 'core/services/preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await _loadEnv();
  await PreferencesService.instance.init();
  await _initializeNotifications();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(const CoolifyApp());
}

/// Release builds ship an empty `.env` (CI creates it with `touch`), and
/// flutter_dotenv throws on an empty file. That used to abort `main()` before
/// `runApp`, leaving the app on the native splash screen forever. The values
/// are only login defaults, so fall back to an empty environment.
Future<void> _loadEnv() async {
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    dotenv.testLoad(fileInput: '');
  }
}

Future<void> _initializeNotifications() async {
  try {
    await NotificationService.instance.ensureInitialized();
  } catch (_) {
    // Keep app startup resilient when Firebase is not fully configured yet.
  }
}
