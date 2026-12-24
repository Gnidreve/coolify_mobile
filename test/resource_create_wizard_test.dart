import 'dart:convert';

import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/projects/application_create_page.dart';
import 'package:coolify_mobile/pages/projects/created_resource.dart';
import 'package:coolify_mobile/pages/projects/resource_create_wizard.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  late FakeCoolify coolify;
  CreatedResource? created;

  /// What the wizard created, oldest first.
  List<http.Request> posts() => [
    for (final request in coolify.requests)
      if (request.method == 'POST') request,
  ];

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
  FakeCoolify newCoolify({
    List<Map<String, dynamic>>? servers,
    List<Map<String, dynamic>>? destinations,
  }) => FakeCoolify({
    'POST /applications/*': (_) => FakeCoolify.json({'uuid': 'new'}, 201),
    'POST /databases/*': (_) => FakeCoolify.json({'uuid': 'new'}, 201),
    'POST /services': (_) => FakeCoolify.json({'uuid': 'new'}, 201),
    'GET /servers': (_) => FakeCoolify.json(
      servers ??
          [
            server('s1', 'localhost'),
            server('s2', 'build-box', settings: {'is_build_server': true}),
            server('s3', 'offline', settings: {'is_reachable': false}),
          ],
    ),
    'GET /servers/s1/destinations': (_) => FakeCoolify.json(
      destinations ??
          [
            destination('d1', 'Coolify', 'coolify'),
            destination('d2', 'Internal', 'internal'),
          ],
    ),
    'GET /github-apps': (_) => FakeCoolify.json([
      {
        'id': 7,
        'uuid': 'g1',
        'name': 'Dormed GitHub',
        'html_url': 'https://github.com',
      },
    ]),
    'GET /github-apps/7/repositories': (_) => FakeCoolify.json({
      'repositories': [
        {
          'full_name': 'Gnidreve/dormed24',
          'private': true,
          'default_branch': 'main',
        },
        {'full_name': 'Gnidreve/blog', 'default_branch': 'trunk'},
      ],
    }),
    'GET /github-apps/7/repositories/Gnidreve/dormed24/branches': (_) =>
        FakeCoolify.json({
          'branches': [
            {'name': 'main'},
            {'name': 'develop'},
          ],
        }),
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
    List<Map<String, dynamic>>? servers,
    List<Map<String, dynamic>>? destinations,
  }) async {
    created = null;
    coolify = newCoolify(servers: servers, destinations: destinations);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      coolify.scope(
        ShadApp(
          theme: buildLightTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () async =>
                      created = await Navigator.of(context).push(
                        MaterialPageRoute<CreatedResource>(
                          builder: (_) => ResourceCreateWizard(
                            applicationType: application,
                            databaseType: database,
                            projectUuid: 'p1',
                            projectName: 'Shop',
                            environment: Environment(
                              uuid: 'e1',
                              name: 'production',
                            ),
                          ),
                        ),
                      ),
                  child: const Text('Open'),
                ),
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

    await tester.tap(find.widgetWithText(CoolListRow, 'Coolify'));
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

    expect(posts(), hasLength(1));
    expect(
      posts().single.url.path,
      endsWith('/applications/private-github-app'),
    );
    final body = jsonDecode(posts().single.body) as Map<String, dynamic>;
    expect(body['server_uuid'], 's1');
    expect(body['destination_uuid'], 'd1');
    expect(body['github_app_uuid'], 'g1');
    expect(body['git_repository'], 'Gnidreve/dormed24');
    expect(body['git_branch'], 'main');
    expect(body['build_pack'], 'railpack');
    expect(body['project_uuid'], 'p1');
    expect(body['environment_uuid'], 'e1');
    // Nothing from other resource types.
    expect(body.containsKey('dockerfile'), isFalse);
    expect(body.containsKey('private_key_uuid'), isFalse);
    // Coolify names it.
    expect(body.containsKey('name'), isFalse);
    // Created: the wizard is gone too and hands over what to open.
    expect(created, isA<CreatedApplication>());
    expect(created!.uuid, 'new');
    expect(find.byType(ResourceCreateWizard), findsNothing);
  });

  testWidgets('back goes to the previous step, then leaves the wizard', (
    tester,
  ) async {
    await openWizard(
      tester,
      application: ApplicationCreateType.privateGithubApp,
    );
    await tester.tap(find.widgetWithText(CoolListRow, 'Coolify'));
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
  });

  testWidgets('PostgreSQL asks for the image and is then created', (
    tester,
  ) async {
    await openWizard(
      tester,
      database: DatabaseServiceType.postgresql,
      servers: [server('s1', 'localhost')],
      destinations: [
        destination('d1', 'Coolify', 'coolify'),
        // Databases cannot run on Swarm, so this is no choice.
        destination('d9', 'Swarm', 'swarm-net', type: 'swarm'),
      ],
    );
    expect(find.text('Select an image'), findsOneWidget);
    expect(posts(), isEmpty);

    await tester.tap(find.text('PGVector 18'));
    await settle(tester);

    expect(posts().single.url.path, endsWith('/databases/postgresql'));
    expect(jsonDecode(posts().single.body), {
      'project_uuid': 'p1',
      'environment_uuid': 'e1',
      'environment_name': 'production',
      'server_uuid': 's1',
      'destination_uuid': 'd1',
      'image': 'pgvector/pgvector:pg18',
    });
    expect(find.byType(ResourceCreateWizard), findsNothing);
    expect(created, isA<CreatedDatabase>());
    expect(created!.uuid, 'new');
  });

  testWidgets('an engine with one image is created without a question', (
    tester,
  ) async {
    await openWizard(
      tester,
      database: DatabaseServiceType.mysql,
      servers: [server('s1', 'localhost')],
      destinations: [destination('d1', 'Coolify', 'coolify')],
    );
    expect(posts().single.url.path, endsWith('/databases/mysql'));
    expect(
      (jsonDecode(posts().single.body) as Map).containsKey('image'),
      isFalse,
    );
    expect((created! as CreatedDatabase).type, DatabaseServiceType.mysql);
  });

  testWidgets('back from a form reached without steps leaves the wizard', (
    tester,
  ) async {
    await openWizard(
      tester,
      application: ApplicationCreateType.dockerfile,
      servers: [server('s1', 'localhost')],
      destinations: [destination('d1', 'Coolify', 'coolify')],
    );
    expect(find.byType(ApplicationCreatePage), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(ApplicationCreatePage), findsNothing);
    expect(find.byType(ResourceCreateWizard), findsNothing);
    expect(find.text('Open'), findsOneWidget);
    expect(created, isNull);
    expect(posts(), isEmpty);
  });

  testWidgets('without a usable server the wizard says so', (tester) async {
    await openWizard(
      tester,
      application: ApplicationCreateType.publicGit,
      servers: [
        server('s2', 'build-box', settings: {'is_build_server': true}),
      ],
    );
    expect(find.text('No usable server'), findsOneWidget);
  });

  testWidgets('a private repository asks for the server and a key', (
    tester,
  ) async {
    await openWizard(
      tester,
      application: ApplicationCreateType.privateDeployKey,
      servers: [
        {...server('s1', 'localhost'), 'description': 'the box'},
        server('s9', 'second'),
      ],
      destinations: [destination('d1', 'Coolify', 'coolify')],
    );
    coolify.on(
      'GET /security/keys',
      (_) => FakeCoolify.json([
        {'uuid': 'k1', 'name': 'deploy', 'description': 'for git'},
        {'uuid': 'k2', 'fingerprint': 'SHA256:bbb'},
      ]),
    );
    expect(find.text('the box'), findsOneWidget);
    await tester.tap(find.text('localhost'));
    await settle(tester);
    expect(find.text('for git'), findsOneWidget);
    // A key without a name goes by its UUID.
    await tester.tap(find.text('k2'));
    await settle(tester);
    final page = tester.widget<ApplicationCreatePage>(
      find.byType(ApplicationCreatePage),
    );
    expect(page.placement.serverUuid, 's1');
    expect(page.source.privateKeyUuid, 'k2');
  });

  testWidgets('Gitea asks for its app', (tester) async {
    await openWizard(
      tester,
      application: ApplicationCreateType.privateGiteaApp,
    );
    coolify.on(
      'GET /gitea-apps',
      (_) => FakeCoolify.json([
        {
          'id': 3,
          'uuid': 't1',
          'name': 'My Gitea',
          'html_url': 'https://git.test',
        },
      ]),
    );
    await tester.tap(find.text('Internal'));
    await settle(tester);
    await tester.tap(find.text('My Gitea'));
    await settle(tester);
    final page = tester.widget<ApplicationCreatePage>(
      find.byType(ApplicationCreatePage),
    );
    expect(page.source.giteaAppUuid, 't1');
  });

  testWidgets('repositories can be searched', (tester) async {
    await openWizard(
      tester,
      application: ApplicationCreateType.privateGithubApp,
      destinations: [destination('d1', 'Coolify', 'coolify')],
    );
    coolify.on(
      'GET /github-apps/7/repositories',
      (_) => FakeCoolify.json({
        'repositories': [
          for (var i = 0; i < 12; i++)
            {'full_name': 'acme/repo$i', 'default_branch': 'main'},
        ],
      }),
    );
    await tester.tap(find.text('Dormed GitHub'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText), 'REPO7');
    await tester.pumpAndSettle();
    expect(find.text('acme/repo7'), findsOneWidget);
    expect(find.text('acme/repo1'), findsNothing);
    await tester.enterText(find.byType(EditableText), 'nothing like it');
    await tester.pumpAndSettle();
    expect(find.byType(CoolEmptyState), findsOneWidget);
  });

  testWidgets('says what is missing at every step', (tester) async {
    for (final (type, routes, tap) in [
      (ApplicationCreateType.publicGit, {'GET /servers/s1/destinations'}, ''),
      (ApplicationCreateType.privateGithubApp, {'GET /github-apps'}, ''),
      (
        ApplicationCreateType.privateGithubApp,
        {'GET /github-apps/7/repositories'},
        'Dormed GitHub',
      ),
      (ApplicationCreateType.privateDeployKey, {'GET /security/keys'}, ''),
      (ApplicationCreateType.privateGiteaApp, {'GET /gitea-apps'}, ''),
    ]) {
      await openWizard(
        tester,
        application: type,
        servers: [server('s1', 'localhost'), server('s9', 'second')],
        destinations: [destination('d1', 'Coolify', 'coolify')],
      );
      for (final route in routes) {
        coolify.on(route, (_) => FakeCoolify.json(<Object?>[]));
      }
      await tester.tap(find.text('localhost'));
      await settle(tester);
      if (tap.isNotEmpty) {
        await tester.tap(find.text(tap));
        await settle(tester);
      }
      expect(find.byType(CoolEmptyState), findsOneWidget, reason: '$routes');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a step that fails can be loaded again, or left', (tester) async {
    await openWizard(
      tester,
      application: ApplicationCreateType.privateGithubApp,
    );
    final answer = FakeCoolify.json({'message': 'GitHub is down.'}, 500);
    coolify.on('GET /github-apps', (_) => answer);
    await tester.tap(find.text('Internal'));
    await settle(tester);
    expect(find.textContaining('GitHub is down.'), findsOneWidget);
    // Back shows the step it came from.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Internal'), findsOneWidget);
    await tester.tap(find.text('Internal'));
    await settle(tester);
    coolify.on('GET /github-apps', (_) => FakeCoolify.json(<Object?>[]));
    await tester.tap(find.text('Retry'));
    await settle(tester);
    expect(find.textContaining('GitHub is down.'), findsNothing);
  });

  testWidgets('a first step that fails leaves the wizard on back', (
    tester,
  ) async {
    await openWizard(tester, application: ApplicationCreateType.publicGit);
    await tester.binding.handlePopRoute();
    await settle(tester);
    coolify.on('GET /servers', (_) => FakeCoolify.json({'message': 'no'}, 500));
    await tester.tap(find.text('Open'));
    await settle(tester);
    expect(find.text('Retry'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(ResourceCreateWizard), findsNothing);
  });
}
