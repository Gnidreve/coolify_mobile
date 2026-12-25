import 'package:coolify_mobile/core/services/preferences_service.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/pages/app_settings/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  testWidgets('has no connection settings', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await PreferencesService.instance.init();
    await tester.pumpWidget(
      FakeCoolify().scope(
        ShadApp(
          theme: buildLightTheme(),
          home: Scaffold(
            body: AppSettingsPage(
              onThemeModeChanged: (_) {},
              onLogout: () async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('App settings'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Connection'), findsNothing);
    expect(find.text('Instance URL'), findsNothing);
    expect(find.text('API Token'), findsNothing);
    expect(find.text('Test Connection'), findsNothing);
  });

  testWidgets('keeps the chosen theme', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await PreferencesService.instance.init();
    final chosen = <ThemeMode>[];
    await tester.pumpWidget(
      FakeCoolify().scope(
        ShadApp(
          theme: buildLightTheme(),
          home: Scaffold(
            body: AppSettingsPage(
              onThemeModeChanged: chosen.add,
              onLogout: () async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final (label, mode) in [
      ('Light', ThemeMode.light),
      ('Dark', ThemeMode.dark),
      ('System', ThemeMode.system),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CoolSegmented<ThemeMode>>(
              find.byType(CoolSegmented<ThemeMode>),
            )
            .value,
        mode,
      );
      expect(chosen.last, mode);
      expect(PreferencesService.instance.getThemeMode(), mode);
    }
  });
}
