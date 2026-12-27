// Renders screens with the real fonts, for looking at the design.
// Not part of `flutter test`: run with
//   flutter test test_screens --update-goldens
// The PNGs land in test_screens/goldens/ (ignored by git).
//
// Outside test/, so the analyzer does not know it is a test.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/domain_conflict_dialog.dart';
import 'package:coolify_mobile/components/runtime_log_sheet.dart';
import 'package:coolify_mobile/components/live_log.dart';
import 'package:coolify_mobile/components/domains_editor.dart';
import 'package:coolify_mobile/components/environment_variables.dart';
import 'package:coolify_mobile/components/backup_schedules.dart';
import 'package:coolify_mobile/components/scheduled_tasks.dart';
import 'package:coolify_mobile/pages/databases/backup_schedule_page.dart';
import 'package:coolify_mobile/components/storages.dart';
import 'package:coolify_mobile/pages/scheduled_task_page.dart';
import 'package:coolify_mobile/components/app_page_header.dart';
import 'package:coolify_mobile/components/app_sidebar_drawer.dart';
import 'package:coolify_mobile/components/team_badge.dart';
import 'package:coolify_mobile/core/services/app_shell_service.dart';
import 'package:coolify_mobile/core/services/fcm_client_service.dart';
import 'package:coolify_mobile/core/services/preferences_service.dart';
import 'package:coolify_mobile/design/cool_toc.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/pages/backup_storages/backup_storage_page.dart';
import 'package:coolify_mobile/pages/backup_storages/index.dart';
import 'package:coolify_mobile/pages/shared_variables/index.dart';
import 'package:coolify_mobile/pages/destinations/index.dart';
import 'package:coolify_mobile/pages/integrations/index.dart';
import 'package:coolify_mobile/pages/registries/index.dart';
import 'package:coolify_mobile/pages/sources/index.dart';
import 'package:coolify_mobile/pages/tags/index.dart';
import 'package:coolify_mobile/pages/teams/index.dart';
import 'package:coolify_mobile/pages/tags/tag_page.dart';
import 'package:coolify_mobile/components/resource_tags.dart';
import 'package:coolify_mobile/pages/dashboard/index.dart';
import 'package:coolify_mobile/pages/projects/environment_resources_page.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/keys_tokens/index.dart';
import 'package:coolify_mobile/pages/login/index.dart';
import 'package:coolify_mobile/pages/login/token_permissions_page.dart';
import 'package:coolify_mobile/pages/app_settings/fcm_device_section.dart';
import 'package:coolify_mobile/pages/notifications/index.dart';
import 'package:coolify_mobile/pages/projects/application_deployment_details_page.dart';
import 'package:coolify_mobile/pages/projects/deployment_log_sheet.dart';
import 'package:coolify_mobile/pages/projects/application_details_page.dart';
import 'package:coolify_mobile/pages/projects/application_config_danger_zone_page.dart';
import 'package:coolify_mobile/components/application_config_section_editor.dart';
import 'package:coolify_mobile/pages/projects/application_config_schema.dart';
import 'package:coolify_mobile/pages/projects/application_create_page.dart';
import 'package:coolify_mobile/pages/projects/resource_create_selection.dart';
import 'package:coolify_mobile/pages/projects/resource_create_wizard.dart';
import 'package:coolify_mobile/pages/projects/create_environment_resource_page.dart';
import 'package:coolify_mobile/pages/projects/create_project_page.dart';
import 'package:coolify_mobile/pages/projects/index.dart';
import 'package:coolify_mobile/pages/servers/index.dart';
import 'package:coolify_mobile/pages/app_settings/index.dart';
import 'package:coolify_mobile/pages/settings/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/material.dart';
import 'package:coolify_mobile/pages/services/service_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../test/support/fake_coolify.dart';
import '../test/support/real_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';


Map<String, dynamic> _deployment(String uuid, String status, Duration ago, String message) => {
  'deployment_uuid': uuid,
  'status': status,
  'created_at': DateTime.now().subtract(ago).toUtc().toIso8601String(),
  'commit_message': message,
};

/// Scrolls the server page so the whole private key card shows.
Future<void> _showKeyCard(WidgetTester tester) async {
  await tester.scrollUntilVisible(find.text('Change'), 200, scrollable: find.byType(Scrollable).first);
  await tester.drag(find.byType(Scrollable).first, const Offset(0, 240));
  await tester.pumpAndSettle();
}

/// Set to hold the key list back, for the picker's loading state.
Completer<void>? _keysHold;
var _keyListCalls = 0;

