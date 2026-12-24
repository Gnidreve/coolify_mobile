import 'package:coolify_mobile/components/app_sidebar_drawer.dart';
import 'package:coolify_mobile/core/services/app_shell_service.dart';
import 'package:coolify_mobile/core/services/preferences_service.dart';
import 'package:coolify_mobile/pages/backup_storages/backup_storage_page.dart';
import 'package:coolify_mobile/pages/keys_tokens/index.dart';
import 'package:coolify_mobile/pages/projects/application_details_page.dart';
import 'package:coolify_mobile/pages/projects/create_project_page.dart';
import 'package:coolify_mobile/pages/scheduled_task_page.dart';
import 'package:coolify_mobile/pages/servers/index.dart';
import 'package:coolify_mobile/pages/services/service_page.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_coolify.dart';

void main() {
  late FakeCoolify coolify;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferencesService.instance.init();
  });

  final question = find.text('Discard changes?');

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
  }

  /// Opens [page] above a home page.
  Future<void> open(WidgetTester tester, Widget page) async {
    addTearDown(
      () => AppShellService.instance.setActiveItem(AppSidebarItem.dashboard),
    );
    coolify = FakeCoolify({
      'GET /services/s1': (_) => FakeCoolify.json({
        'uuid': 's1',
        'name': 'stack',
        'status': 'running:healthy',
        'applications': <Object>[],
        'databases': <Object>[],
      }),
      'GET /applications/a1': (_) => FakeCoolify.json({
        'uuid': 'a1',
        'name': 'web',
        'build_pack': 'dockerfile',
        'status': 'running:healthy',
      }),
      'POST /applications/a1/*': (_) => FakeCoolify.json({'message': 'ok'}),
      'GET /applications/a1/*': (_) => FakeCoolify.json(<Object>[]),
    });
    tester.view.physicalSize = const Size(1080, 9000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      coolify.scope(
        ShadApp(
          theme: buildLightTheme(),
          builder: (context, child) => ShadSonner(child: child!),
          home: const Text('home'),
        ),
      ),
    );
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    await tester.pumpAndSettle();
    await settle(tester);
  }

  Finder input(String key) => find.descendant(
    of: find.byWidgetPredicate((w) => w is ShadInputFormField && w.id == key),
    matching: find.byType(EditableText),
  );

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  const service = ServicePage(serviceUuid: 's1', fallbackTitle: 'Service');

  testWidgets('back asks only when something was changed', (tester) async {
    await open(tester, service);
    await back(tester);
    expect(question, findsNothing);
    expect(find.byType(ServicePage), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('back keeps or discards what was typed', (tester) async {
    await open(tester, service);
    await tester.enterText(input('name'), 'shop');
    await back(tester);
    expect(question, findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('shop'), findsOneWidget);

    await back(tester);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(ServicePage), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('back closes the open sidebar first', (tester) async {
    await open(tester, service);
    await tester.enterText(input('name'), 'shop');
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await back(tester);
    expect(find.byType(Drawer), findsNothing);
    expect(question, findsNothing);
    expect(find.text('shop'), findsOneWidget);
  });

  testWidgets('an iPhone has a way back that asks', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await open(tester, service);
      await tester.enterText(input('name'), 'shop');
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Android has no button for what its own one does', (
    tester,
  ) async {
    await open(tester, service);
    expect(find.byTooltip('Back'), findsNothing);
  });

  testWidgets('the logo and the sidebar ask too', (tester) async {
    await open(tester, service);
    await tester.enterText(input('name'), 'shop');
    await tester.tap(find.byKey(const Key('brand-home')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('shop'), findsOneWidget);

    AppShellService.instance.setActiveItem(AppSidebarItem.projects);
    for (final answer in ['Keep editing', 'Discard']) {
      await tester.tap(find.byTooltip('Menu'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AppSidebarDrawer),
          matching: find.text('Servers'),
        ),
      );
      await tester.pumpAndSettle();
      expect(question, findsOneWidget);
      await tester.tap(find.text(answer));
      await tester.pumpAndSettle();
      final left = answer == 'Discard';
      expect(find.text('home'), left ? findsOneWidget : findsNothing);
      expect(
        AppShellService.instance.activeItem,
        left ? AppSidebarItem.servers : AppSidebarItem.projects,
      );
    }
  });

  group('application', () {
    const page = ApplicationDetailsPage(
      applicationUuid: 'a1',
      fallbackTitle: 'web',
    );

    testWidgets('switching the section or tab asks', (tester) async {
      await open(tester, page);
      await tester.enterText(input('name'), 'shop');

      Future<void> pickDangerZone() async {
        await tester.tap(find.byType(ShadSelect<String>).first);
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(ShadOption<String>, 'Danger Zone'),
        );
        await tester.pumpAndSettle();
      }

      await pickDangerZone();
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      // The select is back on the section that is still shown.
      expect(find.text('Danger Zone'), findsNothing);
      expect(find.text('shop'), findsOneWidget);

      await tester.tap(find.text('Logs'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ShadTabs<String>>(find.byType(ShadTabs<String>).first)
            .value,
        'Config',
      );
      expect(find.text('shop'), findsOneWidget);

      // The same switch can be tried again.
      await pickDangerZone();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('shop'), findsNothing);
      expect(find.text('Danger Zone'), findsWidgets);
    });

    testWidgets('an action keeps what was typed', (tester) async {
      await open(tester, page);
      await tester.enterText(input('name'), 'shop');
      await tester.tap(find.byTooltip('Open actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restart').first);
      await tester.pumpAndSettle();
      await settle(tester);
      expect(coolify.writes, isNotEmpty);
      expect(find.text('shop'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
    });
  });

  // Defaults the app fills in are not something the user could lose.
  for (final (name, page, field) in <(String, Widget, String)>[
    ('server', const ServerEditorPage(), 'name'),
    ('private key', const PrivateKeyEditorPage(), 'name'),
    ('project', const CreateProjectPage(), 'name'),
    ('storage', const BackupStoragePage(), 'name'),
    (
      'task',
      const ScheduledTaskPage(owner: (kind: OwnerKind.application, uuid: 'a1')),
      'name',
    ),
  ]) {
    testWidgets('an untouched new $name closes at once', (tester) async {
      await open(tester, page);
      await back(tester);
      expect(question, findsNothing);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('a started new $name asks', (tester) async {
      await open(tester, page);
      await tester.enterText(input(field), 'x');
      await back(tester);
      expect(question, findsOneWidget);
    });
  }
}
