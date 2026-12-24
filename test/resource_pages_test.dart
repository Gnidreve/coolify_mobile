import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/application_config_section_editor.dart';
import 'package:coolify_mobile/components/backup_schedules.dart';
import 'package:coolify_mobile/components/environment_variables.dart';
import 'package:coolify_mobile/components/resource_tags.dart';
import 'package:coolify_mobile/components/runtime_logs.dart';
import 'package:coolify_mobile/components/scheduled_tasks.dart';
import 'package:coolify_mobile/components/storages.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/projects/application_config_danger_zone_page.dart';
import 'package:coolify_mobile/pages/projects/application_deployment_details_page.dart';
import 'package:coolify_mobile/pages/projects/application_details_page.dart';
import 'package:coolify_mobile/pages/projects/environment_resources_page.dart';
import 'package:coolify_mobile/pages/services/service_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/fake_device.dart';
import 'support/record_testing.dart';

void main() {
  FakeCoolify instance([Map<String, FakeRoute> routes = const {}]) =>
      FakeCoolify({
        for (final kind in ['applications', 'databases', 'services']) ...{
          'GET /$kind/*/envs': (_) => FakeCoolify.json([]),
          'GET /$kind/*/scheduled-tasks': (_) => FakeCoolify.json([]),
          'GET /$kind/*/storages': (_) => FakeCoolify.json({
            'persistent_storages': <Object?>[],
            'file_storages': <Object?>[],
          }),
        },
        'GET /databases/*/backups': (_) => FakeCoolify.json([]),
        ...routes,
      });

  Future<void> choose(WidgetTester tester, Key select, String section) async {
    await tester.tap(find.byKey(select));
    await tester.pumpAndSettle();
    await tester.tap(find.text(section).last);
    await tester.pumpAndSettle();
    await settleRequests(tester);
  }

  group('an application', () {
    Map<String, Object?> compose() => {
      'uuid': 'a1',
      'name': 'shop',
      'status': 'running:healthy',
      'build_pack': 'dockercompose',
      'git_repository': 'acme/shop',
      'fqdn': 'https://shop.test,https://www.shop.test',
      'docker_compose_raw': 'services:\n  web:\n    image: a\n  db: {}\n',
    };

    Future<FakeCoolify> pump(
      WidgetTester tester, [
      Map<String, FakeRoute> routes = const {},
      Map<String, Object?>? row,
    ]) async {
      final coolify = instance({
        'GET /applications/a1': (_) => FakeCoolify.json(row ?? compose()),
        ...routes,
      });
      await pumpRecord(
        tester,
        coolify,
        Builder(
          builder: (context) => ShadButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ApplicationDetailsPage(
                  applicationUuid: 'a1',
                  fallbackTitle: 'shop',
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await settleRequests(tester);
      return coolify;
    }

    Future<void> section(WidgetTester tester, String from, String to) async {
      await tester.tap(find.byType(ShadSelect<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ShadOption<String>, to));
      await tester.pumpAndSettle();
      await settleRequests(tester);
    }

    testWidgets('has a page for every section and tab', (tester) async {
      await pump(tester);
      expect(find.text('acme/shop'), findsOneWidget);
      expect(find.text('https://www.shop.test'), findsWidgets);
      for (final (name, page) in [
        ('Domains', ApplicationConfigSectionEditor),
        ('Advanced', ApplicationConfigSectionEditor),
        ('Git Source', ApplicationConfigSectionEditor),
        ('Webhooks', ApplicationConfigSectionEditor),
        ('Environment Variables', EnvironmentVariablesSection),
        ('Persistent Storage', StoragesSection),
        ('Scheduled Tasks', ScheduledTasksSection),
        ('Tags', ResourceTagsSection),
        ('Danger Zone', ApplicationConfigDangerZonePage),
      ]) {
        await section(tester, '', name);
        expect(find.byType(page), findsOneWidget, reason: name);
      }
      final logs = find.descendant(
        of: find.byType(ShadTabs<String>),
        matching: find.text('Logs'),
      );
      await tester.tap(logs);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<RuntimeLogsSection>(find.byType(RuntimeLogsSection))
            .containers
            ?.keys,
        ['web', 'db'],
      );
    });

    testWidgets('shows a new name at once', (tester) async {
      final row = {...compose(), 'git_branch': 'main'};
      await pump(tester, {
        'PATCH /applications/a1': (request) {
          row['name'] = (jsonDecode(request.body) as Map)['name'];
          return FakeCoolify.json({'uuid': 'a1'});
        },
      }, row);
      expect(find.text('acme/shop · main'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).first, 'store');
      await tester.pump();
      await tester.tap(find.byKey(const Key('draft-save')));
      await settleRequests(tester);
      await settleRequests(tester);
      // The title, and the input.
      expect(find.text('store'), findsNWidgets(2));
      await dropToasts(tester);
    });

    testWidgets('leaves its page once it is deleted', (tester) async {
      await pump(tester, {
        'DELETE /applications/a1': (_) =>
            FakeCoolify.json({'message': 'Deletion request queued.'}),
      });
      await section(tester, '', 'Danger Zone');
      await tester.tap(find.text('Delete application').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, 'shop');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete permanently'));
      await settleRequests(tester);
      await settleRequests(tester);
      expect(find.byType(ApplicationDetailsPage), findsNothing);
      await dropToasts(tester);
    });

    testWidgets('says when an action of its menu fails', (tester) async {
      final coolify = await pump(tester);
      final menu = find.byIcon(LucideIcons.ellipsisVertical);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stop'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(coolify.writes, isEmpty);

      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Redeploy'));
      await settleRequests(tester);
      expect(find.text('Action failed'), findsOneWidget);
      await dropToasts(tester);
    });

    testWidgets('lists its deployments and opens one', (tester) async {
      var deployments = <Object?>[];
      final coolify = await pump(tester, {
        'GET /deployments/applications/a1': (_) => FakeCoolify.json({
          'count': deployments.length,
          'deployments': deployments,
        }),
        'GET /deployments/d1': (_) => FakeCoolify.json({
          'deployment_uuid': 'd1',
          'status': 'finished',
          'logs': '[]',
        }),
      });
      await tester.tap(find.text('Deployments'));
      await tester.pumpAndSettle();
      await settleRequests(tester);
      expect(find.text('No deployments yet'), findsOneWidget);

      deployments = [
        {
          'deployment_uuid': 'd1',
          'commit_message': 'Fix checkout',
          'server_name': 'localhost',
          'created_at': '2026-01-01T00:00:00Z',
          'status': 'finished',
        },
        {'deployment_uuid': 'd2', 'status': 'failed'},
      ];
      await tester.tap(find.byIcon(LucideIcons.refreshCw));
      await settleRequests(tester);
      expect(find.text('No commit message'), findsOneWidget);
      await tester.tap(find.text('Fix checkout'));
      await tester.pumpAndSettle();
      await settleRequests(tester);
      expect(find.byType(ApplicationDeploymentDetailsPage), findsOneWidget);
      expect(coolify.sent('GET /deployments/d1'), hasLength(1));
    });
  });

  group('a database', () {
    Map<String, Object?> row(String status) => {
      'uuid': 'db1',
      'name': 'cache',
      'type': 'standalone-postgresql',
      'status': status,
    };

    Future<FakeCoolify> pump(WidgetTester tester) async {
      final coolify = instance({
        'GET /databases/db1': (_) => FakeCoolify.json(row('running:healthy')),
        '* /databases/db1/restart': (_) =>
            FakeCoolify.json({'message': 'Restarting.'}),
        '* /databases/db1/stop': (_) =>
            FakeCoolify.json({'message': 'Stopping.'}),
      });
      await pumpRecord(
        tester,
        coolify,
        const DatabaseFormPage(
          serviceType: DatabaseServiceType.postgresql,
          databaseUuid: 'db1',
        ),
      );
      return coolify;
    }

    testWidgets('has a page for every section', (tester) async {
      await pump(tester);
      for (final (name, page) in [
        ('Environment Variables', EnvironmentVariablesSection),
        ('Backups', BackupSchedulesSection),
        ('Persistent Storage', StoragesSection),
      ]) {
        await choose(tester, const Key('database-section'), name);
        expect(find.byType(page), findsOneWidget, reason: name);
      }
    });

    testWidgets('restarts, and stops after asking', (tester) async {
      final coolify = await pump(tester);
      final menu = find.byIcon(LucideIcons.ellipsisVertical);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restart'));
      await settleRequests(tester);
      expect(coolify.sent('* /databases/db1/restart'), hasLength(1));
      await dropToasts(tester);

      for (final (answer, sent) in [('Cancel', 0), ('Stop', 1)]) {
        await tester.tap(menu);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Stop'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ShadButton, answer).last);
        await settleRequests(tester);
        expect(coolify.sent('* /databases/db1/stop'), hasLength(sent));
        await dropToasts(tester);
      }

      coolify.on(
        '* /databases/db1/restart',
        (_) => FakeCoolify.json({'message': 'No.'}, 400),
      );
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restart'));
      await settleRequests(tester);
      expect(find.text('Action failed'), findsOneWidget);
      await dropToasts(tester);
    });

    test('every engine has the name the API uses', () {
      for (final type in DatabaseServiceType.values) {
        expect(DatabaseServiceType.fromApiValue(type.apiKey), type);
      }
    });
  });

  group('a service', () {
    Future<FakeCoolify> pump(
      WidgetTester tester, {
      String status = 'running:healthy',
    }) async {
      final coolify = instance({
        'GET /services/s1': (_) => FakeCoolify.json({
          'uuid': 's1',
          'name': 'wiki',
          'status': status,
          'connect_to_docker_network': false,
          'docker_compose_raw': 'services: {}',
          'applications': [
            {'uuid': 'c1', 'name': 'web', 'status': 'running'},
          ],
          'databases': <Object?>[],
        }),
        'PATCH /services/s1': (_) => FakeCoolify.json({'uuid': 's1'}),
        '* /services/s1/start': (_) => FakeCoolify.json({'message': 'ok'}),
        '* /services/s1/restart': (_) => FakeCoolify.json({'message': 'ok'}),
        'DELETE /services/s1': (_) => FakeCoolify.json({'message': 'gone'}),
      });
      await pumpRecord(
        tester,
        coolify,
        Builder(
          builder: (context) => ShadButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    const ServicePage(serviceUuid: 's1', fallbackTitle: 'wiki'),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await settleRequests(tester);
      return coolify;
    }

    testWidgets('has a page for every section', (tester) async {
      await pump(tester);
      for (final (name, page) in [
        ('Environment Variables', EnvironmentVariablesSection),
        ('Persistent Storage', StoragesSection),
        ('Scheduled Tasks', ScheduledTasksSection),
      ]) {
        await choose(tester, const Key('service-section'), name);
        expect(find.byType(page), findsOneWidget, reason: name);
      }
    });

    testWidgets('is deployed while it is stopped', (tester) async {
      final coolify = await pump(tester, status: 'exited');
      await tester.tap(find.byIcon(LucideIcons.ellipsisVertical));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Deploy'));
      await settleRequests(tester);
      expect(coolify.sent('* /services/s1/start'), hasLength(1));
      await dropToasts(tester);
    });

    testWidgets('stops after asking', (tester) async {
      final coolify = await pump(tester);
      await tester.tap(find.byIcon(LucideIcons.ellipsisVertical));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stop'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ShadButton, 'Stop').last);
      await settleRequests(tester);
      expect(coolify.sent('* /services/s1/stop'), hasLength(1));
      await dropToasts(tester);
    });

    testWidgets('restarts, and joins the network of the server', (
      tester,
    ) async {
      final coolify = await pump(tester);
      await tester.tap(find.byIcon(LucideIcons.ellipsisVertical));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restart'));
      await settleRequests(tester);
      expect(coolify.sent('* /services/s1/restart'), hasLength(1));
      await dropToasts(tester);

      await tester.tap(find.text('Use the stack network only'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('Connect to the predefined Coolify network').last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('draft-save')));
      await settleRequests(tester);
      expect(coolify.lastBody('PATCH /services/s1'), {
        'connect_to_docker_network': true,
      });
      await dropToasts(tester);
    });

    testWidgets('leaves its page once it is deleted, with the options', (
      tester,
    ) async {
      final coolify = await pump(tester);
      await choose(tester, const Key('service-section'), 'Danger Zone');
      final delete = find.text('Delete service').last;
      await tester.tap(delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(coolify.writes, isEmpty);

      await tester.tap(delete);
      await tester.pumpAndSettle();
      final options = find.byType(ShadCheckbox);
      for (var i = 0; i < options.evaluate().length; i++) {
        await tester.tap(options.at(i));
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byType(EditableText).last, 'wiki');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete permanently'));
      await settleRequests(tester);
      await settleRequests(tester);
      final query = coolify
          .sent('DELETE /services/s1')
          .single
          .url
          .queryParameters;
      // All of them the other way round.
      expect(query, {
        'delete_volumes': 'false',
        'delete_connected_networks': 'false',
        'delete_configurations': 'false',
        'docker_cleanup': 'false',
        'delete_backups': 'true',
      });
      expect(find.byType(ServicePage), findsNothing);
      await dropToasts(tester);
    });
  });

  group('an environment', () {
    testWidgets('opens what it lists, and says what it cannot', (tester) async {
      final coolify = instance({
        'GET /projects/p1/e1': (_) => FakeCoolify.json({'id': 1}),
        'GET /applications': (_) => FakeCoolify.json([
          {'uuid': 'a1', 'name': 'shop', 'environment_id': 1},
        ]),
        'GET /databases': (_) => FakeCoolify.json([
          for (final type in [
            'mariadb',
            'redis',
            'mongodb',
            'clickhouse',
            'surreal',
          ])
            {
              'uuid': type,
              'name': 'my $type',
              'database_type': 'standalone-$type',
              'type': 'standalone-$type',
              'environment_id': 1,
            },
        ]),
        'GET /services': (_) => FakeCoolify.json([]),
        'GET /resources': (_) => FakeCoolify.json([]),
      });
      await pumpRecord(
        tester,
        coolify,
        ProjectEnvironmentResourcesPage(
          projectName: 'Shop',
          projectUuid: 'p1',
          environment: Environment(id: 1, uuid: 'e1', name: 'production'),
        ),
      );
      await tester.tap(find.text('my surreal'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No dedicated editor'), findsOneWidget);
      await dropToasts(tester);
      for (final (name, page) in [
        ('my redis', DatabaseFormPage),
        ('shop', ApplicationDetailsPage),
      ]) {
        await tester.tap(find.text(name));
        await tester.pumpAndSettle();
        await settleRequests(tester);
        expect(find.byType(page), findsOneWidget);
        await dropToasts(tester);
        final before = coolify.requests.length;
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await settleRequests(tester);
        expect(coolify.requests.length, greaterThan(before));
      }
    });
  });

  group('a deployment', () {
    const list = {'command': null, 'type': 'stdout', 'batch': 1};

    Future<FakeCoolify> pump(WidgetTester tester) async {
      final coolify = FakeCoolify({
        'GET /deployments/d1': (_) => FakeCoolify.json({
          'deployment_uuid': 'd1',
          'status': 'finished',
          'logs': jsonEncode([
            {...list, 'output': 'Built', 'hidden': false, 'order': 1},
            {...list, 'output': 'secret step', 'hidden': true, 'order': 2},
          ]),
        }),
      });
      await pumpRecord(
        tester,
        coolify,
        ApplicationDeploymentDetailsPage(
          deploymentUuid: 'd1',
          initial: ApplicationDeploymentQueue(
            deploymentUuid: 'd1',
            commitMessage: 'Fix checkout',
          ),
        ),
      );
      return coolify;
    }

    testWidgets('copies its log, with and without the debug lines', (
      tester,
    ) async {
      final copied = fakeClipboard();
      final coolify = await pump(tester);
      await tester.tap(find.textContaining('Logs').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LucideIcons.bug));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LucideIcons.copy).last);
      await tester.pumpAndSettle();
      expect(copied(), contains('secret step'));
      await tester.tap(find.byIcon(LucideIcons.bug));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LucideIcons.copy).last);
      await tester.pumpAndSettle();
      expect(copied(), allOf(contains('Built'), isNot(contains('secret'))));
      await dropToasts(tester);

      coolify.on('GET /deployments/d1', (_) => http.Response('down', 500));
      await tester.tap(find.byIcon(LucideIcons.refreshCw).last);
      await settleRequests(tester);
      expect(find.text('Could not refresh logs'), findsOneWidget);
      await dropToasts(tester);
    });

    testWidgets('keeps what the list knew when it does not load', (
      tester,
    ) async {
      final coolify = FakeCoolify(const {}, (_) => http.Response('down', 500));
      await pumpRecord(
        tester,
        coolify,
        ApplicationDeploymentDetailsPage(
          deploymentUuid: 'd1',
          initial: ApplicationDeploymentQueue(
            deploymentUuid: 'd1',
            commitMessage: 'Fix checkout',
          ),
        ),
      );
      expect(find.text('Could not load the deployment'), findsOneWidget);
      expect(find.text('Fix checkout'), findsOneWidget);
      await dropToasts(tester);
      await tester.tap(find.text('Retry'));
      await settleRequests(tester);
      expect(coolify.requests, hasLength(2));
      await dropToasts(tester);
    });
  });
}
