import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/app_sidebar_drawer.dart';
import 'package:coolify_mobile/core/services/app_shell_service.dart';
import 'package:coolify_mobile/core/services/preferences_service.dart';
import 'package:coolify_mobile/design/coolify_tokens.dart';
import 'package:coolify_mobile/pages/notifications/index.dart';
import 'package:coolify_mobile/theme.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferencesService.instance.init();
  });

  Future<void> pumpDrawer(WidgetTester tester, {bool dark = false}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final scaffoldKey = GlobalKey<ScaffoldState>();

    await tester.pumpWidget(
      ShadApp(
        theme: dark ? buildDarkTheme() : buildLightTheme(),
        home: Scaffold(
          key: scaffoldKey,
          endDrawer: const AppSidebarDrawer(),
          body: ShadButton(
            onPressed: () => scaffoldKey.currentState!.openEndDrawer(),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('lists every group and item of the Coolify navigation', (
    tester,
  ) async {
    await pumpDrawer(tester);

    // Dashboard and Projects stand on their own, as in Coolify.
    expect(AppSidebarGroup.values.map((group) => group.label), [
      null,
      'Infrastructure',
      'Manage',
    ]);
    expect(find.text('Infrastructure'), findsOneWidget);
    expect(find.text('Manage'), findsOneWidget);
    for (final item in AppSidebarItem.values) {
      expect(
        find.text(item.label),
        item.parent == null && item.group != null
            ? findsOneWidget
            : findsNothing,
      );
    }
  });

  testWidgets('header shows the logo to the left of the Coolify title', (
    tester,
  ) async {
    await pumpDrawer(tester);

    final logo = find.bySemanticsLabel('Coolify logo');
    expect(logo, findsOneWidget);
    final title = find.text('Coolify').first;
    expect(tester.getTopLeft(logo).dx, lessThan(tester.getTopLeft(title).dx));
  });

  testWidgets('has a violet edge in the dark theme', (tester) async {
    Color edge() =>
        (tester.widget<Drawer>(find.byType(Drawer)).shape! as Border)
            .left
            .color;
    await pumpDrawer(tester, dark: true);
    expect(edge(), CoolifyTokens.accentLight.withValues(alpha: 0.10));
  });

  testWidgets('the cogwheel in the header opens the settings of the app', (
    tester,
  ) async {
    final shell = AppShellService.instance;
    addTearDown(() => shell.setActiveItem(AppSidebarItem.dashboard));
    await pumpDrawer(tester);

    // In line with the logo on the other side.
    final cogwheel = find.descendant(
      of: find.byTooltip('App settings'),
      matching: find.byType(Icon),
    );
    expect(
      tester.getTopRight(cogwheel).dx,
      tester.getTopRight(find.byType(Drawer)).dx - 16,
    );

    await tester.tap(cogwheel);
    await tester.pumpAndSettle();
    expect(find.byType(AppSidebarDrawer), findsNothing);
    expect(shell.activeItem, AppSidebarItem.appSettings);
  });

  group('nested level', () {
    testWidgets('Notifications opens a second level with the channels', (
      tester,
    ) async {
      await pumpDrawer(tester);
      final slackBefore = find.text('Slack');
      expect(slackBefore, findsNothing);

      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();

      for (final channel in NotificationChannel.values) {
        expect(find.text(channel.label), findsOneWidget);
      }
      // Back is at the bottom, below everything else.
      expect(
        tester.getBottomLeft(find.text('Back')).dy,
        greaterThan(tester.getSize(find.byType(Drawer)).height - 60),
      );

      // the first level slid out to the left, off the drawer
      final drawerLeft = tester.getTopLeft(find.byType(Drawer)).dx;
      expect(
        tester.getTopLeft(find.text('Dashboard')).dx,
        lessThan(drawerLeft),
      );
      expect(tester.getTopLeft(find.text('Email')).dx, greaterThan(drawerLeft));
    });

    testWidgets('Back returns to the first level', (tester) async {
      await pumpDrawer(tester);

      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();

      final drawerLeft = tester.getTopLeft(find.byType(Drawer)).dx;
      expect(
        tester.getTopLeft(find.text('Dashboard')).dx,
        greaterThan(drawerLeft),
      );
      // the second level is gone once it has slid out
      expect(find.text('Email'), findsNothing);
    });

    testWidgets('a channel closes the drawer and opens its own page', (
      tester,
    ) async {
      await pumpDrawer(tester);

      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discord'));
      // The new page shows a spinner while it loads, so it never settles.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }

      expect(find.byType(NotificationChannelPage), findsOneWidget);
      expect(find.byType(Drawer), findsNothing);
    });

    testWidgets('Integrations lists its pages and opens them', (tester) async {
      addTearDown(
        () => AppShellService.instance.setActiveItem(AppSidebarItem.dashboard),
      );
      await pumpDrawer(tester);
      await tester.tap(find.text('Integrations'));
      await tester.pumpAndSettle();
      for (final label in [
        'Sources',
        'Destinations',
        'Registries',
        'Storage',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('Discord'), findsNothing);

      await tester.tap(find.text('Storage'));
      await tester.pumpAndSettle();
      expect(AppShellService.instance.activeItem, AppSidebarItem.s3Storage);
      expect(find.byType(Drawer), findsNothing);
    });

    test('only Integrations and Notifications have a second level', () {
      expect(AppSidebarItem.values.where((item) => item.hasChildren), [
        AppSidebarItem.integrations,
        AppSidebarItem.notifications,
      ]);
    });
  });
}