final _coolify = FakeCoolify(
  {
  'GET /applications': (_) => FakeCoolify.json([
    {'uuid': 'a1', 'name': 'dormed24.de'},
    {'uuid': 'a2', 'name': 'timing-lab'},
  ]),
  'GET /deployments/applications/a1': (_) => FakeCoolify.json({
    'deployments': [
      _deployment('d1', 'finished', const Duration(hours: 2), 'Merge pull request #89 from claude/admin-panel'),
      _deployment('d2', 'failed', const Duration(hours: 6), 'Merge pull request #88 from claude/contact-form'),
    ],
  }),
  'GET /deployments/applications/a2': (_) => FakeCoolify.json({
    'deployments': [
      _deployment('d3', 'in_progress', const Duration(minutes: 3), 'Tune the scheduler'),
      _deployment('d4', 'finished', const Duration(hours: 7), ''),
    ],
  }),
  'GET /deployments/d1': (_) => FakeCoolify.json({
    'deployment_uuid': 'd1',
    'application_name': 'dormed24.de',
    'server_name': 'localhost',
    'status': 'finished',
    'commit': '3f9c2a71b0d4e8f6a2c1',
    'commit_message': 'Merge pull request #89 from claude/admin-panel',
    'created_at': DateTime.now().subtract(const Duration(hours: 2)).toUtc().toIso8601String(),
    'git_type': 'github',
    'is_webhook': true,
    'logs': jsonEncode([
      for (final (i, e) in <(String?, String, String, bool)>[
        (null, 'Docker 29.2.1 with BuildKit and Buildx detected on deployment server.', 'stdout', false),
        (null, 'Starting deployment of dormed24.de to localhost.', 'stdout', false),
        (null, 'Preparing container with helper image: coollabsio/coolify-helper:1.0.19', 'stdout', false),
        ('docker run -d --network coolify --name ozn62o helper:1.0.19', "Unable to find image 'helper:1.0.19' locally", 'stderr', true),
        (null, '----------------------------------------', 'stdout', false),
        (null, 'Importing Gnidreve/dormed24:main (commit sha aeffb23) to /artifacts/ozn62o.', 'stdout', false),
        (null, 'Build-time environment variable warning: APP_ENV=staging', 'warning', false),
        (null, 'Pulling & building required images.', 'stdout', false),
        (null, 'Removing old containers.', 'stdout', false),
        (null, 'Starting new application.', 'stdout', false),
        (null, 'Container app-fxhxu5 Created \n Container app-fxhxu5 Starting', 'stdout', false),
        (null, 'Container app-fxhxu5 Started', 'stdout', false),
        (null, 'New container started.', 'stdout', false),
        ('docker logs app-fxhxu5', 'Error: could not reach redis, retrying', 'stderr', false),
      ].indexed)
        {
          'command': e.$1,
          'output': e.$2,
          'type': e.$3,
          'hidden': e.$4,
          'timestamp': DateTime.utc(2026, 12, 20, 10, 27, 18 + i * 3).toIso8601String(),
          'batch': e.$1 == null ? 1 : 2 + i,
          'order': i + 1,
        },
    ]),
  }),
  'GET /databases/db1': (_) => FakeCoolify.json({
    'uuid': 'db1',
    'name': 'postgresql-database-x4k2',
    'image': 'postgres:18-alpine',
    'status': 'exited:unhealthy',
    'postgres_user': 'postgres',
    'postgres_db': 'postgres',
  }),
  'GET /services/sv1': (_) => FakeCoolify.json({
    'uuid': 'sv1',
    'name': 'service-k3v9',
    'status': 'running:healthy',
    'connect_to_docker_network': false,
    'docker_compose_raw': 'services:\n  web:\n    image: nginx:1.27\n  db:\n    image: postgres:18-alpine\n',
    'applications': [
      {'name': 'web', 'image': 'nginx:1.27', 'status': 'running:healthy', 'fqdn': 'https://shop.example.com'},
    ],
    'databases': [
      {'name': 'db', 'image': 'postgres:18-alpine', 'status': 'running:healthy'},
    ],
  }),
  'GET /servers/s1': (_) => FakeCoolify.json({
    'uuid': 's1',
    'name': 'localhost',
    'description': 'This machine',
    'ip': 'host.docker.internal',
    'port': 22,
    'user': 'root',
    'private_key_id': 1,
    'proxy': {'type': 'TRAEFIK'},
    'settings': {
      'concurrent_builds': 2,
      'dynamic_timeout': 3600,
      'deployment_queue_limit': 25,
      'connection_timeout': 10,
      'server_disk_usage_notification_threshold': 80,
      'server_disk_usage_check_frequency': '0 23 * * *',
      'server_disk_usage_notification_interval_hours': 24,
      'server_timezone': 'Europe/Berlin',
      'server_role': 'both',
      'is_terminal_enabled': true,
      'backup_compression_cpu_percentage': 100,
      'wildcard_domain': 'https://apps.example.com',
    },
  }),
  'GET /s3-storages': (_) => FakeCoolify.json(_backupStorages),
  'GET /security/keys': (_) async {
    // The page's own lookup answers; the picker's call can be held.
    _keyListCalls++;
    if (_keyListCalls > 1) await _keysHold?.future;
    return FakeCoolify.json([
      {'id': 1, 'uuid': 'k1', 'name': 'localhost key', 'fingerprint': 'SHA256:3v8kL0Pq2mB9xY7cT4rE1wN6uH5gJ0aZ'},
      {'id': 2, 'uuid': 'k2', 'name': 'hetzner deploy', 'fingerprint': 'SHA256:Qe7Rt2Yu9Io4Pa1Sd6Fg3Hj8Kl5Zx0Cv'},
    ]);
  },
  'GET /applications/a1/logs': (_) => FakeCoolify.json({
    'logs': [
      for (var i = 0; i < 40; i++)
        '2026-12-18T21:${(10 + i).toString().padLeft(2, '0')}:04Z GET /api/products 200 ${12 + i % 7}ms',
    ].join('\n'),
  }),
  'GET /applications/a1': (_) => FakeCoolify.json({
    'uuid': 'a1',
    'name': 'dormed24.de',
    'description': 'Shop',
    'status': 'running:healthy',
    'fqdn': 'https://dormed24.de,https://www.dormed24.de',
    'git_repository': 'Gnidreve/dormed24',
    'git_branch': 'main',
    'build_pack': 'nixpacks',
    'ports_exposes': '3000',
    'settings': {'is_static': false, 'is_force_https_enabled': true, 'is_auto_deploy_enabled': true},
    'install_command': 'npm ci',
    'build_command': 'npm run build',
    'start_command': 'npm start',
  }),
  'GET /projects': (_) => FakeCoolify.json([
    {'uuid': 'p1', 'name': 'dormed24', 'description': 'Shop and admin'},
    {'uuid': 'p2', 'name': 'timing-lab', 'description': ''},
  ]),
  'GET /projects/*/environments': (_) => FakeCoolify.json([
    {'id': 1, 'name': 'production'},
    {'id': 2, 'name': 'staging'},
  ]),
  'GET /resources': (_) => FakeCoolify.json([
    {'uuid': 'r1', 'environment_id': 1, 'type': 'application'},
    {'uuid': 'r2', 'environment_id': 1, 'type': 'application'},
    {'uuid': 'r3', 'environment_id': 2, 'type': 'application'},
  ]),
  'GET /servers/s1/destinations': (_) => FakeCoolify.json([
    {'uuid': 'd1', 'name': 'Coolify', 'network': 'coolify', 'type': 'standalone'},
    {'uuid': 'd2', 'name': 'Shop internal', 'network': 'shop-internal', 'type': 'standalone'},
  ]),
  'GET /github-apps': (_) => FakeCoolify.json([
    {'id': 1, 'uuid': 'g1', 'name': 'coolifyxxx', 'html_url': 'https://github.com'},
    {'id': 2, 'uuid': 'g2', 'name': 'Dormed GitHub', 'html_url': 'https://github.com'},
    {'id': 3, 'uuid': 'g3', 'name': 'coolify-newnew', 'organization': 'Dormed-medizinische-Geraete', 'html_url': 'https://github.com'},
  ]),
  'GET /github-apps/2/repositories': (_) => FakeCoolify.json({
    'repositories': [
      for (final name in ['dormed24', 'dormed24-admin-mcp', 'blog', 'coolify_mobile', 'infra', 'landing'])
        {'full_name': 'Gnidreve/$name', 'private': name != 'blog', 'default_branch': 'main', if (name == 'dormed24') 'description': 'Online shop for medical devices'},
    ],
  }),
  'GET /github-apps/*/repositories/*/*/branches': (_) => FakeCoolify.json({
    'branches': [
      {'name': 'main'},
      {'name': 'develop'},
    ],
  }),
  'GET /servers': (_) => FakeCoolify.json([
    {'uuid': 's1', 'name': 'localhost', 'description': 'This machine', 'ip': 'host.docker.internal'},
    {'uuid': 's2', 'name': 'hetzner-fsn1', 'description': 'Build server', 'ip': '10.0.0.2'},
  ]),
  },
  (_) => FakeCoolify.json([]),
);

/// The same instance, for a token that may not do everything.
final _lockedCoolify = FakeCoolify(
  const {},
  (request) async => http.Response.fromStream(
    await _coolify.httpClient.send(http.Request(request.method, request.url)..headers.addAll(request.headers)),
  ),
  true,
  null,
  const ['read'],
);

Future<void> _shoot(
  WidgetTester tester,
  String name,
  Widget Function() screen, {
  bool dark = true,
  Future<void> Function()? then,
  double width = 412,
  double height = 860,
  FakeCoolify? coolify,
}) async {
  tester.view.physicalSize = Size(width * 2, height * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  _keyListCalls = 0;
  await tester.pumpWidget(
    (coolify ?? _coolify).scope(
      ShadApp(
      debugShowCheckedModeBanner: false,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      home: Builder(
        builder: (context) {
          final bg = ShadTheme.of(context).colorScheme.background;
          return Theme(
            data: Theme.of(context).copyWith(scaffoldBackgroundColor: bg),
            child: screen(),
          );
        },
      ),
    ),
    ),
  );
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await tester.pump(const Duration(seconds: 1));
  if (then != null) {
    await then();
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(seconds: 1));
  }
  await expectLater(find.byType(ShadApp), matchesGoldenFile('goldens/$name.png'));
  // Let request timeouts and toasts run out before the test ends.
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 30));
}

