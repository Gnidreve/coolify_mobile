import 'package:coolify_mobile/components/app_page_header.dart';
import 'package:coolify_mobile/components/app_sidebar_drawer.dart';
import 'package:coolify_mobile/components/coolify_brand.dart';
import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/state_views.dart';
import 'package:coolify_mobile/components/team_badge.dart';
import 'package:coolify_mobile/core/services/app_shell_service.dart';
import 'package:coolify_mobile/core/services/preferences_service.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferencesService.instance.init();
  });

  testWidgets(
    'sidebar toggle sits on the right and opens the drawer from the right',
    (tester) async {
      await tester.pumpWidget(
        ShadApp(
          theme: buildLightTheme(),
          home: Scaffold(
            appBar: const AppPageHeader(),
            endDrawer: const AppSidebarDrawer(),
            body: const SizedBox.expand(),
          ),
        ),
      );

      final screen = tester.getSize(find.byType(Scaffold));
      final toggle = find.widgetWithIcon(IconButton, LucideIcons.panelRight);
      expect(toggle, findsOneWidget);
      expect(
        find.widgetWithIcon(IconButton, LucideIcons.panelLeft),
        findsNothing,
      );
      expect(tester.getCenter(toggle).dx, greaterThan(screen.width * 0.8));
      expect(tester.getTopLeft(find.byType(CoolifyBrand)).dx, 16);
      expect(find.text('Coolify'), findsOneWidget);

      await tester.tap(toggle);
      await tester.pumpAndSettle();

      final drawer = tester.getRect(find.byType(Drawer));
      expect(drawer.right, closeTo(screen.width, 1));
      expect(drawer.left, greaterThan(0));
    },
  );

  testWidgets('the bar shows the brand as the sidebar does, on any phone', (
    tester,
  ) async {
    final shell = AppShellService.instance;
    addTearDown(() => shell.instanceInfo = const InstanceInfo());
    shell.instanceInfo = InstanceInfo(
      server: CoolifyServer(CoolifyVersion.parse('4.7.13')),
      teamName: 'A team with quite a long name',
    );
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;

    for (final width in [320.0, 360.0, 412.0]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpWidget(
        ShadApp(
          theme: buildLightTheme(),
          home: const Scaffold(
            appBar: AppPageHeader(actions: [TeamBadge()]),
            endDrawer: AppSidebarDrawer(),
          ),
        ),
      );
      await tester.pump();
      // An overflow would fail the test by itself.
      expect(find.text('v4.7.13'), findsOneWidget);
      expect(
        tester.getRect(find.byType(CoolifyBrand)).right,
        lessThanOrEqualTo(tester.getRect(find.byType(TeamBadge)).left),
      );
    }

    await tester.tap(find.widgetWithIcon(IconButton, LucideIcons.panelRight));
    await tester.pumpAndSettle();
    for (final text in ['Coolify', 'v4.7.13']) {
      final [bar, sidebar] = tester.widgetList<Text>(find.text(text)).toList();
      expect(bar.style, sidebar.style);
    }
  });

  testWidgets('a page keeps its title while it loads or failed', (
    tester,
  ) async {
    for (final state in [
      const LoadingStateView(title: 'production'),
      ErrorStateView(title: 'production', message: 'No.', onRetry: () {}),
    ]) {
      await tester.pumpWidget(
        ShadApp(
          theme: buildLightTheme(),
          home: Scaffold(body: state),
        ),
      );
      expect(find.text('production'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    }
  });

  testWidgets('the brand in the bar leads to the dashboard, also from deep '
      'pages that catch the back button', (tester) async {
    final shell = AppShellService.instance;
    addTearDown(() => shell.setActiveItem(AppSidebarItem.dashboard));
    shell.setActiveItem(AppSidebarItem.projects);
    await tester.pumpWidget(
      ShadApp(theme: buildLightTheme(), home: const Text('home')),
    );
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    for (final canPop in [true, false]) {
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => PopScope(
            canPop: canPop,
            child: const Scaffold(
              appBar: AppPageHeader(),
              endDrawer: AppSidebarDrawer(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // In the sidebar it is only a sign.
    await tester.tap(find.widgetWithIcon(IconButton, LucideIcons.panelRight));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(CoolifyBrand),
      ),
    );
    await tester.pumpAndSettle();
    expect(shell.activeItem, AppSidebarItem.projects);
    tester.state<ScaffoldState>(find.byType(Scaffold)).closeEndDrawer();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('brand-home')));
    await tester.pumpAndSettle();
    expect(shell.activeItem, AppSidebarItem.dashboard);
    expect(find.text('home'), findsOneWidget);
    expect(find.byType(AppPageHeader), findsNothing);
  });
}
