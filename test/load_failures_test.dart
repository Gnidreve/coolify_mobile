import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/backup_schedules.dart';
import 'package:coolify_mobile/components/environment_variables.dart';
import 'package:coolify_mobile/components/private_key_picker.dart';
import 'package:coolify_mobile/components/scheduled_tasks.dart';
import 'package:coolify_mobile/components/storages.dart';
import 'package:coolify_mobile/pages/backup_storages/index.dart';
import 'package:coolify_mobile/pages/dashboard/index.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/keys_tokens/index.dart';
import 'package:coolify_mobile/pages/notifications/index.dart';
import 'package:coolify_mobile/pages/projects/application_deployment_details_page.dart';
import 'package:coolify_mobile/pages/projects/application_deployments_page.dart';
import 'package:coolify_mobile/pages/projects/application_details_page.dart';
import 'package:coolify_mobile/pages/projects/environment_resources_page.dart';
import 'package:coolify_mobile/pages/projects/index.dart';
import 'package:coolify_mobile/pages/servers/index.dart';
import 'package:coolify_mobile/pages/services/service_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

/// Whatever a page loads can fail. It then says why, and offers to load again.
void main() {
  const application = (kind: OwnerKind.application, uuid: 'a1');
  final pages = <String, Widget Function()>{
    'dashboard': () => const Scaffold(body: DashboardPage()),
    'projects': () => const Scaffold(body: ProjectsPage()),
    'environment': () => ProjectEnvironmentResourcesPage(
      projectName: 'Shop',
      projectUuid: 'p1',
      environment: Environment(id: 1, uuid: 'e1', name: 'production'),
    ),
    'application': () => const ApplicationDetailsPage(
      applicationUuid: 'a1',
      fallbackTitle: 'shop',
    ),
    'deployments': () => Scaffold(
      body: ApplicationDeploymentsPage(
        application: ApplicationDetails({'uuid': 'a1', 'name': 'shop'}),
      ),
    ),
    'deployment': () =>
        const ApplicationDeploymentDetailsPage(deploymentUuid: 'd1'),
    'database': () => const DatabaseFormPage(
      serviceType: DatabaseServiceType.redis,
      databaseUuid: 'db1',
    ),
    'service': () =>
        const ServicePage(serviceUuid: 's1', fallbackTitle: 'wiki'),
    'servers': () => const Scaffold(body: ServersPage()),
    'server': () => const ServerEditorPage(uuid: 's1'),
    'keys': () => const Scaffold(body: KeysTokensPage()),
    'key': () => const PrivateKeyEditorPage(uuid: 'k1'),
    'storages of the team': () => const Scaffold(body: BackupStoragesPage()),
    'channel': () =>
        const NotificationChannelPage(channel: NotificationChannel.slack),
    'variables': () => const Scaffold(
      body: SingleChildScrollView(
        child: EnvironmentVariablesSection(owner: application),
      ),
    ),
    'storages': () => const Scaffold(
      body: SingleChildScrollView(child: StoragesSection(owner: application)),
    ),
    'tasks': () => const Scaffold(
      body: SingleChildScrollView(
        child: ScheduledTasksSection(owner: application),
      ),
    ),
    'backups': () => const Scaffold(
      body: SingleChildScrollView(
        child: BackupSchedulesSection(
          databaseUuid: 'db1',
          type: DatabaseServiceType.postgresql,
          isRunning: true,
        ),
      ),
    ),
    'key picker': () => Scaffold(
      body: Builder(
        builder: (context) => ShadButton(
          onPressed: () => showPrivateKeyPicker(context, selectedUuid: ''),
          child: const Text('pick'),
        ),
      ),
    ),
  };

  for (final MapEntry(key: name, value: page) in pages.entries) {
    testWidgets('$name: says why, and loads again', (tester) async {
      final coolify = FakeCoolify(
        const {},
        (_) => http.Response('{"message":"The database is down."}', 500),
      );
      await pumpRecord(tester, coolify, page());
      if (find.text('pick').evaluate().isNotEmpty) {
        await tester.tap(find.text('pick'));
        await settleRequests(tester);
      }
      await settleRequests(tester);
      expect(find.textContaining('The database is down.'), findsWidgets);

      final before = coolify.requests.length;
      expect(before, isPositive);
      await dropToasts(tester);
      await tester.tap(find.text('Retry').first);
      await settleRequests(tester);
      expect(coolify.requests.length, greaterThan(before));
      await dropToasts(tester);
    });
  }
}
