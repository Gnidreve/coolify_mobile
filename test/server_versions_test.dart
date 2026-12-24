import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/application_config_section_editor.dart';
import 'package:coolify_mobile/components/newer_server_hint.dart';
import 'package:coolify_mobile/core/services/app_shell_service.dart';
import 'package:coolify_mobile/core/services/preferences_service.dart';
import 'package:coolify_mobile/pages/backup_storages/backup_storage_page.dart';
import 'package:coolify_mobile/pages/databases/backup_schedule_page.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/keys_tokens/index.dart';
import 'package:coolify_mobile/pages/projects/application_config_danger_zone_page.dart';
import 'package:coolify_mobile/pages/projects/application_config_schema.dart';
import 'package:coolify_mobile/pages/scheduled_task_page.dart';
import 'package:coolify_mobile/pages/servers/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

/// What the app shows and sends to older servers. Each request is checked
/// against the spec of that very version.
void main() {
  FakeCoolify coolify(
    String version, [
    Map<String, FakeRoute> routes = const {},
  ]) => FakeCoolify(
    routes,
    (_) => FakeCoolify.json({'uuid': 'x', 'message': 'ok'}),
    true,
    version,
  );

  Object? sent(FakeCoolify coolify) => jsonDecode(coolify.writes.first.body);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settleRequests(tester);
  }

  for (final (version, shown) in [
    ('4.4.0', <String>{}),
    ('4.5.1', {'server_timezone', 'wildcard_domain'}),
    (
      '4.7.7',
      {'server_timezone', 'wildcard_domain', 'public_ipv4', 'public_ipv6'},
    ),
  ]) {
    testWidgets('server settings of $version', (tester) async {
      final server = coolify(version, {
        'GET /servers/s1': (_) => FakeCoolify.json({
          'uuid': 's1',
          'name': 'box',
          'ip': '192.0.2.1',
          'port': 22,
          'user': 'root',
          'settings': {'concurrent_builds': 2},
        }),
        'GET /security/keys': (_) => FakeCoolify.json(<Object>[]),
      });
      await pumpRecord(tester, server, const ServerEditorPage(uuid: 's1'));
      expect(inputOf('name'), findsOneWidget);
      for (final field in [
        'server_timezone',
        'wildcard_domain',
        'public_ipv4',
        'public_ipv6',
      ]) {
        expect(
          inputOf(field),
          shown.contains(field) ? findsOneWidget : findsNothing,
          reason: field,
        );
      }
      expect(
        find.text('Backup compression CPU'),
        shown.isEmpty ? findsNothing : findsOneWidget,
      );
      await tester.enterText(inputOf('name'), 'bigger box');
      await tester.pump();
      await tester.pump();
      await tap(tester, find.text('Save changes'));
      expect(sent(server), {'name': 'bigger box'});
      await dropToasts(tester);
    });
  }

  for (final (version, has) in [('4.5.0', false), ('4.5.1', true)]) {
    testWidgets('build target of $version', (tester) async {
      await pumpRecord(
        tester,
        coolify(version),
        Scaffold(
          body: ApplicationConfigSectionEditor(
            application: ApplicationDetails({
              'uuid': 'a1',
              'name': 'web',
              'build_pack': 'dockerfile',
            }),
            groups: ApplicationConfigSchema.generalGroups,
          ),
        ),
      );
      expect(inputOf('dockerfile_location'), findsOneWidget);
      expect(
        inputOf('dockerfile_target_build'),
        has ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('a scheduled task without the choice of a shell', (tester) async {
    final server = coolify('4.6.0');
    await pumpRecord(
      tester,
      server,
      const ScheduledTaskPage(owner: (kind: OwnerKind.application, uuid: 'a1')),
    );
    expect(find.text('Run in a shell'), findsNothing);
    await tester.enterText(inputOf('name'), 'Cleanup');
    await tester.enterText(inputOf('command'), 'true');
    await tester.enterText(inputOf('frequency'), 'daily');
    await tester.pump();
    await tap(tester, find.byKey(const Key('draft-save')));
    expect(sent(server), isNot(contains('use_shell')));
    await dropToasts(tester);
  });

  testWidgets('a backup storage is S3 where Coolify knows nothing else', (
    tester,
  ) async {
    final server = coolify('4.4.0');
    await pumpRecord(tester, server, const BackupStoragePage());
    expect(find.byKey(const Key('storage-type')), findsNothing);
    expect(find.textContaining('Skip TLS'), findsNothing);
    for (final (field, value) in [
      ('name', 'Backups'),
      ('endpoint', 'https://s3.example.com'),
      ('bucket', 'b'),
      ('key', 'k'),
      ('secret', 's'),
    ]) {
      await tester.enterText(inputOf(field), value);
    }
    await tester.pump();
    await tap(tester, find.byKey(const Key('draft-save')));
    expect(server.sent('POST /s3-storages'), hasLength(1));
    await dropToasts(tester);
  });

  group('backup schedule of 4.4.0', () {
    late FakeCoolify server;

    Future<void> pump(WidgetTester tester, {required bool savesToS3}) async {
      final schedule = {
        'uuid': 'b1',
        'enabled': true,
        'frequency': 'daily',
        'save_s3': savesToS3,
        's3_storage_id': savesToS3 ? 7 : null,
        'timeout': 3600,
        for (final place in ['locally', 's3'])
          for (final limit in ['amount', 'days', 'max_storage'])
            'database_backup_retention_${limit}_$place': 0,
        'missing_backup_notification_days': 0,
      };
      server = coolify('4.4.0', {
        'GET /databases/d1/backups': (_) => FakeCoolify.json([schedule]),
        'GET /s3-storages': (_) => FakeCoolify.json([
          {'uuid': 's1', 'name': 'One', 'is_usable': true},
          {'uuid': 's2', 'name': 'Two', 'is_usable': true},
        ]),
      });
      await pumpRecord(
        tester,
        server,
        BackupSchedulePage(
          databaseUuid: 'd1',
          type: DatabaseServiceType.postgresql,
          schedule: BackupSchedule(schedule),
          isRunning: true,
        ),
      );
    }

    testWidgets('takes one storage', (tester) async {
      await pump(tester, savesToS3: false);
      await tap(tester, find.byKey(const Key('save_s3')));
      await tap(tester, find.text('Two'));
      expect(find.text('Local copy'), findsNothing);
      await tester.pump();
      await tap(tester, find.byKey(const Key('draft-save')));
      expect(sent(server), {'save_s3': true, 's3_storage_uuid': 's2'});
      await dropToasts(tester);
    });

    testWidgets('saves the rest though it hides the storage', (tester) async {
      await pump(tester, savesToS3: true);
      expect(find.textContaining('does not tell which'), findsOneWidget);
      await tester.enterText(inputOf('timeout'), '60');
      await tester.pump();
      await tap(tester, find.byKey(const Key('draft-save')));
      expect(sent(server), {'timeout': 60});
      await dropToasts(tester);
    });
  });

  testWidgets('an old Coolify needs the private key with every change', (
    tester,
  ) async {
    final server = coolify('4.4.0', {
      'GET /security/keys/k1': (_) =>
          FakeCoolify.json({'uuid': 'k1', 'name': 'old'}),
    });
    await pumpRecord(tester, server, const PrivateKeyEditorPage(uuid: 'k1'));
    await tester.enterText(inputOf('name'), 'new');
    await tester.pump();
    await tester.pump();
    await tap(tester, find.text('Save changes'));
    expect(server.writes, isEmpty);
    await dropToasts(tester);
    await tester.enterText(inputOf('private_key'), 'not a real key');
    await tester.pump();
    await tester.pump();
    await tap(tester, find.text('Save changes'));
    expect(server.writes, hasLength(1));
    await dropToasts(tester);
  });

  testWidgets('an old Coolify warns that storage backups go as well', (
    tester,
  ) async {
    final server = coolify('4.7.6');
    await pumpRecord(
      tester,
      server,
      Scaffold(
        body: ApplicationConfigDangerZonePage(
          application: ApplicationDetails({'uuid': 'a1', 'name': 'web'}),
          onDeleted: () {},
        ),
      ),
    );
    await tap(tester, find.byType(ShadButton));
    expect(find.textContaining('always deletes the storage'), findsOneWidget);
    expect(find.textContaining('all database and storage'), findsNothing);
    await tester.enterText(find.byType(EditableText), 'web');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Delete permanently'));
    expect(
      server.writes.single.url.queryParameters,
      isNot(contains('delete_backups')),
    );
    await dropToasts(tester);
  });

  testWidgets('says once per version that the server is newer', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(PreferencesService.instance.init);
    final shell = AppShellService.instance;
    addTearDown(() => shell.instanceInfo = const InstanceInfo());
    Future<void> show(String version) async {
      shell.showServer(CoolifyServer(CoolifyVersion.parse(version)));
      await tester.pumpAndSettle();
    }

    await pumpRecord(
      tester,
      coolify('4.7.12'),
      const Scaffold(body: NewerServerHint()),
    );
    await show('${CoolifyServer.newest}');
    expect(find.textContaining('Your server runs'), findsNothing);
    await show('98.0.0');
    expect(
      find.textContaining('Your server runs Coolify 98.0.0'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('newer-server-dismiss')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your server runs'), findsNothing);
    await show('99.0.0');
    expect(
      find.textContaining('Your server runs Coolify 99.0.0'),
      findsOneWidget,
    );
  });
}
