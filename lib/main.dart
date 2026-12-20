import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/io_client.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'core/services/coolify_connection.dart';
import 'core/services/fcm_client_service.dart';
import 'core/services/preferences_service.dart';
import 'core/utils/env_loader.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await loadEnv();
  await PreferencesService.instance.init();

  final connection = CoolifyConnection(
    httpClientFactory: () => IOClient(
      HttpClient()
        // Pages that load per application (the dashboard) queue on a few
        // connections instead of opening a TLS connection per request.
        ..maxConnectionsPerHost = 6
        // Long enough to come back to a page without a new handshake.
        ..idleTimeout = const Duration(seconds: 60),
    ),
  );

  // Firebase must not hold back the first frame; a tap that started the app
  // is kept until the app can open it.
  unawaited(FcmClientService.instance.startup());

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(CoolifyApp(connection: connection));
}
