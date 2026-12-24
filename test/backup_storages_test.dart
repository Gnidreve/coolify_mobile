import 'package:coolify_mobile/components/coolify_scope.dart';
import 'package:coolify_mobile/pages/backup_storages/backup_storage_page.dart';
import 'package:coolify_mobile/core/services/coolify_connection.dart';
import 'package:coolify_mobile/core/services/credentials_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/pages/backup_storages/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/fake_device.dart';
import 'support/record_testing.dart';

void main() {
  const s3 = {
    'uuid': 'b1',
    'name': 'Backups',
    'description': 'Nightly',
    'type': 's3',
    'endpoint': 'https://s3.example.com',
    'bucket': 'coolify',
    'region': 'us-east-1',
    'key': 'access',
    'secret': 'must-not-show',
    'use_path_style_endpoint': true,
    'skip_tls_verification': false,
    'is_usable': true,
  };
  const sftp = {
    'uuid': 'b2',
    'name': 'Box',
    'type': 'sftp',
    'endpoint': 'sftp://box.example.com:23/home/my%20backups',
    'key': 'u1',
    'private_key_uuid': 'k1',
    'is_usable': false,
  };

  late FakeCoolify coolify;
  late String? connectionProblem;

  Future<void> pump(
    WidgetTester tester,
    List<Map<String, Object?>> storages,
  ) async {
    connectionProblem = null;
    final saved = {
      for (final storage in storages) storage['uuid']! as String: {...storage},
    };
    coolify = FakeCoolify({
      'GET /s3-storages': (_) => FakeCoolify.json([...saved.values]),
      'GET /s3-storages/*': (r) =>
          FakeCoolify.json(saved[r.url.pathSegments.last]),
      'POST /s3-storages': (r) {
        saved['new'] = {
          'type': 's3',
          ...jsonDecode(r.body) as Map,
          'uuid': 'new',
        };
        return FakeCoolify.json({'uuid': 'new'}, 201);
      },
      'PATCH /s3-storages/*': (r) {
        final uuid = r.url.pathSegments.last;
        saved[uuid]!.addAll((jsonDecode(r.body) as Map).cast());
        return FakeCoolify.json({'uuid': uuid});
      },
      'POST /s3-storages/*/validate': (r) {
        saved[r.url.pathSegments[3]]!['is_usable'] = connectionProblem == null;
        return FakeCoolify.json({
          'valid': connectionProblem == null,
          'message': connectionProblem ?? 'ok',
        });
      },
      'DELETE /s3-storages/*': (r) {
        saved.remove(r.url.pathSegments.last);
        return FakeCoolify.json({'message': 'ok'});
      },
      'GET /security/keys': (_) => FakeCoolify.json([
        {
          'id': 1,
          'uuid': 'k1',
          'name': 'box key',
          'public_key': 'ssh-ed25519 A',
        },
        {'id': 2, 'uuid': 'k2', 'name': 'git key', 'is_git_related': true},
      ]),
    });
    await pumpRecord(
      tester,
      coolify,
      const Scaffold(body: BackupStoragesPage()),
    );
  }

  Future<void> open(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
    await settleRequests(tester);
  }

  Future<void> save(WidgetTester tester) async {
    await tester.pump();
    await tester.tap(find.byKey(const Key('draft-save')));
    await settleRequests(tester);
    await settleRequests(tester);
  }

  Future<void> choose(WidgetTester tester, String key, String option) async {
    await tester.tap(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString().startsWith('ShadSelect<'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
    await settleRequests(tester);
  }

  test('server URLs survive splitting and building', () {
    final parts = splitServerEndpoint(sftp['endpoint']! as String);
    expect(parts, (
      host: 'box.example.com',
      port: '23',
      directory: 'home/my backups',
    ));
    expect(
      serverEndpoint(
        BackupStorageType.sftp,
        host: parts.host,
        port: parts.port,
        directory: '/${parts.directory}/',
      ),
      sftp['endpoint'],
    );
    expect(serverEndpoint(BackupStorageType.ftps, host: '::1'), 'ftps://[::1]');
  });

  testWidgets('lists the storages with their state', (tester) async {
    await pump(tester, [s3, sftp]);
    expect(find.text('2 storage destinations for backups'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('Not usable'), findsOneWidget);
    expect(find.text('SFTP storage'), findsOneWidget);
  });

  testWidgets('says when there is none', (tester) async {
    await pump(tester, []);
    expect(find.text('No storage yet'), findsOneWidget);
  });

  testWidgets('adds an S3 storage and checks it', (tester) async {
    await pump(tester, []);
    await open(tester, 'New storage');
    await tester.enterText(inputOf('name'), 'Backups');
    await tester.enterText(inputOf('endpoint'), 's3.example.com');
    await tester.enterText(inputOf('bucket'), 'coolify');
    await tester.enterText(inputOf('key'), 'access');
    await tester.enterText(inputOf('secret'), 'hush');
    await save(tester);
    expect(coolify.lastBody('POST /s3-storages'), {
      'name': 'Backups',
      'endpoint': 'https://s3.example.com',
      'bucket': 'coolify',
      'region': 'us-east-1',
      'key': 'access',
      'secret': 'hush',
      'skip_tls_verification': false,
    });
    expect(coolify.sent('POST /s3-storages/new/validate'), hasLength(1));
    expect(find.text('Connected'), findsOneWidget);
    await dropToasts(tester);
  });

  testWidgets('a failed check does not add a second storage', (tester) async {
    await pump(tester, []);
    connectionProblem = 'Access denied';
    await open(tester, 'New storage');
    for (final (id, text) in [
      ('name', 'Backups'),
      ('endpoint', 'https://s3.example.com'),
      ('bucket', 'coolify'),
      ('key', 'access'),
      ('secret', 'wrong'),
    ]) {
      await tester.enterText(inputOf(id), text);
    }
    await save(tester);
    expect(find.text('Access denied'), findsOneWidget);
    expect(find.text('Not usable'), findsOneWidget);
    await dropToasts(tester);

    connectionProblem = null;
    await tester.enterText(inputOf('secret'), 'right');
    await save(tester);
    expect(coolify.sent('POST /s3-storages'), hasLength(1));
    expect(coolify.lastBody('PATCH /s3-storages/new'), {'secret': 'right'});
    await dropToasts(tester);
  });

  testWidgets('sends only changes and never shows the secret', (tester) async {
    await pump(tester, [s3]);
    await open(tester, 'Backups');
    expect(find.text('must-not-show'), findsNothing);
    await tester.enterText(inputOf('bucket'), 'other');
    await save(tester);
    expect(coolify.lastBody('PATCH /s3-storages/b1'), {'bucket': 'other'});
    await dropToasts(tester);
  });

  testWidgets('adds an SFTP storage with a private key', (tester) async {
    await pump(tester, []);
    await open(tester, 'New storage');
    await tester.enterText(inputOf('name'), 'Box');
    await choose(tester, 'storage-type', 'SFTP');
    await tester.enterText(inputOf('host'), 'box.example.com');
    await tester.enterText(inputOf('port'), '23');
    await tester.enterText(inputOf('directory'), 'home/backups');
    await tester.enterText(inputOf('key'), 'u1');
    await save(tester);
    expect(coolify.writes, isEmpty, reason: 'No key chosen yet.');
    await dropToasts(tester);

    await choose(tester, 'storage-private-key', 'box key');
    expect(find.text('git key'), findsNothing);
    await save(tester);
    expect(coolify.lastBody('POST /s3-storages'), {
      'type': 'sftp',
      'name': 'Box',
      'endpoint': 'sftp://box.example.com:23/home/backups',
      'key': 'u1',
      'private_key_uuid': 'k1',
    });
    await dropToasts(tester);
  });

  testWidgets('switching to a password needs one', (tester) async {
    await pump(tester, [sftp]);
    await open(tester, 'Box');
    await choose(tester, 'storage-auth', 'Password');
    await save(tester);
    expect(coolify.writes, isEmpty);
    await dropToasts(tester);
    await tester.enterText(inputOf('secret'), 'hush');
    await save(tester);
    expect(coolify.lastBody('PATCH /s3-storages/b2'), {'secret': 'hush'});
    await dropToasts(tester);
  });

  testWidgets('deletes after asking', (tester) async {
    await pump(tester, [s3]);
    await open(tester, 'Backups');
    await tester.tap(find.text('Delete storage'));
    await tester.pumpAndSettle();
    expect(coolify.writes, isEmpty);
    await tester.tap(find.text('Delete storage').last);
    await tester.pumpAndSettle();
    await settleRequests(tester);
    await settleRequests(tester);
    expect(coolify.sent('DELETE /s3-storages/b1'), hasLength(1));
    expect(find.text('No storage yet'), findsOneWidget);
    await dropToasts(tester);
  });

  testWidgets('checks the connection on request, once it is saved', (
    tester,
  ) async {
    await pump(tester, [s3]);
    await open(tester, s3['name']! as String);
    final validate = find.text('Validate connection');
    await tester.enterText(inputOf('name'), 'Changed');
    await tester.pump();
    await tester.tap(validate);
    await tester.pump();
    expect(coolify.writes, isEmpty);
    await dropToasts(tester);
    await tester.tap(find.byKey(const Key('draft-reset')));
    await tester.pumpAndSettle();

    await tester.tap(validate);
    await settleRequests(tester);
    await settleRequests(tester);
    expect(find.text('Connection works.'), findsOneWidget);
    await dropToasts(tester);

    connectionProblem = 'Access denied';
    await tester.tap(validate);
    await settleRequests(tester);
    await settleRequests(tester);
    expect(find.text('Failed to test connection'), findsOneWidget);
    await dropToasts(tester);

    coolify.on(
      'POST /s3-storages/*/validate',
      (_) => FakeCoolify.json({'message': 'Coolify is down.'}, 500),
    );
    await tester.tap(validate);
    await settleRequests(tester);
    await settleRequests(tester);
    expect(find.textContaining('Coolify is down.'), findsWidgets);
    await dropToasts(tester);
  });

  testWidgets('stays when Coolify refuses to delete', (tester) async {
    await pump(tester, [s3]);
    await open(tester, s3['name']! as String);
    coolify.on(
      'DELETE /s3-storages/*',
      (_) => FakeCoolify.json({'message': 'Still in use.'}, 409),
    );
    await tester.tap(find.text('Delete storage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete storage').last);
    await settleRequests(tester);
    expect(find.text('Delete failed'), findsOneWidget);
    expect(inputOf('bucket'), findsOneWidget);
    await dropToasts(tester);
  });

  testWidgets('shows a typed secret and copies the public key', (tester) async {
    final copied = fakeClipboard();
    await pump(tester, [s3, sftp]);
    await open(tester, s3['name']! as String);
    bool hidden() => tester.widget<EditableText>(inputOf('secret')).obscureText;
    expect(hidden(), isTrue);
    await tester.tap(find.byIcon(LucideIcons.eye).first);
    await tester.pumpAndSettle();
    expect(hidden(), isFalse);
    final toggle = find.byType(ShadSwitch).first;
    final before = tester.widget<ShadSwitch>(toggle).value;
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<ShadSwitch>(toggle).value, !before);
    await tester.tap(find.byKey(const Key('draft-reset')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await settleRequests(tester);

    await open(tester, 'Box');
    await tester.tap(find.byIcon(LucideIcons.copy));
    await tester.pumpAndSettle();
    expect(copied(), 'ssh-ed25519 A');
    await dropToasts(tester);
  });

  testWidgets('the keys can be loaded again', (tester) async {
    await pump(tester, [sftp]);
    coolify.on('GET /security/keys', (_) => FakeCoolify.json({}, 500));
    await open(tester, 'Box');
    expect(
      find.textContaining('Could not load the private keys'),
      findsOneWidget,
    );
    coolify.on(
      'GET /security/keys',
      (_) => FakeCoolify.json([
        {'id': 1, 'uuid': 'k1', 'name': 'box key', 'public_key': 'ssh A'},
      ]),
    );
    await tester.tap(find.text('Retry'));
    await settleRequests(tester);
    expect(find.text('box key'), findsOneWidget);
  });

  testWidgets('says when there is no connection to check with', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    CredentialsService.instance.resetCache();
    addTearDown(CredentialsService.instance.resetCache);
    await tester.pumpWidget(
      CoolifyScope(
        connection: CoolifyConnection(),
        child: ShadApp(
          builder: (context, child) => ShadSonner(child: child!),
          home: BackupStoragePage(storage: BackupStorage(s3)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Validate connection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Validate connection'));
    await settleRequests(tester);
    expect(find.textContaining('Missing Coolify credentials'), findsWidgets);
    await dropToasts(tester);
  });
}
