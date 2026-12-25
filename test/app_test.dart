import 'dart:async';

import 'package:coolify_mobile/app/app.dart';
import 'package:coolify_mobile/components/app_sidebar_drawer.dart';
import 'package:coolify_mobile/core/services/app_shell_service.dart';
import 'package:coolify_mobile/core/services/coolify_connection.dart';
import 'package:coolify_mobile/core/services/credentials_service.dart';
import 'package:coolify_mobile/core/services/fcm_client_service.dart';
import 'package:coolify_mobile/core/services/preferences_service.dart';
import 'package:coolify_mobile/core/services/update_service.dart';
import 'package:coolify_mobile/pages/app_settings/index.dart';
import 'package:coolify_mobile/pages/dashboard/index.dart';
import 'package:coolify_mobile/pages/home/index.dart';
import 'package:coolify_mobile/pages/login/index.dart';
import 'package:coolify_mobile/pages/notifications/index.dart';
import 'package:coolify_mobile/pages/update/update_required_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_coolify.dart';
import 'support/fake_device.dart';
import 'support/record_testing.dart';

class _Updates extends UpdateService {
  _Updates(this.update) : super(enabled: true);

  final AppUpdate? update;

  @override
  Future<AppUpdate?> checkForUpdate() async => update;
}

const _saved = {
  'coolify_base_url': 'https://coolify.test',
  'coolify_api_token': 'token',
};

