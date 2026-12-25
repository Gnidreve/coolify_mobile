import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/coolify_scope.dart';
import 'package:coolify_mobile/components/runtime_logs.dart';
import 'package:coolify_mobile/components/token_permissions.dart';
import 'package:coolify_mobile/core/services/coolify_connection.dart';
import 'package:coolify_mobile/core/services/credentials_service.dart';
import 'package:coolify_mobile/pages/projects/application_deployment_details_page.dart';
import 'package:coolify_mobile/pages/servers/index.dart';
import 'package:coolify_mobile/pages/tags/index.dart';
import 'package:coolify_mobile/pages/tags/tag_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/fake_device.dart';
import 'support/record_testing.dart';

/// A Coolify with one of everything, whose token has only [abilities].
FakeCoolify _coolify(List<String>? abilities) => FakeCoolify(
  {
    'GET /tags': (_) => FakeCoolify.json([
      {'uuid': 't1', 'name': 'production'},
    ]),
    'GET /applications': (_) => FakeCoolify.json([
      {'uuid': 'a1', 'name': 'web', 'status': 'running:healthy'},
    ]),
    'GET /resources': (_) => FakeCoolify.json([]),
    'GET /security/keys': (_) => FakeCoolify.json([]),
    'GET /servers/s1': (_) =>
        FakeCoolify.json({'uuid': 's1', 'name': 'box', 'settings': {}}),
  },
  null,
  true,
  null,
  abilities,
);

