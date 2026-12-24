import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/backup_schedules.dart';
import 'package:coolify_mobile/components/chips_field.dart';
import 'package:coolify_mobile/components/domains_editor.dart';
import 'package:coolify_mobile/components/draft_save.dart';
import 'package:coolify_mobile/components/private_key_picker.dart';
import 'package:coolify_mobile/components/resource_icon_tile.dart';
import 'package:coolify_mobile/components/team_badge.dart';
import 'package:coolify_mobile/core/services/app_shell_service.dart';
import 'package:coolify_mobile/core/services/credentials_service.dart';
import 'package:coolify_mobile/core/services/favicon_service.dart';
import 'package:coolify_mobile/core/services/service_logo_service.dart';
import 'package:coolify_mobile/core/utils/compose_domains.dart';
import 'package:coolify_mobile/core/utils/connect_error.dart';
import 'package:coolify_mobile/core/utils/draft.dart';
import 'package:coolify_mobile/core/utils/draft_editor.dart';
import 'package:coolify_mobile/design/cool_toc.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/pages/notifications/index.dart';
import 'package:coolify_mobile/pages/projects/application_config_schema.dart';
import 'package:coolify_mobile/pages/projects/create_environment_resource_page.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/fake_device.dart';
import 'support/record_testing.dart';