Widget _gallery() => Scaffold(
  appBar: const AppPageHeader(),
  body: ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const CoolPageTitle(title: 'Resources', summary: '3 applications, 1 database'),
      const SizedBox(height: 20),
      CoolCard(
        title: 'Applications',
        description: 'Deployed from GitHub',
        actions: [
          ShadButton(
            size: ShadButtonSize.sm,
            onPressed: () {},
            leading: const Icon(LucideIcons.plus, size: 14),
            child: const Text('New'),
          ),
        ],
        flush: true,
        child: const Column(
          children: [
            CoolListRow(
              leading: CoolNavTile(icon: LucideIcons.globe),
              title: 'dormed24.de',
              subtitle: 'Gnidreve/dormed24 · main',
              trailing: CoolStatus(label: 'Running', tone: CoolTone.success),
            ),
            CoolListRow(
              leading: CoolNavTile(icon: LucideIcons.box),
              title: 'timing-lab',
              subtitle: 'Dockerfile',
              trailing: CoolStatus(label: 'Deploying', tone: CoolTone.progress),
            ),
            CoolListRow(
              leading: CoolNavTile(icon: LucideIcons.database),
              title: 'postgres-main',
              subtitle: 'PostgreSQL 16',
              trailing: CoolStatus(label: 'Exited', tone: CoolTone.error),
              showDivider: false,
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      CoolCard(
        title: 'General',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ShadInputFormField(label: Text('Name'), initialValue: 'dormed24.de'),
            const SizedBox(height: 12),
            ShadInputFormField(label: Text('Domains'), placeholder: Text('https://example.com')),
            const SizedBox(height: 16),
            Row(
              children: [
                ShadButton.outline(onPressed: () {}, child: const Text('Cancel')),
                const SizedBox(width: 8),
                ShadButton(onPressed: () {}, child: const Text('Save')),
                const Spacer(),
                ShadButton.destructive(onPressed: () {}, child: const Text('Stop')),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      const CoolCard(
        child: CoolEmptyState(
          icon: LucideIcons.serverOff,
          title: 'No servers yet',
          description: 'Add a server to deploy your first application.',
        ),
      ),
    ],
  ),
);

void main() {
  setUpAll(loadRealFonts);
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    });
    SharedPreferences.setMockInitialValues({});
    AppShellService.instance.instanceInfo = InstanceInfo(server: CoolifyServer(CoolifyVersion.parse('4.7.13')), teamName: 'Root Team');
  });

  testWidgets('gallery dark', (tester) => _shoot(tester, 'gallery_dark', _gallery));
  testWidgets('gallery light', (tester) => _shoot(tester, 'gallery_light', _gallery, dark: false));

  testWidgets('sidebar dark', (tester) async {
    await tester.runAsync(PreferencesService.instance.init);
    AppShellService.instance.instanceInfo = InstanceInfo(server: CoolifyServer(CoolifyVersion.parse('4.7.13')), teamName: 'Root Team');
    await _shoot(tester, 'sidebar_dark', () => const Scaffold(body: AppSidebarDrawer()));
  });

  testWidgets('sidebar integrations light', (tester) async {
    await tester.runAsync(PreferencesService.instance.init);
    AppShellService.instance.instanceInfo = InstanceInfo(server: CoolifyServer(CoolifyVersion.parse('4.7.13')), teamName: 'Root Team');
    await _shoot(tester, 'sidebar_integrations_light', () => const Scaffold(body: AppSidebarDrawer()), dark: false, then: () async {
      await tester.tap(find.text('Integrations'));
      await tester.pumpAndSettle();
    });
  });

  Widget page(Widget body, {List<Widget>? actions}) => Scaffold(
    appBar: AppPageHeader(actions: actions),
    body: body,
  );

  for (final dark in [true, false]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('dashboard $mode', (tester) async {
      await _shoot(tester, 'dashboard_$mode', () => page(const DashboardPage(), actions: const [TeamBadge()]), dark: dark);
    });
    testWidgets('dashboard loading $mode', (tester) async {
      final hold = Completer<void>();
      await _shoot(
        tester,
        'dashboard_loading_$mode',
        () => page(const DashboardPage(), actions: const [TeamBadge()]),
        dark: dark,
        coolify: FakeCoolify({
          'GET /deployments': (_) => FakeCoolify.json([
            {
              ..._deployment('d3', 'in_progress', const Duration(minutes: 3), 'Tune the scheduler'),
              'application_name': 'timing-lab',
            },
          ]),
          'GET /applications': (_) async {
            await hold.future;
            return FakeCoolify.json([]);
          },
        }),
      );
      hold.complete();
    });
    testWidgets('projects $mode', (tester) async {
      await _shoot(tester, 'projects_$mode', () => page(const ProjectsPage()), dark: dark);
    });
  }
  for (final dark in [true, false]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('newer server $mode', (tester) async {
      await tester.runAsync(PreferencesService.instance.init);
      AppShellService.instance.instanceInfo = InstanceInfo(server: CoolifyServer(CoolifyVersion.parse('4.9.0')));
      addTearDown(() => AppShellService.instance.instanceInfo = const InstanceInfo());
      await _shoot(tester, 'newer_server_$mode', () => page(const DashboardPage(), actions: const [TeamBadge()]), dark: dark);
    });
  }
  testWidgets('delete on an old server dark', (tester) async {
    await _shoot(tester, 'delete_old_server_dark', () => Scaffold(
      body: ApplicationConfigDangerZonePage(application: ApplicationDetails({'uuid': 'a1', 'name': 'web'}), onDeleted: () {}),
    ), coolify: FakeCoolify(const {}, null, true, '4.6.0'), then: () async {
      await tester.tap(find.byType(ShadButton));
      await tester.pumpAndSettle();
    });
  });
  for (final dark in [true, false]) {
    final mode = dark ? 'dark' : 'light';
    final shared = FakeCoolify({
      'GET /team/envs': (_) => FakeCoolify.json([
        {'id': 1, 'key': 'SENTRY_DSN', 'value': 'https://sentry.example.com/1', 'comment': 'Error reports'},
        {'id': 2, 'key': 'SMTP_PASSWORD', 'is_shown_once': true},
        {'id': 3, 'key': 'TZ', 'value': 'Europe/Berlin', 'is_literal': true},
      ]),
      'GET /tags': (_) => FakeCoolify.json([
        for (final name in ['customer-a', 'production', 'staging']) {'uuid': name, 'name': name},
      ]),
      'GET /applications': (_) => FakeCoolify.json([
        {'uuid': 'a1', 'name': 'web', 'status': 'running:healthy'},
        {'uuid': 'a2', 'name': 'api', 'status': 'exited'},
      ]),
      'GET /resources': (_) => FakeCoolify.json([
        {'uuid': 's1', 'name': 'plausible', 'type': 'service', 'status': 'running:healthy'},
      ]),
      'GET /services/*/tags': (_) => FakeCoolify.json([{'uuid': 'production', 'name': 'production'}]),
      ..._connections,
    });
    for (final (name, screen) in <(String, Widget Function())>[
      ('shared_variables', () => page(const SharedVariablesPage())),
      ('shared_team', () => const SharedVariablesEditorPage(title: 'Team variables', scope: VariableScope.team)),
      ('tags', () => page(const TagsPage())),
      ('destinations', () => page(const DestinationsPage())),
      ('registries', () => page(const RegistriesPage())),
      ('integrations', () => page(const IntegrationsPage())),
      ('sources', () => page(const SourcesPage())),
      ('team', () => page(const TeamPage())),
      ('tag', () => const TagPage(tag: ResourceTag({'uuid': 'production', 'name': 'production'}))),
      ('resource_tags', () => page(const SingleChildScrollView(padding: EdgeInsets.all(16), child: ResourceTagsSection(owner: (kind: OwnerKind.service, uuid: 's1'))))),
    ]) {
      testWidgets('group $name $mode', (tester) async {
        // Some pages load a second time, per server.
        await _shoot(tester, '${name}_$mode', screen, dark: dark, coolify: shared, then: () => _loadMore(tester));
      });
    }
    for (final add in [false, true]) {
      testWidgets('group env_dialog add=$add $mode', (tester) async {
        await _shoot(
          tester,
          'env_dialog_${add ? 'add' : 'edit'}_$mode',
          () => _SectionPage(title: 'Environment Variables', parentCrumbs: const ['shop'], child: EnvironmentVariablesSection(owner: (kind: OwnerKind.application, uuid: 'env1'))),
          dark: dark,
          coolify: FakeCoolify({
            'GET /applications/env1/envs': (_) => FakeCoolify.json([
              {'uuid': 'e1', 'key': 'DATABASE_URL', 'value': 'postgres://example', 'is_buildtime': true, 'is_runtime': true, 'comment': 'Shared with the worker'},
            ]),
          }),
          then: () async {
            await tester.tap(add ? find.byKey(const Key('env-add')) : find.text('DATABASE_URL'));
            await tester.pumpAndSettle();
          },
        );
      });
    }
    for (final keyboard in [false, true]) {
      testWidgets('group tag_dialog keyboard=$keyboard $mode', (tester) async {
        await _shoot(tester, 'tag_dialog_${keyboard ? 'keyboard_' : ''}$mode', () => page(const TagsPage()), dark: dark, coolify: shared, then: () async {
          await tester.tap(find.text('New tag'));
          await tester.pumpAndSettle();
          if (keyboard) {
            // Physical pixels: 300 logical ones, as a phone's keyboard.
            tester.view.viewInsets = const FakeViewPadding(bottom: 600);
            await tester.pumpAndSettle();
          }
        });
      });
    }
    for (final (name, screen, tap) in <(String, Widget Function(), String)>[
      ('destination_new', () => const DestinationsPage(), 'New destination'),
      ('registry_edit', () => const RegistriesPage(), 'ghcr.io'),
      ('integration_edit', () => const IntegrationsPage(), 'Cloudflare'),
      ('source_edit', () => const SourcesPage(), 'acme-github'),
    ]) {
      testWidgets('group ${name}_dialog $mode', (tester) async {
        await _shoot(tester, '${name}_dialog_$mode', () => page(screen()), dark: dark, coolify: shared, then: () async {
          await _loadMore(tester);
          await tester.tap(find.text(tap));
          await tester.pumpAndSettle();
        });
      });
    }
    testWidgets('group shared_dialog $mode', (tester) async {
      await _shoot(
        tester,
        'shared_dialog_$mode',
        () => const SharedVariablesEditorPage(title: 'Team variables', scope: VariableScope.team),
        dark: dark,
        coolify: shared,
        then: () async {
          await tester.tap(find.text('SENTRY_DSN'));
          await tester.pumpAndSettle();
        },
      );
    });
  }
  testWidgets('storages dark', (tester) async {
    await _shoot(tester, 'storages_dark', () => page(const BackupStoragesPage()));
  });
  testWidgets('storage new dark', (tester) async {
    await _shoot(tester, 'storage_new_dark', () => const BackupStoragePage());
  });
  testWidgets('storage s3 dark', (tester) async {
    await _shoot(tester, 'storage_s3_dark', () => BackupStoragePage(storage: BackupStorage(_backupStorages.first)));
  });
  testWidgets('storage sftp dark', (tester) async {
    await _shoot(tester, 'storage_sftp_dark', () => BackupStoragePage(storage: BackupStorage(_backupStorages.last)));
  });
  testWidgets('servers dark', (tester) async {
    await _shoot(tester, 'servers_dark', () => page(const ServersPage()));
  });
  testWidgets('notifications dark', (tester) async {
    await _shoot(tester, 'notifications_dark', () => page(const NotificationsPage()));
  });
  testWidgets('settings dark', (tester) async {
    await _shoot(tester, 'settings_dark', () => page(const SettingsPage()));
  });

  testWidgets('settings light', (tester) async {
    await _shoot(tester, 'settings_light', () => page(const SettingsPage()), dark: false);
  });

  testWidgets('app settings light', (tester) async {
    await tester.runAsync(PreferencesService.instance.init);
    await _shoot(tester, 'app_settings_light', () => page(AppSettingsPage(onThemeModeChanged: (_) {}, onLogout: () async {})), dark: false, height: 1250);
  });
  testWidgets('login dark', (tester) async {
    dotenv.testLoad(fileInput: '');
    await _shoot(tester, 'login_dark', () => LoginPage(onLoginSuccess: () {}));
  });

  testWidgets('application dark', (tester) async {
    await _shoot(
        tester,
        'application_dark',
        () => const ApplicationDetailsPage(
          applicationUuid: 'a1',
          fallbackTitle: 'dormed24.de',
          parentCrumbs: ['Projects', 'dormed24', 'production'],
        ),
      );
  });

  for (final dark in [true, false]) {
    testWidgets('application actions ${dark ? 'dark' : 'light'}', (tester) async {
      await _shoot(
          tester,
          'application_actions_${dark ? 'dark' : 'light'}',
          () => const ApplicationDetailsPage(
            applicationUuid: 'a1',
            fallbackTitle: 'dormed24.de',
            parentCrumbs: ['Projects', 'dormed24', 'production'],
          ),
          dark: dark,
          then: () => tester.tap(find.byTooltip('Open actions')),
        );
    });
  }

  for (final dark in [true, false]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('application domains field $mode', (tester) async {
      await _shoot(
          tester,
          'application_domains_field_$mode',
          () => const ApplicationDetailsPage(
            applicationUuid: 'a1',
            fallbackTitle: 'dormed24.de',
            parentCrumbs: ['Projects', 'dormed24', 'production'],
          ),
          dark: dark,
          then: () async {
            await tester.tap(find.text('General').first);
            await tester.pumpAndSettle();
            await tester.tap(find.text('Domains').last);
            await tester.pumpAndSettle();
            await tester.pumpAndSettle();
          },
        );
    });
    testWidgets('application domains dialog $mode', (tester) async {
      await _shoot(
          tester,
          'application_domains_dialog_$mode',
          () => const ApplicationDetailsPage(
            applicationUuid: 'a1',
            fallbackTitle: 'dormed24.de',
            parentCrumbs: ['Projects', 'dormed24', 'production'],
          ),
          dark: dark,
          then: () async {
            await tester.tap(find.text('General').first);
            await tester.pumpAndSettle();
            await tester.tap(find.text('Domains').last);
            await tester.pumpAndSettle();
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('domains-field')));
            await tester.pumpAndSettle();
            await tester.enterText(find.byKey(const Key('domain-input')), 'ftp://shop.example.com');
            await tester.tap(find.byKey(const Key('domain-add')));
            await tester.pumpAndSettle();
          },
        );
    });
  }
  for (final section in ['Advanced', 'Healthcheck', 'Resource Limits']) {
    testWidgets('application $section', (tester) async {
      await _shoot(
          tester,
          'application_${section.toLowerCase().replaceAll(' ', '_')}_dark',
          () => const ApplicationDetailsPage(applicationUuid: 'a1', fallbackTitle: 'dormed24.de'),
          then: () async {
            await tester.tap(find.text('General').first);
            await tester.pumpAndSettle();
            await tester.tap(find.text(section).last);
            await tester.pumpAndSettle();
          },
        );
    });
  }

  testWidgets('application domains empty dark', (tester) async {
    await _shoot(
        tester,
        'application_domains_empty_dark',
        () => const Scaffold(body: DomainsEditorDialog(domains: [])),
      );
  });

  for (final (pack, extra) in <(String, Map<String, dynamic>)>[
    ('railpack', {'install_command': 'npm ci', 'build_command': 'npm run build', 'start_command': 'npm start'}),
    ('static', {'publish_directory': '/dist', 'custom_nginx_configuration': 'server {\n    location / {\n        root /usr/share/nginx/html;\n    }\n}'}),
    ('dockerfile', {'dockerfile': 'FROM nginx\nEXPOSE 80\n'}),
    ('dockerimage', {'docker_registry_image_name': 'nginx', 'docker_registry_image_tag': '1.27'}),
    ('dockercompose', {'docker_compose_location': '/docker-compose.yaml', 'docker_compose_raw': 'services:\n  web:\n    build: .\n  api:\n    build: ./api\n  db:\n    image: postgres:17\n', 'docker_compose_domains': '{"web":{"domain":"https://shop.example.com"}}'}),
  ]) {
    testWidgets('config $pack dark', (tester) async {
      await _shoot(
          tester,
          'config_${pack}_dark',
          () => Scaffold(
            body: ApplicationConfigSectionEditor(
                groups: ApplicationConfigSchema.generalGroups,
                application: ApplicationDetails({
                  'uuid': 'a1',
                  'name': 'shop',
                  'build_pack': pack,
                  'fqdn': pack == 'dockercompose' ? null : 'https://shop.example.com',
                  'ports_exposes': '80',
                  'base_directory': '/',
                  ...extra,
                }),
              ),
          ),
          height: 1900,
        );
    });
  }

  for (final (name, open) in [('list', null), ('edit', 'DATABASE_URL'), ('add', '')]) {
    testWidgets('environment variables $name', (tester) async {
      await _shoot(
          tester,
          'env_${name}_dark',
          () => _SectionPage(title: 'Environment Variables', parentCrumbs: const ['shop'], child: EnvironmentVariablesSection(owner: (kind: OwnerKind.application, uuid: 'env1'))),
          coolify: FakeCoolify({
            'GET /applications/env1/envs': (_) => FakeCoolify.json([
              {'uuid': 'e0', 'key': 'SERVICE_URL_WEB', 'value': 'https://shop.example.com'},
              {'uuid': 'e1', 'key': 'DATABASE_URL', 'value': 'postgres://example', 'is_buildtime': true, 'is_runtime': true, 'comment': 'Shared with the worker'},
              {'uuid': 'e2', 'key': 'API_TOKEN', 'is_shown_once': true, 'is_runtime': true},
              {'uuid': 'e3', 'key': 'SMTP_HOST', 'value': '', 'is_really_required': true, 'is_runtime': true},
              {'uuid': 'e4', 'key': 'NODE_ENV', 'value': 'production', 'is_buildtime': true, 'is_literal': true},
            ]),
          }),
          then: open == null
              ? null
              : () => tester.tap(open.isEmpty ? find.byKey(const Key('env-add')) : find.text(open)),
        );
    });
  }
  for (final (name, open) in [('list', null), ('file', '/etc/nginx/nginx.conf'), ('add', '')]) {
    testWidgets('storage $name', (tester) async {
      await _shoot(
          tester,
          'storage_${name}_dark',
          () => const _SectionPage(
                title: 'Persistent Storage',
                parentCrumbs: ['shop'],
                child: StoragesSection(owner: (kind: OwnerKind.application, uuid: 'st1'), hasPreviews: true),
              ),
          coolify: FakeCoolify({
            'GET /applications/st1/storages': (_) => FakeCoolify.json({
              'persistent_storages': [
                {'uuid': 'v1', 'name': 'st1-uploads', 'mount_path': '/app/uploads'},
              ],
              'file_storages': [
                {'uuid': 'f1', 'fs_path': '/data/coolify/applications/st1/nginx.conf', 'mount_path': '/etc/nginx/nginx.conf', 'content': 'server {\n  listen 80;\n  root /app/public;\n}', 'is_preview_suffix_enabled': true},
                {'uuid': 'f2', 'fs_path': '/srv/shared', 'mount_path': '/app/shared', 'is_directory': true},
              ],
            }),
          }),
          then: open == null
              ? null
              : () => tester.tap(open.isEmpty ? find.byKey(const Key('storage-add')) : find.text(open)),
        );
    });
  }
  for (final (name, open) in [('list', false), ('page', true)]) {
    testWidgets('scheduled tasks $name', (tester) async {
      String ago(int minutes) => DateTime.now().toUtc().subtract(Duration(minutes: minutes, seconds: 5)).toIso8601String();
      final tasks = [
        {'uuid': 't1', 'name': 'Queue cleanup', 'command': 'php artisan queue:prune-failed', 'frequency': 'hourly', 'container': 'web', 'timeout': 300, 'use_shell': true, 'enabled': true},
        {'uuid': 't2', 'name': 'Report', 'command': 'x', 'frequency': '0 6 * * 1', 'enabled': false},
        {'uuid': 't3', 'name': 'Sync', 'command': 'x', 'frequency': '*/5 * * * *', 'enabled': false, 'disabled_reason': 'Disabled automatically.'},
      ];
      await _shoot(
          tester,
          'tasks_${name}_dark',
          () => open
              ? ScheduledTaskPage(owner: (kind: OwnerKind.application, uuid: 'st1'), task: CronTask(tasks.first), containers: const ['web', 'worker'], parentCrumbs: const ['shop'])
              : const _SectionPage(
                  title: 'Scheduled Tasks',
                  parentCrumbs: ['shop'],
                  child: ScheduledTasksSection(owner: (kind: OwnerKind.application, uuid: 'st1')),
                ),
          height: open ? 1250 : 860,
          coolify: FakeCoolify({
            'GET /applications/st1/scheduled-tasks': (_) => FakeCoolify.json(tasks),
            'GET /applications/st1/scheduled-tasks/*/executions': (_) => FakeCoolify.json([
              {'uuid': 'r1', 'status': 'success', 'duration': 1.84, 'created_at': ago(12)},
              {'uuid': 'r2', 'status': 'failed', 'duration': 0.31, 'created_at': ago(72)},
            ]),
          }),
        );
    });
  }

  for (final name in ['list', 'page', 'add']) {
    testWidgets('backups $name', (tester) async {
      String ago(int hours) => DateTime.now().toUtc().subtract(Duration(hours: hours, seconds: 5)).toIso8601String();
      Map<String, Object?> run(String id, int hours, String status, int size, bool? uploaded) => {'uuid': id, 'status': status, 'database_name': 'shop', 'filename': '/data/coolify/backups/$id.dmp', 'size': size, 's3_uploaded': uploaded, 'created_at': ago(hours), 'finished_at': ago(hours)};
      final schedules = [
        {
          'uuid': 'b1', 'enabled': true, 'frequency': 'daily', 'save_s3': true, 'disable_local_backup': false, 'dump_all': false, 'databases_to_backup': 'shop,analytics', 'timeout': 3600, 'missing_backup_notification_days': 2,
          'database_backup_retention_amount_locally': 7, 'database_backup_retention_days_locally': 0, 'database_backup_retention_max_storage_locally': '0.0000000',
          'database_backup_retention_amount_s3': 30, 'database_backup_retention_days_s3': 0, 'database_backup_retention_max_storage_s3': '2.5000000',
          's3_storage_uuids': ['s1'],
          'executions': [run('r1', 3, 'success', 48234496, true), run('r2', 27, 'success', 47185920, false), run('r3', 51, 'failed', 0, null)],
        },
        {'uuid': 'b2', 'enabled': false, 'frequency': '0 */6 * * *', 'save_s3': false, 'executions': <Object?>[]},
      ];
      await _shoot(
          tester,
          'backups_${name}_dark',
          () => name == 'page'
              ? BackupSchedulePage(databaseUuid: 'd1', type: DatabaseServiceType.postgresql, isRunning: true, schedule: BackupSchedule(schedules.first), parentCrumbs: const ['shop-db'])
              : const _SectionPage(
                  title: 'Backups',
                  parentCrumbs: ['shop-db'],
                  child: BackupSchedulesSection(databaseUuid: 'd1', type: DatabaseServiceType.postgresql, isRunning: true),
                ),
          height: name == 'page' ? 2300 : 860,
          coolify: FakeCoolify({
            'GET /databases/d1/backups': (_) => FakeCoolify.json(schedules),
            'GET /s3-storages': (_) => FakeCoolify.json([
              {'uuid': 's1', 'name': 'Hetzner Object Storage', 'type': 's3', 'is_usable': true},
              {'uuid': 's2', 'name': 'NAS', 'type': 'sftp', 'is_usable': true},
            ]),
          }),
          then: name == 'add' ? () => tester.tap(find.byKey(const Key('schedule-add'))) : null,
        );
    });
  }

  testWidgets('domain conflict dark', (tester) async {
    await _shoot(
        tester,
        'domain_conflict_dark',
        () => Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => confirmDomainConflicts(context, const [
                (domain: 'https://shop.example.com', usedBy: 'shop (application: web)'),
                (domain: 'https://www.example.com', usedBy: 'Coolify Instance (instance)'),
              ]),
              child: const Text('open'),
            ),
          ),
        ),
        then: () => tester.tap(find.text('open')),
      );
  });

  for (final (brightness, width) in [('dark', 412), ('light', 412), ('narrow', 320)]) {
    testWidgets('unsaved bar $brightness', (tester) async {
      await _shoot(
        tester,
        'save_bar_$brightness',
        () => Scaffold(
          body: ApplicationConfigSectionEditor(
            groups: ApplicationConfigSchema.generalGroups,
            application: ApplicationDetails({'uuid': 'a1', 'name': 'shop', 'build_pack': 'railpack', 'ports_exposes': '3000', 'base_directory': '/'}),
          ),
        ),
        width: width.toDouble(),
        dark: brightness != 'light',
        then: () async {
          await tester.enterText(find.byType(EditableText).first, 'shop-v2');
          await tester.pump();
        },
      );
    });
  }

  testWidgets('config switch warning dark', (tester) async {
    await _shoot(
        tester,
        'config_switch_warning_dark',
        () => Scaffold(
          body: ApplicationConfigSectionEditor(
                groups: ApplicationConfigSchema.generalGroups,
              application: ApplicationDetails({'uuid': 'a1', 'name': 'shop', 'build_pack': 'dockercompose', 'docker_compose_raw': 'services:\n  web:\n    build: .\n'}),
            ),
        ),
        then: () async {
          await tester.tap(find.text('Docker Compose'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Railpack').last);
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Save changes'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Save changes'));
        },
      );
  });

  testWidgets('application deployments dark', (tester) async {
    await _shoot(
        tester,
        'application_deployments_dark',
        () => const ApplicationDetailsPage(
          applicationUuid: 'a1',
          fallbackTitle: 'dormed24.de',
          parentCrumbs: ['Projects', 'dormed24', 'production'],
        ),
        then: () => tester.tap(find.text('Deployments')),
      );
  });

  testWidgets('server editor dark', (tester) async {
    await _shoot(tester, 'server_editor_dark', () => const ServerEditorPage(uuid: 's1'));
  });
  testWidgets('server editor narrow', (tester) async {
    await _shoot(tester, 'server_editor_narrow', () => const ServerEditorPage(uuid: 's1'), width: 360);
  });
  testWidgets('server keys dark', (tester) async {
    await _shoot(
        tester,
        'server_keys_dark',
        () => const ServerEditorPage(uuid: 's1'),
        then: () async {
          await _showKeyCard(tester);
          await tester.tap(find.text('Change'));
        },
      );
  });
  testWidgets('server page dark', (tester) async {
    await _shoot(
        tester,
        'server_page_dark',
        () => const ServerEditorPage(uuid: 's1'),
        then: () => _showKeyCard(tester),
      );
  });
  testWidgets('server toc dark', (tester) async {
    await _shoot(
        tester,
        'server_toc_dark',
        () => const ServerEditorPage(uuid: 's1'),
        then: () async {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(CoolTocScrollView.barKey));
        },
      );
  });
  testWidgets('server actions dark', (tester) async {
    await _shoot(
        tester,
        'server_actions_dark',
        () => const ServerEditorPage(uuid: 's1'),
        then: () async {
          await tester.tap(find.byKey(CoolTocScrollView.barKey));
          await tester.pumpAndSettle();
          await tester.tap(find.descendant(of: find.byType(CoolTocScrollView), matching: find.text('Terminal access')).last);
          await tester.pumpAndSettle();
        },
      );
  });
  // The picker's key list never answers: the dialog's loading state.
  testWidgets('server keys loading dark', (tester) async {
    _keysHold = Completer<void>();
    _keyListCalls = 0;
    addTearDown(() => _keysHold = null);
    await _shoot(
        tester,
        'server_keys_loading_dark',
        () => const ServerEditorPage(uuid: 's1'),
        then: () async {
          await _showKeyCard(tester);
          await tester.tap(find.text('Change'));
        },
      );
  });

  testWidgets('database dark', (tester) async {
    await _shoot(
        tester,
        'database_dark',
        () => const DatabaseFormPage(
          serviceType: DatabaseServiceType.postgresql,
          databaseUuid: 'db1',
          parentCrumbs: ['Projects', 'dormed24', 'production'],
        ),
      );
  });

  testWidgets('service dark', (tester) async {
    await _shoot(
        tester,
        'service_dark',
        () => const ServicePage(
          serviceUuid: 'sv1',
          fallbackTitle: 'Service',
          parentCrumbs: ['Projects', 'dormed24', 'production'],
        ),
      );
  });

  for (final dark in [true, false]) {
    testWidgets('unsaved changes ${dark ? 'dark' : 'light'}', (tester) async {
      await _shoot(
          tester,
          'unsaved_${dark ? 'dark' : 'light'}',
          () => const ServicePage(serviceUuid: 'sv1', fallbackTitle: 'Service'),
          dark: dark,
          then: () async {
            await tester.enterText(find.byType(EditableText).first, 'shop');
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('brand-home')));
            await tester.pumpAndSettle();
            expect(find.text('Discard changes?'), findsOneWidget);
          },
        );
    });
  }

  for (final name in ['logs', 'domains', 'light']) {
    testWidgets('service $name', (tester) async {
      await _shoot(
          tester,
          'service_$name',
          () => const ServicePage(serviceUuid: 'sv1', fallbackTitle: 'Service'),
          dark: name != 'light',
          then: () async {
            if (name == 'logs') await tester.tap(find.text('Logs'));
            if (name == 'domains') {
              await tester.tap(find.byKey(const Key('service-section')));
              await tester.pumpAndSettle();
              await tester.tap(find.text('Domains').last);
            }
            await tester.pumpAndSettle();
          },
        );
    });
  }

  testWidgets('database logs dark', (tester) async {
    await _shoot(
        tester,
        'database_logs_dark',
        () => const DatabaseFormPage(serviceType: DatabaseServiceType.postgresql, databaseUuid: 'db1'),
        then: () async {
          await tester.tap(find.text('Logs'));
          await tester.pumpAndSettle();
          expect(find.text('Runtime logs'), findsOneWidget);
        },
      );
  });

  for (final dark in [true, false]) {
    final mode = dark ? 'dark' : 'light';
    const application = ApplicationDetailsPage(
      applicationUuid: 'a1',
      fallbackTitle: 'dormed24.de',
      parentCrumbs: ['Projects', 'dormed24', 'production'],
    );
    final locked = <String, (Widget Function(), Future<void> Function(WidgetTester)?)>{
      'actions': (() => application, (t) => t.tap(find.byTooltip('Open actions'))),
      'dialog': (() => Scaffold(body: SafeArea(child: ApplicationConfigDangerZonePage(application: ApplicationDetails({'uuid': 'a1', 'name': 'dormed24.de'}), onDeleted: () {}))), null),
      'logs': (() => application, (t) => t.tap(find.text('Logs'))),
      'server': (() => const ServerEditorPage(uuid: 's1'), null),
      'projects': (() => page(const ProjectsPage()), null),
      'deployment': (() => const ApplicationDeploymentDetailsPage(deploymentUuid: 'd1'), null),
      'why': (() => page(const ProjectsPage()), (t) => t.tap(find.text('New project'), warnIfMissed: false)),
      'settings': (() => page(AppSettingsPage(onThemeModeChanged: (_) {}, onLogout: () async {})), null),
      'login': (() => TokenPermissionsPage(onStart: () {}), null),
      'token': (() => page(AppSettingsPage(onThemeModeChanged: (_) {}, onLogout: () async {})), (t) => t.tap(find.text('API token'))),
    };
    for (final MapEntry(key: name, value: (screen, then)) in locked.entries) {
      testWidgets('locked $name $mode', (tester) async {
        await tester.runAsync(PreferencesService.instance.init);
        await _shoot(
          tester,
          'locked_${name}_$mode',
          screen,
          dark: dark,
          height: name == 'settings' || name == 'token' ? 1240 : 860,
          coolify: _lockedCoolify,
          then: then == null ? null : () => then(tester),
        );
      });
    }
  }

  testWidgets('keys dark', (tester) async {
    await _shoot(tester, 'keys_dark', () => page(const KeysTokensPage()));
  });

  for (final dark in [true, false]) {
    testWidgets('add resource ${dark ? 'dark' : 'light'}', (tester) async {
      await _shoot(
        tester,
        'add_resource_${dark ? 'dark' : 'light'}',
        () => CreateEnvironmentResourcePage(
          projectUuid: 'p1',
          projectName: 'dormed24',
          environment: Environment(uuid: 'e1', name: 'production'),
        ),
        dark: dark,
      );
    });
  }

  Future<void> step(WidgetTester tester, String text) async {
    // Not the brand in the bar, which reads like a destination.
    await tester.tap(find.descendant(of: find.byType(ListView), matching: find.text(text)));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('project dark', (tester) async {
    await _shoot(tester, 'project_dark', () => page(const ProjectsPage()), then: () => step(tester, 'dormed24'));
  });
  testWidgets('environment dark', (tester) async {
    await _shoot(
      tester,
      'environment_dark',
      () => ProjectEnvironmentResourcesPage(
        projectName: 'dormed24',
        projectUuid: 'p1',
        environment: Environment(id: 1, uuid: 'e1', name: 'production'),
      ),
    );
  });
  testWidgets('key dark', (tester) async {
    await _shoot(tester, 'key_dark', () => const PrivateKeyEditorPage());
  });
  for (final channel in [NotificationChannel.discord, NotificationChannel.fcm]) {
    testWidgets('channel ${channel.name} dark', (tester) async {
      await _shoot(
        tester,
        'channel_${channel.name}_dark',
        () => NotificationChannelPage(channel: channel),
        height: channel == NotificationChannel.fcm ? 1400 : 860,
        coolify: FakeCoolify({
          'GET /notifications/*': (_) => FakeCoolify.json({
            'id': 1,
            '${channel.name}_enabled': true,
            'deployment_failure_${channel.name}_notifications': true,
          }),
        }),
      );
    });
  }

  Widget wizard() => ResourceCreateWizard(
    applicationType: ApplicationCreateType.privateGithubApp,
    projectUuid: 'p1',
    projectName: 'dormed24',
    environment: Environment(uuid: 'e1', name: 'production'),
  );

  for (final dark in [true, false]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('wizard server $mode', (tester) async {
      await _shoot(tester, 'wizard_server_$mode', wizard, dark: dark);
    });
    testWidgets('wizard destination $mode', (tester) async {
      await _shoot(tester, 'wizard_destination_$mode', wizard, dark: dark,
            then: () => step(tester, 'localhost'));
    });
    testWidgets('wizard github app $mode', (tester) async {
      await _shoot(tester, 'wizard_github_app_$mode', wizard, dark: dark,
            then: () async {
              await step(tester, 'localhost');
              await step(tester, 'Coolify');
            });
    });
    testWidgets('wizard repository $mode', (tester) async {
      await _shoot(tester, 'wizard_repository_$mode', wizard, dark: dark,
            then: () async {
              await step(tester, 'localhost');
              await step(tester, 'Coolify');
              await step(tester, 'Dormed GitHub');
            });
    });
  }

  testWidgets('deployment sheet dark', (tester) async {
    await _shoot(
        tester,
        'deployment_sheet_dark',
        () => const ApplicationDeploymentDetailsPage(
          deploymentUuid: 'd1',
          parentCrumbs: ['Dashboard', 'Deployment'],
        ),
        then: () async {
          await tester.scrollUntilVisible(find.text('Open'), 300, scrollable: find.byType(Scrollable).first);
          await tester.tap(find.text('Open'));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Show debug lines'));
          await tester.pump();
        },
      );
  });

  testWidgets('deployment sheet live dark', (tester) async {
    await _shoot(
        tester,
        'deployment_sheet_live_dark',
        () => const ApplicationDeploymentDetailsPage(deploymentUuid: 'd1'),
        coolify: FakeCoolify({
          'GET /deployments/d1': (_) => FakeCoolify.json({
            'deployment_uuid': 'd1',
            'application_name': 'dormed24.de',
            'status': 'in_progress',
            'commit_message': 'Tune the scheduler',
            'logs': jsonEncode([
              for (var i = 1; i <= 70; i++)
                {
                  'command': null,
                  'output': '#12 [build $i/70] COPY module-$i ./module-$i',
                  'type': 'stdout',
                  'timestamp': '2026-12-20T10:27:${(i % 60).toString().padLeft(2, '0')}Z',
                  'hidden': i == 3,
                  'batch': 1,
                  'order': i,
                },
            ]),
          }),
        }),
        then: () async {
          await tester.scrollUntilVisible(find.text('Open'), 300, scrollable: find.byType(Scrollable).first);
          await tester.tap(find.text('Open'));
          // The status dot below pulses, so it never settles.
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
        },
      );
  });

  testWidgets('wizard database image dark', (tester) async {
    await _shoot(
        tester,
        'wizard_database_image_dark',
        () => ResourceCreateWizard(
          databaseType: DatabaseServiceType.postgresql,
          projectUuid: 'p1',
          projectName: 'dormed24',
          environment: Environment(uuid: 'e1', name: 'production'),
        ),
        then: () async {
          await step(tester, 'localhost');
          await step(tester, 'Coolify');
        },
      );
  });

  for (final type in ApplicationCreateType.values) {
    testWidgets('create ${type.name} dark', (tester) async {
      final github = type == ApplicationCreateType.privateGithubApp;
      await _shoot(
        tester,
        'create_${type.name}_dark',
        () => ApplicationCreatePage(
          type: type,
          projectUuid: 'p1',
          projectName: 'dormed24',
          environment: Environment(uuid: 'e1', name: 'production'),
          placement: const ResourcePlacement(
            serverUuid: 's1',
            serverName: 'localhost',
            destinationUuid: 'd1',
            destinationName: 'Coolify',
            network: 'coolify',
          ),
          source: github
              ? const ApplicationSource(
                  githubAppUuid: 'g1',
                  githubAppId: 1,
                  githubAppName: 'Dormed GitHub',
                  repository: 'Gnidreve/dormed24',
                  defaultBranch: 'main',
                )
              : const ApplicationSource(),
        ),
      );
    });
  }
  for (final dark in [true, false]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('application delete $mode', (tester) async {
      await _shoot(
        tester,
        'application_delete_$mode',
        () => Scaffold(
          body: SafeArea(
            child: ApplicationConfigDangerZonePage(
              application: ApplicationDetails({'uuid': 'a1', 'name': 'dormed24.de'}),
              onDeleted: () {},
            ),
          ),
        ),
        dark: dark,
        then: () => tester.tap(find.byType(ShadButton)),
      );
    });
  }
  testWidgets('create project dark', (tester) async {
    await _shoot(tester, 'create_project_dark', () => const CreateProjectPage());
  });

  FakeCoolify composeApp({bool answers = true}) => FakeCoolify({
    'GET /applications/a1': (_) => FakeCoolify.json({
      'uuid': 'a1',
      'name': 'timing-lab',
      'status': 'running:healthy',
      'fqdn': 'https://timing.example.com',
      'git_repository': 'Gnidreve/timing-lab',
      'git_branch': 'main',
      'build_pack': 'dockercompose',
      'docker_compose_raw': 'services:\n  web:\n    build: .\n  worker:\n    build: .\n  scheduler:\n    build: .\n  redis:\n    image: redis:7\n',
      'settings': {},
    }),
    'GET /applications/a1/logs': (_) => !answers ? Completer<http.Response>().future : FakeCoolify.json({
      'logs': [
        for (var i = 0; i < 60; i++)
          '2026-12-18T21:${(10 + i ~/ 20).toString().padLeft(2, '0')}:${(i * 3 % 60).toString().padLeft(2, '0')}.000000001Z ${switch (i % 9) {
            4 => '[warn] job queue is 80 % full',
            7 => 'ERROR could not reach redis, retrying',
            2 => 'level=debug msg="heartbeat"',
            _ => 'Processed job $i in ${12 + i % 7}ms',
          }}',
      ].join('\n'),
    }),
  });

  for (final (name, dark, open, answers) in [
    ('application_logs_dark', true, false, true),
    ('application_logs_light', false, false, true),
    ('runtime_sheet_dark', true, true, true),
    ('runtime_sheet_light', false, true, true),
    ('runtime_sheet_loading_dark', true, true, false),
  ]) {
    testWidgets(name.replaceAll('_', ' '), (tester) async {
      await _shoot(
          tester,
          name,
          () => const ApplicationDetailsPage(
            applicationUuid: 'a1',
            fallbackTitle: 'timing-lab',
            parentCrumbs: ['Projects', 'timing-lab', 'production'],
          ),
          dark: dark,
          coolify: composeApp(answers: answers),
          then: () async {
            await tester.tap(find.text('Logs'));
            await tester.pump(const Duration(seconds: 1));
            if (!open) return;
            await tester.tap(find.text('worker'));
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
          },
        );
    });
  }

  for (final dark in [true, false]) {
    testWidgets('deployment ${dark ? 'dark' : 'light'}', (tester) async {
      await _shoot(
          tester,
          'deployment_${dark ? 'dark' : 'light'}',
          () => const ApplicationDeploymentDetailsPage(
            deploymentUuid: 'd1',
            parentCrumbs: ['Dashboard', 'Deployment'],
          ),
          dark: dark,
        );
    });
  }

  // Before the details answer: list data in the header, skeletons in the values.
  for (final (dark, pulled) in [(true, false), (false, false), (false, true)]) {
    final mode = '${dark ? 'dark' : 'light'}${pulled ? '_pulled' : ''}';
    testWidgets('deployment log $mode', (tester) async {
      final logs = jsonEncode([
        for (var i = 0; i < 40; i++)
          {
            'command': i % 5 == 3 ? 'docker exec abc123 bash -c "npm run build"' : null,
            'output': i % 5 == 3 ? '' : 'Step $i: building the image of the shop for the server, please wait.',
            'type': 'stdout',
            'timestamp': '2026-12-20T10:29:06.289970Z',
            'hidden': i % 5 == 3,
            'order': i,
          },
      ]);
      // Android's three buttons lie over the app.
      tester.view.padding = const FakeViewPadding(top: 72, bottom: 96);
      tester.view.viewPadding = const FakeViewPadding(top: 72, bottom: 96);
      await _shoot(
        tester,
        'deployment_log_$mode',
        () => Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDeploymentLogSheet(
                context,
                initial: (logs: logs, running: false),
                refresh: () async => (logs: logs, running: false),
                onError: (_) {},
              ),
              child: const Text('open'),
            ),
          ),
        ),
        dark: dark,
        then: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();
          if (!pulled) return;
          final finger = await tester.startGesture(const Offset(200, 200));
          await finger.moveBy(const Offset(0, 30));
          await finger.moveBy(const Offset(0, 180));
          await tester.pump();
        },
      );
    });
  }

  // Every colour of both kinds of log.
  for (final mode in ['dark', 'light']) {
    for (final kind in ['deployment', 'runtime']) {
      testWidgets('log colours $kind $mode', (tester) async {
        final logs = jsonEncode([
          for (final (i, (text, type, hidden)) in [
            ('Starting deployment of shop to localhost.', 'stdout', false),
            ('Building docker image started.', 'stdout', false),
            ('#8 [builder 4/9] RUN npm ci --no-audit', 'stderr', true),
            ('#8 12.41 added 1284 packages in 12s', 'stderr', true),
            ('#9 [builder 5/9] COPY . /app', 'stderr', true),
            ('Error: could not reach the registry, retrying', 'stderr', false),
            ('New container started.', 'stdout', false),
          ].indexed)
            {
              'command': text.startsWith('#8 [') ? 'docker build --progress plain -t shop .' : null,
              'output': text,
              'type': type,
              'timestamp': '2026-12-20T10:29:06Z',
              'hidden': hidden,
              'order': i,
            },
        ]);
        await _shoot(
          tester,
          'log_colours_${kind}_$mode',
          () => Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => kind == 'deployment'
                    ? showDeploymentLogSheet(
                        context,
                        initial: (logs: logs, running: false),
                        refresh: () async => (logs: logs, running: false),
                        onError: (_) {},
                      )
                    : showLogSheet(
                        context,
                        (_) => RuntimeLogSheet(
                          title: 'shop',
                          load: (_) async => [
                            'INFO server listening on :3000',
                            'GET /api/products 200 12ms',
                            'WARN cache is almost full',
                            'ERROR could not reach redis',
                            'DEBUG retry in 2s',
                          ].map((line) => '2026-12-20T10:29:06.000000000Z $line').join('\n'),
                        ),
                      ),
                child: const Text('open'),
              ),
            ),
          ),
          dark: mode == 'dark',
          then: () async {
            await tester.tap(find.text('open'));
            await tester.pumpAndSettle();
            if (kind == 'deployment') await tester.tap(find.byIcon(LucideIcons.bug));
            await tester.pumpAndSettle();
          },
        );
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('deployment loading dark', (tester) async {
    final never = Completer<http.Response>();
    await _shoot(
      tester,
      'deployment_loading_dark',
      () => ApplicationDeploymentDetailsPage(
        deploymentUuid: 'd1',
        parentCrumbs: const ['Dashboard', 'Deployment'],
        initial: ApplicationDeploymentQueue(
          deploymentUuid: 'd1',
          applicationName: 'shop',
          commitMessage: 'Merge pull request #89 from claude/admin-panel',
          status: 'finished',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)).toUtc().toIso8601String(),
        ),
      ),
      coolify: FakeCoolify({}, (_) => never.future),
    );
  });

  testWidgets('firebase setup dark', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final service = FcmClientService();
    await tester.runAsync(service.startup);
    await _shoot(
      tester,
      'firebase_dark',
      () => Scaffold(
        appBar: const AppPageHeader(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: FcmDeviceSection(service: service, onRestart: () {}),
        ),
      ),
    );
    debugDefaultTargetPlatformOverride = null;
  });
}

