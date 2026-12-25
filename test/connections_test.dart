import 'package:coolify_mobile/components/record_list_page.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/pages/destinations/index.dart';
import 'package:coolify_mobile/pages/integrations/index.dart';
import 'package:coolify_mobile/pages/registries/index.dart';
import 'package:coolify_mobile/pages/sources/index.dart';
import 'package:coolify_mobile/pages/teams/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/fake_device.dart';
import 'support/record_testing.dart';

/// The pages for what Coolify connects to: destinations, registries,
/// integrations and sources; and the team.
void main() {
  late FakeCoolify coolify;

  setUp(
    () => FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    }),
  );

  FakeRoute answer(Object? body, [int status = 200]) =>
      (_) => FakeCoolify.json(body, status);
  final done = answer({'message': 'ok'});

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    await tester.tap(finder.last);
    await tester.pumpAndSettle();
    await settleRequests(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tapOn(tester, find.text(text));

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('record-save')));
    await settleRequests(tester);
    await settleRequests(tester);
  }

  Future<void> enter(WidgetTester tester, String id, String text) =>
      tester.enterText(inputOf(id), text);

  /// Confirms with the [action] of the second dialog.
  Future<void> delete(WidgetTester tester, String icon, String action) async {
    await tapOn(tester, find.byTooltip(icon));
    await tapText(tester, 'Cancel');
    expect(coolify.writes, isEmpty);
    await tapOn(tester, find.byTooltip(icon));
    await tapText(tester, action);
    await settleRequests(tester);
    expect(find.byType(CoolDialog), findsNothing);
    await dropToasts(tester);
  }

  group('destinations', () {
    setUp(() {
      coolify = FakeCoolify({
        'GET /servers': answer([
          {'uuid': 'v1', 'name': 'main'},
          {'uuid': 'v2', 'name': 'other'},
        ]),
        'GET /destinations': answer([
          {'uuid': 'd1', 'name': 'web', 'network': 'net', 'server_uuid': 'v1'},
          {'uuid': 'd2', 'name': 'lost', 'network': 'gone', 'server_uuid': 'x'},
        ]),
        'POST /servers/*/destinations': answer({'uuid': 'd3'}, 201),
        'PATCH /destinations/*': answer({'uuid': 'd1'}),
        'DELETE /destinations/*': done,
      });
    });

    Future<void> pump(WidgetTester tester) =>
        pumpRecord(tester, coolify, const Scaffold(body: DestinationsPage()));

    testWidgets('are created on the chosen server', (tester) async {
      await pump(tester);
      expect(find.text('main · net'), findsOneWidget);
      expect(find.text('gone'), findsOneWidget);
      await tapText(tester, 'New destination');
      await save(tester);
      expect(find.text('Enter a network.'), findsOneWidget);
      await tapText(tester, 'main');
      await tapText(tester, 'other');
      await enter(tester, 'destination_network', ' apps ');
      await enter(tester, 'destination_name', 'Apps');
      await save(tester);
      expect(coolify.sent('POST /servers/v2/destinations'), hasLength(1));
      expect(coolify.lastBody('POST /servers/v2/destinations'), {
        'name': 'Apps',
        'network': 'apps',
      });
      expect(coolify.sent('GET /destinations'), hasLength(2));
      await dropToasts(tester);
    });

    testWidgets('need a server', (tester) async {
      coolify
        ..on('GET /servers', answer([]))
        ..on('GET /destinations', answer([]));
      await pump(tester);
      expect(find.text('No destinations yet'), findsOneWidget);
      await tapText(tester, 'New destination');
      await enter(tester, 'destination_network', 'apps');
      await save(tester);
      expect(find.text('Add a server first.'), findsOneWidget);
      expect(coolify.writes, isEmpty);
    });

    testWidgets('are renamed', (tester) async {
      await pump(tester);
      await tapText(tester, 'web');
      await enter(tester, 'destination_name', '');
      await save(tester);
      expect(find.text('Enter a name.'), findsOneWidget);
      await enter(tester, 'destination_name', 'shop');
      await save(tester);
      expect(coolify.lastBody('PATCH /destinations/d1'), {'name': 'shop'});
      await dropToasts(tester);
    });

    testWidgets('are deleted', (tester) async {
      await pump(tester);
      await tapText(tester, 'web');
      await delete(tester, 'Delete destination', 'Delete destination');
      expect(coolify.writes.single.url.path, endsWith('/destinations/d1'));
    });
  });

  group('registries', () {
    setUp(() {
      coolify = FakeCoolify({
        'GET /servers': answer([
          {'uuid': 'v1', 'name': 'main'},
          {'uuid': 'v2', 'name': 'offline'},
          {'uuid': 'v3', 'name': 'fresh'},
        ]),
        'GET /servers/v1/registries': answer({
          'error': null,
          'registries': [
            {'registry': 'docker.io', 'logged_in': false, 'used_by': []},
            {
              'registry': 'ghcr.io:443',
              'logged_in': true,
              'source': 'auths',
              'username': 'octocat',
              'used_by': [
                {'type': 'Application', 'name': 'web'},
                {'type': 'Service', 'name': 'api'},
              ],
            },
            {'registry': 'ecr', 'logged_in': true, 'source': 'credHelpers'},
          ],
        }),
        'GET /servers/v2/registries': answer({
          'error': 'The server is not reachable.',
          'registries': [
            {'registry': 'quay.io', 'logged_in': false},
          ],
        }),
        'GET /servers/v3/registries': answer({'error': null, 'registries': []}),
        'POST /servers/*/registries': done,
        'POST /servers/*/registries/*/check': done,
        'DELETE /servers/*/registries/*': done,
      });
    });

    Future<void> pump(WidgetTester tester) =>
        pumpRecord(tester, coolify, const Scaffold(body: RegistriesPage()));

    testWidgets('show the state on each server', (tester) async {
      await pump(tester);
      expect(find.text('octocat · Used by web, api'), findsOneWidget);
      expect(find.text('Not logged in'), findsOneWidget);
      expect(find.text('Logged in'), findsOneWidget);
      expect(find.text('Credential helper'), findsOneWidget);
      expect(find.text('Unknown'), findsOneWidget);
      expect(find.text('The server is not reachable.'), findsOneWidget);
      expect(find.text('Not logged in to any registry'), findsOneWidget);
    });

    testWidgets('need a server', (tester) async {
      coolify.on('GET /servers', answer([]));
      await pump(tester);
      expect(find.text('No servers yet'), findsOneWidget);
    });

    testWidgets('are logged in to', (tester) async {
      await pump(tester);
      await tapOn(tester, find.text('Log in').first);
      await tapOn(tester, find.byTooltip('Close'));
      await tester.tap(find.text('Log in').first);
      await tester.pumpAndSettle();
      await enter(tester, 'registry_host', 'quay.io');
      await save(tester);
      expect(find.textContaining('Fill in the registry'), findsOneWidget);
      await enter(tester, 'registry_username', 'me');
      await enter(tester, 'registry_password', 'secret ');
      await save(tester);
      expect(coolify.lastBody('POST /servers/v1/registries'), {
        'registry': 'quay.io',
        'username': 'me',
        'password': 'secret ',
      });
      expect(coolify.sent('GET /servers/v1/registries'), hasLength(2));
      expect(coolify.sent('GET /servers/v2/registries'), hasLength(1));
      await dropToasts(tester);
    });

    testWidgets('tell when a login does not work any more', (tester) async {
      coolify.on(
        'POST /servers/*/registries/*/check',
        answer({'message': 'Login check failed: denied'}, 400),
      );
      await pump(tester);
      await tapText(tester, 'ghcr.io:443');
      await tapText(tester, 'Test');
      expect(find.text('Login check failed: denied'), findsOneWidget);
      expect(coolify.writes.single.url.pathSegments, contains('ghcr.io:443'));
    });

    testWidgets('are logged out from', (tester) async {
      await pump(tester);
      await tapText(tester, 'ecr');
      expect(find.byTooltip('Delete login'), findsNothing);
      await tapOn(tester, find.byTooltip('Close'));
      await tapText(tester, 'ghcr.io:443');
      await delete(tester, 'Delete login', 'Delete');
      expect(coolify.writes.single.method, 'DELETE');
      expect(coolify.writes.single.url.pathSegments.last, 'ghcr.io:443');
    });
  });

  group('integrations', () {
    setUp(() {
      coolify = FakeCoolify({
        'GET /security/integration-tokens': answer([
          {
            'uuid': 'i1',
            'name': 'dns',
            'provider': 'cloudflare',
            'capabilities': ['dns', 'tunnel'],
            'automatic_dns': false,
            'proxied_dns': true,
            'dns_zones_count': 1,
          },
          {'uuid': 'i2', 'name': 'more', 'provider': 'cloudflare'},
          {'uuid': 'i3', 'name': 'keys', 'provider': 'vault'},
          {'uuid': 'i4', 'name': 'new', 'provider': 'future'},
        ]),
        'POST /security/integration-tokens': answer({'uuid': 'x'}, 201),
        'PATCH /security/integration-tokens/*': answer({'uuid': 'i1'}),
        'DELETE /security/integration-tokens/*': done,
        'POST /security/integration-tokens/*/sync-zones': answer({
          'zones_count': 2,
        }),
      });
    });

    Future<void> pump(WidgetTester tester) =>
        pumpRecord(tester, coolify, const Scaffold(body: IntegrationsPage()));

    Future<void> choose(WidgetTester tester, String from, String to) async {
      await tapText(tester, from);
      await tapText(tester, to);
    }

    testWidgets('list every provider', (tester) async {
      await pump(tester);
      expect(find.text('Cloudflare · 1 domain'), findsOneWidget);
      expect(find.text('Cloudflare · 0 domains'), findsOneWidget);
      expect(find.text('HashiCorp Vault'), findsOneWidget);
      expect(find.text('future'), findsOneWidget);
    });

    testWidgets('add Cloudflare', (tester) async {
      await pump(tester);
      await tapText(tester, 'New token');
      await save(tester);
      expect(find.text('Enter a name.'), findsOneWidget);
      await enter(tester, 'integration_name', 'cf');
      await save(tester);
      expect(find.text('Enter the token.'), findsOneWidget);
      await enter(tester, 'integration_token', 'abc');
      await tapOn(tester, find.byKey(const Key('integration-tunnel')));
      await save(tester);
      expect(coolify.lastBody('POST /security/integration-tokens'), {
        'provider': 'cloudflare',
        'name': 'cf',
        'token': 'abc',
        'capabilities': ['dns', 'tunnel'],
        'automatic_dns': true,
        'proxied_dns': false,
      });
      await dropToasts(tester);
    });

    testWidgets('add Infisical and Vault', (tester) async {
      await pump(tester);
      await tapText(tester, 'New token');
      await choose(tester, 'Cloudflare', 'Infisical');
      await enter(tester, 'integration_name', 'inf');
      await enter(tester, 'integration_token', 'abc');
      await save(tester);
      expect(find.text('Enter the base URL.'), findsOneWidget);
      await enter(tester, 'integration_base_url', 'https://a.example.com');
      await save(tester);
      expect(find.text('Enter the client ID.'), findsOneWidget);
      await enter(tester, 'integration_client_id', 'me');
      await save(tester);
      expect(coolify.lastBody('POST /security/integration-tokens'), {
        'provider': 'infisical',
        'name': 'inf',
        'token': 'abc',
        'metadata': {'base_url': 'https://a.example.com', 'client_id': 'me'},
      });
      await dropToasts(tester);

      await tapText(tester, 'New token');
      await choose(tester, 'Cloudflare', 'HashiCorp Vault');
      await enter(tester, 'integration_name', 'vault');
      await enter(tester, 'integration_token', 'abc');
      await enter(tester, 'integration_base_url', 'https://v.example.com');
      await enter(tester, 'integration_namespace', 'ns');
      await save(tester);
      expect(
        coolify.lastBody('POST /security/integration-tokens')['metadata'],
        {'base_url': 'https://v.example.com', 'namespace': 'ns'},
      );
      await dropToasts(tester);
    });

    testWidgets('are changed without sending what stays', (tester) async {
      await pump(tester);
      await tapText(tester, 'dns');
      await tapOn(tester, find.byKey(const Key('integration-automatic-dns')));
      await tapOn(tester, find.byKey(const Key('integration-proxied-dns')));
      await save(tester);
      expect(coolify.lastBody('PATCH /security/integration-tokens/i1'), {
        'name': 'dns',
        'capabilities': ['dns', 'tunnel'],
        'automatic_dns': true,
        'proxied_dns': false,
      });
      await dropToasts(tester);
      await tapText(tester, 'keys');
      await save(tester);
      expect(coolify.lastBody('PATCH /security/integration-tokens/i3'), {
        'name': 'keys',
      });
      await dropToasts(tester);
    });

    testWidgets('read their domains again', (tester) async {
      await pump(tester);
      await tapText(tester, 'dns');
      await tapText(tester, 'Refresh domains');
      await settleRequests(tester);
      expect(coolify.writes.single.url.path, endsWith('/i1/sync-zones'));
      expect(coolify.sent('GET /security/integration-tokens'), hasLength(2));
      await dropToasts(tester);
    });

    testWidgets('are deleted', (tester) async {
      await pump(tester);
      await tapText(tester, 'keys');
      await delete(tester, 'Delete token', 'Delete');
      expect(coolify.writes.single.method, 'DELETE');
    });
  });

  group('sources', () {
    Map<String, Object?> source(String name, [Map<String, Object?>? more]) => {
      'id': 7,
      'name': name,
      'html_url': 'https://git.example.com',
      'custom_user': 'git',
      'custom_port': 22,
      'is_public': false,
      'is_system_wide': false,
      ...?more,
    };

    setUp(() {
      coolify = FakeCoolify({
        'GET /github-apps': answer([
          source('Public GitHub', {'is_public': true}),
          source('hub', {
            'organization': 'acme',
            'app_id': 1,
            'installation_id': 2,
          }),
          source('half'),
        ]),
        'GET /gitlab-apps': answer([source('lab')]),
        'GET /gitea-apps': answer([
          source('tea', {'is_connected': true}),
        ]),
        'PATCH /github-apps/*': done,
        'PATCH /gitlab-apps/*': done,
        'DELETE /gitlab-apps/*': done,
      });
    });

    Future<void> pump(WidgetTester tester) =>
        pumpRecord(tester, coolify, const Scaffold(body: SourcesPage()));

    testWidgets('show every provider but not the public ones', (tester) async {
      await pump(tester);
      expect(find.text('GitHub · acme'), findsOneWidget);
      expect(find.text('Public GitHub'), findsNothing);
      expect(find.text('Connected'), findsNWidgets(2));
      expect(find.text('Setup incomplete'), findsOneWidget);
      final browser = FakeBrowser.install();
      await tapText(tester, 'New source');
      await tapText(tester, 'Open the sources in Coolify');
      expect(browser.opened, ['https://coolify.test/sources']);
    });

    testWidgets('leave out Gitea where Coolify has none', (tester) async {
      coolify = FakeCoolify(
        {
          'GET /github-apps': answer([source('hub')]),
          'GET /gitlab-apps': answer([]),
        },
        null,
        true,
        '4.6.0',
      );
      await pump(tester);
      expect(find.text('hub'), findsOneWidget);
      expect(coolify.sent('GET /gitea-apps'), isEmpty);
    });

    testWidgets('send only what changed', (tester) async {
      await pump(tester);
      await tapText(tester, 'hub');
      await save(tester);
      expect(find.byType(CoolDialog), findsNothing);
      expect(coolify.writes, isEmpty);

      await tapText(tester, 'hub');
      await enter(tester, 'source_name', '');
      await save(tester);
      expect(find.text('Enter a name and a Git user.'), findsOneWidget);
      await enter(tester, 'source_name', 'hub2');
      await enter(tester, 'source_port', '99999');
      await save(tester);
      expect(find.textContaining('between 1 and 65535'), findsOneWidget);
      await enter(tester, 'source_port', '2222');
      await enter(tester, 'source_owner', '');
      await enter(tester, 'source_user', 'me');
      await tapOn(tester, find.byKey(const Key('source-system-wide')));
      await save(tester);
      expect(coolify.lastBody('PATCH /github-apps/7'), {
        'name': 'hub2',
        'organization': '',
        'custom_user': 'me',
        'custom_port': 2222,
        'is_system_wide': true,
      });
      await dropToasts(tester);
    });

    testWidgets('of GitLab have a group', (tester) async {
      await pump(tester);
      await tapText(tester, 'lab');
      await enter(tester, 'source_owner', 'team');
      await save(tester);
      expect(coolify.lastBody('PATCH /gitlab-apps/7'), {'group_name': 'team'});
      await dropToasts(tester);
    });

    testWidgets('are deleted', (tester) async {
      await pump(tester);
      await tapText(tester, 'lab');
      await delete(tester, 'Delete source', 'Delete source');
      expect(coolify.writes.single.url.path, endsWith('/gitlab-apps/7'));
    });

    testWidgets('of Gitea are only shown', (tester) async {
      await pump(tester);
      await tapText(tester, 'tea');
      expect(find.byKey(const Key('record-save')), findsNothing);
      expect(find.byTooltip('Delete source'), findsNothing);
      expect(find.text('Open the sources in Coolify'), findsOneWidget);
    });

    testWidgets('can be loaded again after an error', (tester) async {
      coolify.on('GET /gitlab-apps', (_) => http.Response('down', 503));
      await pump(tester);
      expect(find.text('Could not load the sources'), findsOneWidget);
      expect(find.byType(RecordListPage), findsNothing);
    });
  });

  group('team', () {
    setUp(() {
      coolify = FakeCoolify({
        'GET /team': answer({
          'id': 1,
          'name': 'Acme',
          'description': 'The shop',
          'is_build_server_fallback_enabled': true,
        }),
        'GET /team/members': answer([
          {'name': 'Alex', 'email': 'a@example.com'},
          {'name': 'Robin', 'two_factor_confirmed_at': '2026-01-01'},
          {'name': 'Kim', 'two_factor_confirmed_at': null},
        ]),
        'PATCH /team': answer({'id': 1}),
      });
    });

    Future<void> pump(WidgetTester tester) =>
        pumpRecord(tester, coolify, const Scaffold(body: TeamPage()));

    testWidgets('shows who is in it', (tester) async {
      await pump(tester);
      expect(find.text('The shop'), findsOneWidget);
      expect(find.text('a@example.com'), findsOneWidget);
      expect(find.text('2FA'), findsOneWidget);
      expect(find.text('No 2FA'), findsOneWidget);
      final browser = FakeBrowser.install();
      await tapText(tester, 'Manage members in Coolify');
      expect(browser.opened, ['https://coolify.test/team/members']);
    });

    testWidgets('saves a switch, and turns it back on an error', (
      tester,
    ) async {
      await pump(tester);
      final fallback = find.byKey(
        const Key('is_build_server_fallback_enabled'),
      );
      await tapOn(tester, fallback);
      expect(coolify.lastBody('PATCH /team'), {
        'is_build_server_fallback_enabled': false,
      });
      expect(tester.widget<ShadSwitch>(fallback).value, isFalse);

      coolify.on('PATCH /team', answer({'message': 'Not allowed.'}, 403));
      final scan = find.byKey(const Key('scan_images_on_new_servers'));
      await tapOn(tester, scan);
      expect(tester.widget<ShadSwitch>(scan).value, isFalse);
      expect(find.text('Not allowed.'), findsOneWidget);
      await dropToasts(tester);
    });

    testWidgets('hides what an older Coolify does not have', (tester) async {
      coolify = FakeCoolify(
        {
          'GET /team': answer({'id': 1, 'name': 'Acme'}),
          'GET /team/members': answer([]),
        },
        null,
        true,
        '4.6.0',
      );
      await pump(tester);
      expect(find.byKey(const Key('scan_images_on_new_servers')), findsNothing);
    });
  });
}
