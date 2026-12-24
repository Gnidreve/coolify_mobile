import 'package:coolify_mobile/core/services/preferences_service.dart';
import 'package:coolify_mobile/pages/settings/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('has no connection settings, only appearance', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await PreferencesService.instance.init();
    await tester.pumpWidget(
      ShadApp(
        theme: buildLightTheme(),
        home: Scaffold(body: SettingsPage(onThemeModeChanged: (_) {})),
      ),
    );
    await tester.pumpAndSettle();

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
      ShadApp(
        theme: buildLightTheme(),
        home: Scaffold(body: SettingsPage(onThemeModeChanged: chosen.add)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ShadSelect<ThemeMode>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark').last);
    await tester.pumpAndSettle();
    expect(chosen, [ThemeMode.dark]);
    expect(PreferencesService.instance.getThemeMode(), ThemeMode.dark);
  });
}