/// The whole app, from its start to the pages.
void main() {
  late FakeCoolify coolify;
  late String version;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferencesService.instance.init();
    AppShellService.instance.setActiveItem(AppSidebarItem.dashboard);
    AppShellService.instance.instanceInfo = const InstanceInfo();
    dotenv.testLoad(fileInput: '');
    version = '4.7.12';
    coolify = FakeCoolify({
      'GET /version': (_) => http.Response(version, 200),
      'GET /team': (_) => FakeCoolify.json({'id': 0, 'name': 'Root Team'}),
    }, (_) => FakeCoolify.json(<Object?>[]));
  });

  Future<void> start(
    WidgetTester tester, {
    Map<String, String> saved = _saved,
    AppUpdate? update,
    bool noUpdateService = false,
  }) async {
    FlutterSecureStorage.setMockInitialValues({...saved});
    tester.view.physicalSize = const Size(1800, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      CoolifyApp(
        connection: CoolifyConnection(
          httpClientFactory: () => coolify.httpClient,
        ),
        updates: noUpdateService ? null : _Updates(update),
      ),
    );
    await settleRequests(tester);
  }

  Future<void> openPage(WidgetTester tester, AppSidebarItem item) async {
    AppShellService.instance.setActiveItem(item);
    await tester.pumpAndSettle();
  }

  group('login', () {
    testWidgets('wants a URL and a token', (tester) async {
      await start(tester, saved: {}, noUpdateService: true);
      expect(find.byType(LoginPage), findsOneWidget);
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();
      expect(find.text('URL is required.'), findsOneWidget);
      expect(find.text('API token is required.'), findsOneWidget);
      expect(coolify.requests, isEmpty);
    });

    testWidgets('says when the address is none', (tester) async {
      await start(tester, saved: {});
      await tester.enterText(inputOf('base_url'), 'coolify');
      await tester.enterText(inputOf('api_token'), 'token');
      await tester.tap(find.text('Connect'));
      await tester.pump();
      expect(find.text('Please enter a valid URL.'), findsOneWidget);
      await dropToasts(tester);
    });

    testWidgets('saves nothing that does not connect', (tester) async {
      coolify.on('GET /version', (_) => http.Response('no', 401));
      await start(tester, saved: {});
      await tester.enterText(inputOf('base_url'), 'https://coolify.test');
      await tester.enterText(inputOf('api_token'), 'wrong');
      await tester.tap(find.text('Connect'));
      await settleRequests(tester);
      expect(find.text('Invalid API token'), findsOneWidget);
      expect(find.byType(LoginPage), findsOneWidget);
      expect(await CredentialsService.instance.getApiToken(), isNull);
      await dropToasts(tester);
    });

    testWidgets('shows what the token may do before the dashboard', (
      tester,
    ) async {
      var abilities = ['read'];
      coolify.on(
        'GET /token',
        (_) => FakeCoolify.json({'name': 'Phone', 'abilities': abilities}),
      );
      await start(tester, saved: {});
      await tester.enterText(inputOf('base_url'), 'https://coolify.test');
      await tester.enterText(inputOf('api_token'), 'token');
      await tester.tap(find.text('Connect'));
      await settleRequests(tester);
      expect(find.text('You are connected'), findsOneWidget);
      expect(find.byIcon(LucideIcons.check), findsOneWidget);

      Future<void> checkAgain() async {
        await tester.tap(find.text('Check again'));
        await settleRequests(tester);
      }

      await checkAgain();
      expect(find.textContaining('still the same'), findsOneWidget);
      await dropToasts(tester);
      abilities = ['read', 'deploy'];
      await checkAgain();
      expect(find.byIcon(LucideIcons.check), findsNWidgets(2));
      coolify.on('GET /version', (_) => http.Response('down', 503));
      await checkAgain();
      expect(find.text('The server did not answer.'), findsOneWidget);
      await dropToasts(tester);
      coolify.on('GET /version', (_) => http.Response(version, 200));

      // Back from the browser it looks by itself.
      abilities = ['root'];
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settleRequests(tester);
      expect(find.byIcon(LucideIcons.lock), findsNothing);

      await tester.tap(find.text('Start'));
      await settleRequests(tester);
      await settleRequests(tester);
      expect(find.byType(DashboardPage), findsOneWidget);
    });

    testWidgets('does not show it again on the next start', (tester) async {
      coolify.on(
        'GET /token',
        (_) => FakeCoolify.json({
          'name': 'Phone',
          'abilities': ['read'],
        }),
      );
      await start(tester);
      await settleRequests(tester);
      expect(find.text('You are connected'), findsNothing);
      expect(find.byType(DashboardPage), findsOneWidget);
    });

    testWidgets('takes the defaults of the build and opens the dashboard', (
      tester,
    ) async {
      dotenv.testLoad(
        fileInput:
            'COOLIFY_BASE_URL=https://coolify.test/\nCOOLIFY_AUTH_TOKEN=token',
      );
      await start(tester, saved: {});
      await tester.tap(find.text('Connect'));
      await settleRequests(tester);
      await settleRequests(tester);
      expect(find.byType(DashboardPage), findsOneWidget);
      expect(
        await CredentialsService.instance.getBaseUrl(),
        'https://coolify.test',
      );
    });

    testWidgets('comes up when the saved credentials are unreadable', (
      tester,
    ) async {
      const channel = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      await start(tester, saved: {});
      await tester.pumpWidget(const SizedBox());
      var cleared = false;
      FlutterSecureStorage.setMockInitialValues({});
      CredentialsService.instance.resetCache();
      final storage = FlutterSecureStoragePlatform.instance;
      addTearDown(() => FlutterSecureStoragePlatform.instance = storage);
      FlutterSecureStoragePlatform.instance =
          MethodChannelFlutterSecureStorage();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.method == 'deleteAll') {
          cleared = true;
          return null;
        }
        throw PlatformException(code: 'BadPaddingException');
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      await tester.pumpWidget(
        CoolifyApp(connection: CoolifyConnection(), updates: _Updates(null)),
      );
      await settleRequests(tester);
      expect(find.byType(LoginPage), findsOneWidget);
      expect(cleared, isTrue);
    });
  });

  group('the splash screen', () {
    /// Whether Android still shows it: it goes with the first frame.
    bool shown(WidgetTester tester) => !tester.binding.sendFramesToEngine;

    Future<Completer<void>> startSlowly(WidgetTester tester) async {
      final answer = Completer<void>();
      coolify.on('GET /version', (_) async {
        await answer.future;
        return http.Response('4.7.12', 200);
      });
      tester.binding.resetFirstFrameSent();
      await start(tester);
      return answer;
    }

    testWidgets('stays until the dashboard is there', (tester) async {
      final answer = await startSlowly(tester);
      expect(shown(tester), isTrue);

      answer.complete();
      await settleRequests(tester);
      expect(shown(tester), isFalse);
      expect(find.byType(DashboardPage), findsOneWidget);
    });

    testWidgets('gives way to a sign of life on a slow network', (
      tester,
    ) async {
      final answer = await startSlowly(tester);
      await tester.pump(const Duration(seconds: 4));
      expect(shown(tester), isFalse);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      answer.complete();
      await settleRequests(tester);
      expect(find.byType(DashboardPage), findsOneWidget);
    });

    testWidgets('gives way to the login', (tester) async {
      tester.binding.resetFirstFrameSent();
      await start(tester, saved: {});
      expect(shown(tester), isFalse);
      expect(find.byType(LoginPage), findsOneWidget);
    });
  });

  testWidgets('a newer release comes before everything else', (tester) async {
    PackageInfo.setMockInitialValues(
      appName: 'Coolify Mobile',
      packageName: 'p',
      version: '1.0.0',
      buildNumber: '10',
      buildSignature: '',
    );
    await start(
      tester,
      update: const AppUpdate(
        version: '1.1.0',
        build: 20,
        apkUrl: 'https://example.com/a.apk',
        sha256: null,
        notes: '',
      ),
    );
    expect(find.byType(UpdateRequiredPage), findsOneWidget);
    expect(find.text('v1.0.0  →  v1.1.0'), findsOneWidget);
  });

  group('an instance that does not answer', () {
    testWidgets('can be tried again', (tester) async {
      coolify.on('GET /version', (_) => http.Response('down', 503));
      await start(tester);
      expect(find.text('Connection failed'), findsOneWidget);
      coolify.on('GET /version', (_) => http.Response('4.7.12', 200));
      await tester.tap(find.text('Retry'));
      await settleRequests(tester);
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('can be replaced by another', (tester) async {
      coolify.on('GET /version', (_) => http.Response('down', 503));
      await start(tester);
      await tester.tap(find.text('Re-enter credentials'));
      await settleRequests(tester);
      expect(find.byType(LoginPage), findsOneWidget);
      expect(await CredentialsService.instance.getBaseUrl(), isNull);
    });
  });

  testWidgets('the bar does without a team that does not load', (tester) async {
    coolify.on('GET /team', (_) => http.Response('down', 503));
    await start(tester);
    await settleRequests(tester);
    final info = AppShellService.instance.instanceInfoListenable.value;
    expect(info.isLoadingTeam, isFalse);
    expect('${info.server?.version}', '4.7.12');
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  testWidgets('every entry of the sidebar has a page', (tester) async {
    await start(tester);
    expect(
      AppShellService.instance.instanceInfoListenable.value.teamName,
      'Root Team',
    );
    for (final item in AppSidebarItem.values) {
      AppShellService.instance.setActiveItem(item);
      await settleRequests(tester);
      expect(tester.takeException(), isNull, reason: item.label);
      expect(find.byType(HomePage), findsOneWidget);
    }
    await tester.tap(find.byIcon(LucideIcons.panelRight));
    await tester.pumpAndSettle();
    expect(find.byType(AppSidebarDrawer), findsOneWidget);
    await dropToasts(tester);
  });

  testWidgets('coming back to the app looks for a new server version', (
    tester,
  ) async {
    await start(tester);
    version = '4.7.13';
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settleRequests(tester);
    final info = AppShellService.instance.instanceInfoListenable.value;
    expect('${info.server?.version}', '4.7.13');
    expect(info.teamName, 'Root Team');
  });

  testWidgets('toasts stay above the navigation bar', (tester) async {
    await start(tester);
    tester.view.viewPadding = const FakeViewPadding(bottom: 144);
    await tester.pumpAndSettle();
    final padding = tester
        .widget<ShadSonner>(find.byType(ShadSonner).last)
        .padding;
    expect((padding! as EdgeInsets).bottom, 16 + 48 + 20);
  });

  group('the settings', () {
    testWidgets('change the theme', (tester) async {
      await start(tester);
      await openPage(tester, AppSidebarItem.appSettings);
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(PreferencesService.instance.getThemeMode(), ThemeMode.dark);
      expect(
        tester.widget<ShadApp>(find.byType(ShadApp)).themeMode,
        ThemeMode.dark,
      );
    });

    testWidgets('open the pages on the web', (tester) async {
      final browser = FakeBrowser.install();
      await start(tester);
      await openPage(tester, AppSidebarItem.settings);
      for (final label in [
        'Profile',
        "What's New",
        'Documentation',
        'Sponsor us',
      ]) {
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }
      expect(browser.opened, hasLength(4));
      expect(browser.opened.first, 'https://coolify.test/profile');

      // Feedback is about the app, so it is with the settings of the app.
      expect(find.text('Feedback'), findsNothing);
      await openPage(tester, AppSidebarItem.appSettings);
      await tester.ensureVisible(find.text('Feedback'));
      await tester.tap(find.text('Feedback'));
      await tester.pumpAndSettle();
      expect(browser.opened.last, endsWith('/coolify_mobile/issues'));
      await openPage(tester, AppSidebarItem.settings);

      browser.works = false;
      await tester.tap(find.text('Documentation'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not open'), findsOneWidget);
      await dropToasts(tester);
    });

    testWidgets('of the app and the Firebase channel lead to each other', (
      tester,
    ) async {
      await start(tester);
      await openPage(tester, AppSidebarItem.appSettings);
      await tester.ensureVisible(find.text('Firebase channel'));
      await tester.tap(find.text('Firebase channel'));
      await settleRequests(tester);
      expect(find.byType(NotificationChannelPage), findsOneWidget);

      AppShellService.instance.setActiveItem(AppSidebarItem.dashboard);
      await tester.tap(find.text('This device'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationChannelPage), findsNothing);
      expect(find.byType(AppSettingsPage), findsOneWidget);
    });

    testWidgets('log out only after asking', (tester) async {
      await start(tester);
      await openPage(tester, AppSidebarItem.appSettings);
      await tester.ensureVisible(find.text('Log out'));
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(await CredentialsService.instance.hasCredentials(), isTrue);

      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ShadButton, 'Log out'));
      await settleRequests(tester);
      expect(find.byType(LoginPage), findsOneWidget);
      expect(await CredentialsService.instance.hasCredentials(), isFalse);
    });
  });

  group('a push message', () {
    final push = FcmClientService.instance;

    testWidgets('is shown while the app is open, and leads to its page', (
      tester,
    ) async {
      await start(tester);
      push.receive(const FcmMessage());
      for (final level in ['error', 'success', 'info']) {
        push.receive(
          FcmMessage(title: 'Hi $level', body: 'text', level: level),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Hi $level'), findsOneWidget);
      }
      await dropToasts(tester);

      push.receive(const FcmMessage(body: 'Test', event: 'test'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await settleRequests(tester);
      expect(find.byType(NotificationChannelPage), findsOneWidget);
      await dropToasts(tester);
    });

    testWidgets('that started the app opens once it is ready', (tester) async {
      final browser = FakeBrowser.install();
      push.openRequest.value = const FcmMessage(url: 'https://coolify.test/x');
      await start(tester);
      await tester.pumpAndSettle();
      expect(browser.opened, ['https://coolify.test/x']);
      expect(push.openRequest.value, isNull);
    });
  });
}
