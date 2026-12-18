import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'core/services/preferences_service.dart';
import 'core/utils/env_loader.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await loadEnv();
  await PreferencesService.instance.init();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(const CoolifyApp());
}
