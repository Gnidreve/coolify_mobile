import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/projects/application_create_page.dart';
import 'package:coolify_mobile/pages/projects/resource_create_wizard.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  final posts = <http.Request>[];

  Map<String, dynamic> server(
    String uuid,
    String name, {
    Map<String, dynamic> settings = const {},
  }) => {
    'uuid': uuid,
    'name': name,
    'ip': '10.0.0.1',
    'settings': {'is_reachable': true, 'is_usable': true, ...settings},
  };

  Map<String, dynamic> destination(
    String uuid,
    String name,
    String network, {
    String type = 'standalone',
  }) => {
    'uuid': uuid,
    'name': name,
    'network': network,
    'type': type,
    'server_uuid': 's1',
  };

  /// Two usable servers by default; [servers] and [destinations] replace
  /// the answers of those endpoints.
  http.Client fakeApi({
    List<Map<String, dynamic>>? servers,
    List<Map<String, dynamic>>? destinations,
  }) => MockClient((request) async {
    final path = request.url.path;
    Object? body;
    if (request.method == 'POST') {
      posts.add(request);
      body = {'uuid': 'new'};
    } else if (path.endsWith('/servers')) {
      body =
          servers ??
          [
            server('s1', 'localhost'),
            server('s2', 'build-box', settings: {'is_build_server': true}),
            server('s3', 'offline', settings: {'is_reachable': false}),
          ];
    } else if (path.endsWith('/servers/s1/destinations')) {
      body =
          destinations ??
          [
            destination('d1', 'Coolify', 'coolify'),
            destination('d2', 'Internal', 'internal'),
          ];
    } else if (path.endsWith('/github-apps')) {
      body = [
        {
          'id': 7,
          'uuid': 'g1',
          'name': 'Dormed GitHub',
          'html_url': 'https://github.com',
        },
      ];
    } else if (path.endsWith('/github-apps/7/repositories')) {
      body = {
        'repositories': [
          {
            'full_name': 'Gnidreve/dormed24',
            'private': true,
            'default_branch': 'main',
          },
          {'full_name': 'Gnidreve/blog', 'default_branch': 'trunk'},
        ],
      };
    } else if (path.endsWith('/repositories/Gnidreve/dormed24/branches')) {
      body = {
        'branches': [
          {'name': 'main'},
          {'name': 'develop'},
        ],
      };
    }
    if (body == null) return http.Response('not found', 404);
    return http.Response(
      jsonEncode(body),
      request.method == 'POST' ? 201 : 200,
      headers: {'content-type': 'application/json'},
    );
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  /// Opens the wizard from a page with a button, so leaving it shows.
  Future<void> openWizard(
    WidgetTester tester, {
    ApplicationCreateType? application,
    DatabaseServiceType? database,
  }) async {
    FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    });
    posts.clear();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ShadApp(
        theme: buildLightTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<bool>(
                    builder: (_) => ResourceCreateWizard(
                      applicationType: application,
                      databaseType: database,
                      projectUuid: 'p1',
                      projectName: 'Shop',
                      environment: Environment(uuid: 'e1', name: 'production'),
                    ),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await settle(tester);
  }

  testWidgets('GitHub App: destination, app and repository before the form', (
    tester,
  ) async {
    await http.runWithClient(() async {
      await openWizard(
        tester,
        application: ApplicationCreateType.privateGithubApp,
      );

      // localhost is the only usable server, so the wizard starts at the
      // destination; build and unreachable servers are no choice.
      expect(find.text('Select a server'), findsNothing);
      expect(find.text('Select a destination'), findsOneWidget);
      expect(find.text('Network: coolify'), findsOneWidget);
      expect(find.text('Network: internal'), findsOneWidget);

      await tester.tap(find.text('Coolify'));
      await settle(tester);
      expect(find.text('Choose GitHub App'), findsOneWidget);

      await tester.tap(find.text('Dormed GitHub'));
      await settle(tester);
      expect(find.text('Choose repository'), findsOneWidget);
      expect(find.text('Private'), findsOneWidget);

      await tester.tap(find.text('Gnidreve/dormed24'));
      await settle(tester);

      // The form shows the picks read-only and has no UUID fields.
      expect(find.byType(ApplicationCreatePage), findsOneWidget);
      expect(find.text('localhost'), findsOneWidget);
      expect(find.text('coolify'), findsOneWidget);
      expect(find.text('Gnidreve/dormed24'), findsOneWidget);
      expect(find.textContaining('UUID'), findsNothing);
      expect(find.text('Server Uuid'), findsNothing);

      await tester.tap(find.text('Create'));
      await settle(tester);
    }, fakeApi);

    expect(posts, hasLength(1));
    expect(posts.single.url.path, endsWith('/applications/private-github-app'));
    final body = jsonDecode(posts.single.body) as Map<String, dynamic>;
    expect(body['server_uuid'], 's1');
    expect(body['destination_uuid'], 'd1');
    expect(body['github_app_uuid'], 'g1');
    expect(body['git_repository'], 'Gnidreve/dormed24');
    expect(body['git_branch'], 'main');
    expect(body['build_pack'], 'nixpacks');
    expect(body['project_uuid'], 'p1');
    expect(body['environment_uuid'], 'e1');
    // Nothing from other resource types.
    expect(body.containsKey('dockerfile'), isFalse);
    expect(body.containsKey('private_key_uuid'), isFalse);
    // Created: the wizard is gone too.
    expect(find.byType(ResourceCreateWizard), findsNothing);
  });

  testWidgets('back goes to the previous step, then leaves the wizard', (
    tester,
  ) async {
    await http.runWithClient(() async {
      await openWizard(
        tester,
        application: ApplicationCreateType.privateGithubApp,
      );
      await tester.tap(find.text('Coolify'));
      await settle(tester);
      expect(find.text('Choose GitHub App'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('Select a destination'), findsOneWidget);

      // The server step was taken automatically, so back leaves.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(ResourceCreateWizard), findsNothing);
      expect(find.text('Open'), findsOneWidget);
    }, fakeApi);
  });

  testWidgets('a database with one server and network goes to the form', (
    tester,
  ) async {
    await http.runWithClient(
      () async {
        await openWizard(tester, database: DatabaseServiceType.postgresql);

        expect(find.byType(DatabaseFormPage), findsOneWidget);
        expect(find.text('localhost'), findsOneWidget);
        expect(find.text('coolify'), findsOneWidget);

        await tester.tap(find.text('Create'));
        await settle(tester);
      },
      () => fakeApi(
        servers: [server('s1', 'localhost')],
        destinations: [
          destination('d1', 'Coolify', 'coolify'),
          // Databases cannot run on Swarm, so this is no choice.
          destination('d9', 'Swarm', 'swarm-net', type: 'swarm'),
        ],
      ),
    );

    expect(posts.single.url.path, endsWith('/databases/postgresql'));
    final body = jsonDecode(posts.single.body) as Map<String, dynamic>;
    expect(body['server_uuid'], 's1');
    expect(body['destination_uuid'], 'd1');
  });

  testWidgets('back from a form reached without steps leaves the wizard', (
    tester,
  ) async {
    await http.runWithClient(
      () async {
        await openWizard(tester, database: DatabaseServiceType.redis);
        expect(find.byType(DatabaseFormPage), findsOneWidget);

        await tester.binding.handlePopRoute();
        await settle(tester);
        expect(find.byType(DatabaseFormPage), findsNothing);
        expect(find.byType(ResourceCreateWizard), findsNothing);
        expect(find.text('Open'), findsOneWidget);
      },
      () => fakeApi(
        servers: [server('s1', 'localhost')],
        destinations: [destination('d1', 'Coolify', 'coolify')],
      ),
    );
    expect(posts, isEmpty);
  });

  testWidgets('without a usable server the wizard says so', (tester) async {
    await http.runWithClient(
      () => openWizard(tester, application: ApplicationCreateType.publicGit),
      () => fakeApi(
        servers: [
          server('s2', 'build-box', settings: {'is_build_server': true}),
        ],
      ),
    );
    expect(find.text('No usable server'), findsOneWidget);
  });
}