const _backupStorages = <Map<String, dynamic>>[
  {'uuid': 'b1', 'name': 'Backups', 'description': 'Nightly database backups', 'type': 's3', 'endpoint': 'https://s3.example.com', 'bucket': 'coolify-backups', 'region': 'us-east-1', 'key': 'EXAMPLE', 'use_path_style_endpoint': true, 'skip_tls_verification': false, 'is_usable': true},
  {'uuid': 'b2', 'name': 'Storage Box', 'description': null, 'type': 'sftp', 'endpoint': 'sftp://box.example.com:23/home/backups', 'key': 'u123', 'private_key_uuid': 'k1', 'is_usable': false},
];

/// A section of a resource on its own, without the page around it.
class _SectionPage extends StatelessWidget {
  const _SectionPage({required this.title, required this.child, this.parentCrumbs = const []});

  final String title;
  final Widget child;
  final List<String> parentCrumbs;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppPageHeader(),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [CoolPageTitle(title: title), const SizedBox(height: 20), child],
    ),
  );
}

final _connections = <String, FakeRoute>{
  'GET /servers': (_) => FakeCoolify.json([
    {'uuid': 'v1', 'name': 'production-1'},
    {'uuid': 'v2', 'name': 'build-1'},
  ]),
  'GET /destinations': (_) => FakeCoolify.json([
    {'uuid': 'd1', 'name': 'coolify', 'network': 'coolify', 'server_uuid': 'v1'},
    {'uuid': 'd2', 'name': 'internal', 'network': 'internal-apps', 'server_uuid': 'v1'},
    {'uuid': 'd3', 'name': 'coolify', 'network': 'coolify', 'server_uuid': 'v2'},
  ]),
  'GET /servers/v1/registries': (_) => FakeCoolify.json({
    'error': null,
    'registries': [
      {'registry': 'docker.io', 'logged_in': false, 'used_by': [{'type': 'Application', 'name': 'web'}]},
      {'registry': 'ghcr.io', 'logged_in': true, 'source': 'auths', 'username': 'octocat', 'used_by': [{'type': 'Application', 'name': 'api'}]},
    ],
  }),
  'GET /servers/v2/registries': (_) => FakeCoolify.json({'error': null, 'registries': []}),
  'GET /security/integration-tokens': (_) => FakeCoolify.json([
    {'uuid': 'i1', 'name': 'Cloudflare', 'provider': 'cloudflare', 'capabilities': ['dns'], 'automatic_dns': true, 'proxied_dns': false, 'dns_zones_count': 4},
    {'uuid': 'i2', 'name': 'Production secrets', 'provider': 'doppler', 'capabilities': ['secrets']},
  ]),
  'GET /github-apps': (_) => FakeCoolify.json([
    {'id': 0, 'name': 'Public GitHub', 'is_public': true},
    {'id': 1, 'name': 'acme-github', 'organization': 'acme', 'html_url': 'https://github.com', 'custom_user': 'git', 'custom_port': 22, 'app_id': 1, 'installation_id': 2, 'is_public': false},
  ]),
  'GET /gitlab-apps': (_) => FakeCoolify.json([
    {'id': 1, 'name': 'acme-gitlab', 'html_url': 'https://gitlab.com', 'custom_user': 'git', 'custom_port': 22, 'is_public': false},
  ]),
  'GET /gitea-apps': (_) => FakeCoolify.json([
    {'id': 1, 'name': 'codeberg', 'html_url': 'https://codeberg.org', 'custom_user': 'git', 'custom_port': 22, 'is_public': false, 'is_connected': false},
  ]),
  'GET /team': (_) => FakeCoolify.json({'id': 1, 'name': 'Acme', 'description': 'Everything of the shop', 'is_build_server_fallback_enabled': true, 'scan_images_on_new_servers': false}),
  'GET /team/members': (_) => FakeCoolify.json([
    {'id': 1, 'name': 'Alex', 'email': 'alex@example.com', 'two_factor_confirmed_at': '2026-01-01T00:00:00Z'},
    {'id': 2, 'name': 'Robin', 'email': 'robin@example.com', 'two_factor_confirmed_at': null},
  ]),
};

Future<void> _loadMore(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await tester.pump(const Duration(seconds: 1));
}