void main() {
  Future<void> pumpBare(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      ShadApp(
        theme: buildLightTheme(),
        home: Scaffold(body: Center(child: child)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('names are added with enter and by button, once each', (
    tester,
  ) async {
    var value = 'app';
    await pumpBare(
      tester,
      ChipsField(
        label: 'Databases',
        initialValue: value,
        onChanged: (text) => value = text,
      ),
    );
    await tester.enterText(find.byType(EditableText), 'stats');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'app');
    await tester.tap(find.byKey(const Key('chips-add')));
    await tester.pumpAndSettle();
    expect(value, 'app,stats');
    expect(find.byIcon(LucideIcons.x), findsNWidgets(2));
  });

  testWidgets('a domain is added with enter, the input keeps the focus', (
    tester,
  ) async {
    var value = '';
    await pumpBare(
      tester,
      DomainsField(value: value, onChanged: (text) => value = text),
    );
    await tester.tap(find.byKey(const Key('domains-field')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'a.test');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('https://a.test'), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
  });

  testWidgets('the key picker says when there are no keys', (tester) async {
    await pumpRecord(
      tester,
      FakeCoolify({'GET /security/keys': (_) => FakeCoolify.json([])}),
      Builder(
        builder: (context) => ShadButton(
          onPressed: () => showPrivateKeyPicker(context, selectedUuid: ''),
          child: const Text('pick'),
        ),
      ),
    );
    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
    await settleRequests(tester);
    expect(find.text('No private keys'), findsOneWidget);
  });

  testWidgets('the teams of the user come from the instance', (tester) async {
    await pumpRecord(
      tester,
      FakeCoolify({
        'GET /teams': (_) => FakeCoolify.json([
          {'id': 0, 'name': 'Root'},
          {'id': 1, 'name': ' '},
          {'id': 2, 'name': 'Side'},
        ]),
      }),
      Scaffold(
        body: TeamBadge(
          info: ValueNotifier(const InstanceInfo(teamName: 'Root')),
        ),
      ),
    );
    await tester.tap(find.text('Root'));
    await tester.pumpAndSettle();
    await settleRequests(tester);
    expect(find.text('Side'), findsOneWidget);
  });

  testWidgets('saving without a change says so', (tester) async {
    final draft = DraftEditor(
      const [DraftField('name', DraftType.text)],
      initial: const {'name': 'a'},
    );
    addTearDown(draft.dispose);
    await pumpRecord(
      tester,
      FakeCoolify(const {}),
      Builder(
        builder: (context) => ShadButton(
          onPressed: () => saveDraft(
            context,
            draft,
            send: (_, _) async => fail('nothing to send'),
          ),
          child: const Text('save'),
        ),
      ),
    );
    await tester.tap(find.text('save'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Nothing to save.'), findsOneWidget);
    await dropToasts(tester);
  });

  testWidgets('a status Coolify adds later is shown as it is', (tester) async {
    await pumpBare(
      tester,
      backupExecutionStatus(const BackupExecution({'status': 'paused'})),
    );
    expect(
      find.textContaining(RegExp('paused', caseSensitive: false)),
      findsOneWidget,
    );
  });

  testWidgets('what is under way pulses, unless motion is reduced', (
    tester,
  ) async {
    CoolStatus.animate = CoolSkeleton.animate = true;
    addTearDown(() => CoolStatus.animate = CoolSkeleton.animate = false);
    Widget both({required bool still}) => MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            CoolStatus(label: 'Building', tone: CoolTone.progress),
            CoolSkeleton(width: 40),
          ],
        ),
      ),
    );
    await pumpBare(tester, both(still: false));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    await pumpBare(tester, both(still: true));
    // Would time out while anything still moves.
    await tester.pumpAndSettle();
    await pumpBare(tester, both(still: false));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('a log dims its lines without a level', (tester) async {
    await pumpBare(
      tester,
      const CoolLogView(
        title: 'Logs',
        lines: [CoolLogLine('quiet', tone: CoolLogTone.faint)],
      ),
    );
    expect(find.text('quiet'), findsOneWidget);
  });

  testWidgets('the contents follow the sections, a tap beside closes them', (
    tester,
  ) async {
    Widget page(int count) => SizedBox(
      height: 500,
      child: CoolTocScrollView(
        sections: [
          for (var i = 0; i < count; i++)
            CoolTocSection(
              title: 'Part $i',
              child: const SizedBox(height: 300),
            ),
        ],
      ),
    );
    await pumpBare(tester, page(4));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Part 0'));
    await tester.pumpAndSettle();
    expect(find.text('Part 3'), findsOneWidget);
    await tester.tapAt(
      tester.getBottomLeft(find.byType(CoolTocScrollView)) +
          const Offset(20, -20),
    );
    await tester.pumpAndSettle();
    expect(find.text('Part 3'), findsNothing);

    await pumpBare(tester, page(1));
    await tester.pumpAndSettle();
    expect(find.text('Part 0'), findsOneWidget);
  });

  group('the icon of a resource', () {
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwAD'
      'hgGAWjR9awAAAABJRU5ErkJggg==',
    );

    testWidgets('is the favicon, as SVG or as image', (tester) async {
      for (final (bytes, isSvg, type) in [
        (
          utf8.encode('<svg xmlns="http://www.w3.org/2000/svg"/>'),
          true,
          SvgPicture,
        ),
        (png, false, Image),
        (utf8.encode('no image'), false, Icon),
      ]) {
        await pumpBare(
          tester,
          ResourceIconTile(
            key: UniqueKey(),
            logo: Future.value(Favicon(bytes, isSvg: isSvg)),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();
        await tester.pump();
        expect(find.byType(type), findsOneWidget, reason: '$type');
      }
    });

    testWidgets('is a placeholder while its site has none', (tester) async {
      await pumpBare(tester, const ResourceIconTile(fqdn: ' , '));
      await tester.pumpAndSettle();
      expect(find.byIcon(LucideIcons.box), findsOneWidget);
    });

    testWidgets('a logo in one colour takes that of the text', (tester) async {
      await pumpBare(
        tester,
        const ResourceIconTile(
          asset: 'lib/assets/images/coolify-logo.svg',
          tintAsset: true,
        ),
      );
      expect(
        tester.widget<SvgPicture>(find.byType(SvgPicture)).colorFilter,
        isNotNull,
      );
    });
  });

  test('logos of services come from the instance that is signed in', () async {
    FlutterSecureStorage.setMockInitialValues({
      CredentialsKeys.baseUrl: '"https://coolify.test/"',
      CredentialsKeys.apiToken: "'secret'",
    });
    CredentialsService.instance.resetCache();
    addTearDown(CredentialsService.instance.resetCache);
    late Uri asked;
    final service = ServiceLogoService(
      client: MockClient((request) async {
        asked = request.url;
        return http.Response('<svg/>', 200);
      }),
    );
    expect((await service.fetch('n8n'))?.isSvg, isTrue);
    expect('$asked', 'https://coolify.test/svgs/n8n.svg');
  });

  test('credentials that cannot be read are read again', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final before = FlutterSecureStoragePlatform.instance;
    FlutterSecureStoragePlatform.instance = _BrokenStorage();
    addTearDown(() => FlutterSecureStoragePlatform.instance = before);
    CredentialsService.instance.resetCache();
    await expectLater(
      CredentialsService.instance.getApiToken(),
      throwsStateError,
    );
    await expectLater(
      CredentialsService.instance.getBaseUrl(),
      throwsStateError,
    );
    CredentialsService.instance.resetCache();
  });

  test('a Coolify that is too old is named so', () {
    expect(
      connectErrorTitle(
        const CoolifyConnectException(CoolifyConnectProblem.tooOld, 'old'),
      ),
      'Coolify is too old',
    );
  });

  group('compose domains', () {
    test('come as a list, too, or not at all', () {
      expect(
        readComposeDomains({
          'docker_compose_domains': [
            {'name': 'web', 'domain': 'https://a.test'},
            'junk',
          ],
        }).single['name'],
        'web',
      );
      expect(readComposeDomains({'docker_compose_domains': '{'}), isEmpty);
      expect(composeServiceNames({'docker_compose_raw': 'a: [b'}), isEmpty);
    });

    test('the same service twice keeps the entry with a domain', () {
      expect(
        readComposeDomains({
          'docker_compose_raw': 'services:\n  my-app: {}\n',
          'docker_compose_domains': {
            'my-app': {'domain': 'https://a.test'},
            'my_app': {'domain': ''},
          },
        }).single['domain'],
        'https://a.test',
      );
    });
  });

  test('settings are read in every form the API has for them', () {
    final field = ApplicationConfigSchema.advancedGroups
        .expand((group) => group.fields)
        .firstWhere((f) => f.type == ApplicationConfigFieldType.boolean);
    for (final (value, on) in [('1', true), ('true', true), ('no', false)]) {
      expect(
        ApplicationConfigSchema.readBool(field, {
          field.key: value,
          'settings': {field.key: value},
        }),
        on,
      );
    }
    const labels = ApplicationConfigFieldDefinition(
      'custom_labels',
      ApplicationConfigFieldType.multiline,
    );
    expect(
      ApplicationConfigSchema.readText(labels, {'custom_labels': 'a=b!'}),
      'a=b!',
    );
  });

  testWidgets('a documentation page that does not open is reported', (
    tester,
  ) async {
    final browser = FakeBrowser.install()..works = false;
    await pumpRecord(
      tester,
      FakeCoolify(const {}),
      CreateEnvironmentResourcePage(
        projectUuid: 'p1',
        projectName: 'Shop',
        environment: Environment(uuid: 'e1', name: 'production'),
      ),
    );
    await tester.tap(find.byTooltip('Documentation'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(browser.opened, hasLength(1));
    expect(find.textContaining('Could not open'), findsOneWidget);
    await dropToasts(tester);
  });

  testWidgets('the channels are listed without a request', (tester) async {
    final coolify = FakeCoolify(const {});
    await pumpRecord(
      tester,
      coolify,
      Scaffold(body: NotificationsPage(key: UniqueKey())),
    );
    expect(find.text('Slack'), findsOneWidget);
    expect(coolify.requests, isEmpty);
  });
}

class _BrokenStorage extends FlutterSecureStoragePlatform {
  Never _no() => throw StateError('locked');

  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) async => _no();

  @override
  Future<Map<String, String>> readAll({
    required Map<String, String> options,
  }) async => _no();

  @override
  Future<bool> containsKey({
    required String key,
    required Map<String, String> options,
  }) async => _no();

  @override
  Future<void> write({
    required String key,
    required String value,
    required Map<String, String> options,
  }) async => _no();

  @override
  Future<void> delete({
    required String key,
    required Map<String, String> options,
  }) async => _no();

  @override
  Future<void> deleteAll({required Map<String, String> options}) async => _no();
}