const _tag = {'uuid': 't1', 'name': 'production'};

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    });
    CredentialsService.instance.resetCache();
  });

  group('the token', () {
    test('can what its abilities say; root can everything', () {
      const reader = ApiToken({
        'abilities': ['read'],
      });
      expect(reader.can(TokenPermission.read), isTrue);
      expect(reader.can(TokenPermission.readSensitive), isFalse);
      expect(reader.name, '');
      for (final all in ['root', '*']) {
        final token = ApiToken({
          'abilities': [all],
        });
        expect(TokenPermission.values.every(token.can), isTrue);
      }
    });

    test('is only read from an answer that is one', () {
      expect(ApiToken.tryParse('<html>'), isNull);
      expect(ApiToken.tryParse('"4.7.13"'), isNull);
      expect(ApiToken.tryParse('{"message":"Hi"}'), isNull);
      expect(ApiToken.tryParse('{"abilities":[]}'), isNotNull);
    });

    test('follows a change in Coolify, and survives an outage', () async {
      var answer = http.Response('{"abilities":["read"]}', 200);
      Object? failure;
      final connection = CoolifyConnection(
        httpClientFactory: () => MockClient((request) async {
          if (request.url.path.endsWith('/version')) {
            return http.Response('4.7.13', 200);
          }
          if (failure != null) throw failure;
          return answer;
        }),
      );
      bool? canDelete() => connection.token.value?.can(TokenPermission.delete);

      await connection.refresh(); // Not connected yet.
      expect(connection.token.value, isNull);
      await connection.client();
      expect(canDelete(), isFalse);

      answer = http.Response('{"abilities":["read","delete"]}', 200);
      await connection.refresh();
      expect(canDelete(), isTrue);

      answer = http.Response('down', 503);
      await connection.refresh();
      expect(canDelete(), isTrue);
      failure = http.ClientException('lost');
      await connection.refresh();
      expect(canDelete(), isTrue);

      // A Coolify without the endpoint does not tell.
      failure = null;
      answer = http.Response('not found', 404);
      await connection.refresh();
      expect(connection.token.value, isNull);
    });
  });

  testWidgets('a locked button explains itself and links to Coolify', (
    tester,
  ) async {
    final browser = FakeBrowser.install();
    final coolify = _coolify(['read']);
    await pumpRecord(tester, coolify, TagPage(tag: const ResourceTag(_tag)));

    await tester.tap(find.text('Delete tag'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Permission missing'), findsOneWidget);
    expect(find.textContaining('the delete permission,'), findsOneWidget);
    await tester.tap(find.text('Open API tokens'));
    await tester.pumpAndSettle();
    expect(browser.opened, ['https://coolify.test/security/api-tokens']);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Redeploy all'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.textContaining('the deploy permission,'), findsOneWidget);
    expect(coolify.writes, isEmpty);
  });

  testWidgets('nothing is locked with the permission, or when Coolify does '
      'not tell', (tester) async {
    for (final abilities in [
      null,
      ['root'],
    ]) {
      await pumpRecord(
        tester,
        _coolify(abilities),
        TagPage(key: UniqueKey(), tag: const ResourceTag(_tag)),
      );
      expect(find.byIcon(LucideIcons.lock), findsNothing);
      await tester.tap(find.text('Delete tag'));
      await tester.pumpAndSettle();
      expect(find.text('Delete production?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a new record needs write', (tester) async {
    await pumpRecord(
      tester,
      _coolify(['read']),
      const Scaffold(body: TagsPage()),
    );
    await tester.tap(find.text('New tag'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.textContaining('the write permission,'), findsOneWidget);
  });

  testWidgets('a form is read-only without write', (tester) async {
    await pumpRecord(
      tester,
      _coolify(['read', 'deploy']),
      const ServerEditorPage(uuid: 's1'),
    );
    expect(find.text('Read-only'), findsOneWidget);
    await tester.tap(find.text('box').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);

    await tester.tap(find.text('Read-only'));
    await tester.pumpAndSettle();
    expect(find.textContaining('the write permission,'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Both permissions are needed, one is missing.
    await tester.scrollUntilVisible(
      find.text('Run Docker Cleanup'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Run Docker Cleanup'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.textContaining('the write permission,'), findsOneWidget);
  });

  testWidgets('logs are locked as a whole, and open with the permission', (
    tester,
  ) async {
    final token = ValueNotifier<ApiToken?>(
      const ApiToken({
        'abilities': ['read'],
      }),
    );
    final coolify = _coolify(null);
    await pumpRecord(
      tester,
      coolify,
      CoolifyScope(
        connection: _Connection(coolify.api, token),
        child: const Scaffold(
          body: RuntimeLogsSection(
            owner: (kind: OwnerKind.database, uuid: 'd1'),
          ),
        ),
      ),
    );
    expect(find.text('Logs are locked'), findsOneWidget);
    expect(find.text('Runtime logs'), findsNothing);
    await tester.tap(find.text('How to unlock'));
    await tester.pumpAndSettle();
    expect(find.textContaining('read:sensitive permission,'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    token.value = const ApiToken({
      'abilities': ['read', 'read:sensitive'],
    });
    await tester.pumpAndSettle();
    expect(find.text('Runtime logs'), findsOneWidget);
  });

  testWidgets('the log of a deployment is locked, not empty', (tester) async {
    final coolify = _coolify(['read'])
      ..on(
        'GET /deployments/d1',
        (_) =>
            FakeCoolify.json({'deployment_uuid': 'd1', 'status': 'finished'}),
      );
    await pumpRecord(
      tester,
      coolify,
      const ApplicationDeploymentDetailsPage(deploymentUuid: 'd1'),
    );
    expect(find.textContaining('lines'), findsNothing);
    await tester.tap(find.text('Open'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Permission missing'), findsOneWidget);
  });

  testWidgets('several missing permissions are all named', (tester) async {
    await pumpRecord(
      tester,
      _coolify(['read']),
      Scaffold(
        body: NeedsPermission(const [
          TokenPermission.write,
          TokenPermission.deploy,
        ], child: ShadButton(onPressed: () {}, child: const Text('Log in'))),
      ),
    );
    await tester.tap(find.text('Log in'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('the write and deploy permissions,'),
      findsOneWidget,
    );
  });

  testWidgets('the app settings list what the token may do', (tester) async {
    final browser = FakeBrowser.install();
    final token = ValueNotifier<ApiToken?>(null);
    await pumpRecord(
      tester,
      _coolify(null),
      CoolifyScope(
        connection: _Connection(_coolify(null).api, token),
        child: const Scaffold(body: TokenPermissionsRow()),
      ),
    );
    expect(find.text('API token'), findsNothing);

    token.value = const ApiToken({
      'name': 'Phone',
      'abilities': ['read', 'deploy'],
      'scopes': [
        {'scope': 'project', 'uuid': 'p1'},
      ],
    });
    await tester.pumpAndSettle();
    await tester.tap(find.text('API token'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Phone, limited to'), findsOneWidget);
    expect(find.byIcon(LucideIcons.check), findsNWidgets(2));
    expect(find.byIcon(LucideIcons.lock), findsNWidgets(4));
    await tester.tap(find.text('Change in Coolify'));
    await tester.pumpAndSettle();
    expect(browser.opened, ['https://coolify.test/security/api-tokens']);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    token.value = const ApiToken({'name': 'Phone', 'abilities': []});
    await tester.pumpAndSettle();
    await tester.tap(find.text('API token'));
    await tester.pumpAndSettle();
    expect(find.text('Phone'), findsOneWidget);
  });
}

/// A connection whose token changes while its pages are open.
class _Connection extends CoolifyConnection {
  _Connection(super.api, this.token) : super.fixed();

  @override
  final ValueNotifier<ApiToken?> token;
}
