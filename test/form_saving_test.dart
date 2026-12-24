import 'dart:async';
import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/pages/backup_storages/index.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/keys_tokens/index.dart';
import 'package:coolify_mobile/pages/notifications/index.dart';
import 'package:coolify_mobile/pages/servers/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

/// What every form does on saving, seen on the pages. The rules themselves
/// are tested with the draft editor.
void main() {
  final saveButton = find.byKey(const Key('draft-save'));

  Future<void> save(WidgetTester tester) async {
    await tester.pump();
    await tester.tap(saveButton);
    // The save, and then the reload.
    await settleRequests(tester);
    await settleRequests(tester);
  }

  String textOf(WidgetTester tester, String id) =>
      tester.widget<EditableText>(inputOf(id)).controller.text;

  group('a database', () {
    late Map<String, Object?> row;
    late bool down;
    late Completer<void> answer;
    late FakeCoolify coolify;

    Future<void> pump(WidgetTester tester) async {
      row = {
        'uuid': 'd1',
        'name': 'pg',
        'description': 'main',
        'type': 'standalone-postgresql',
        'status': 'running:healthy',
        'is_log_drain_enabled': false,
      };
      down = false;
      answer = Completer()..complete();
      coolify = FakeCoolify({
        'GET /databases/d1': (_) =>
            down ? http.Response('down', 500) : FakeCoolify.json(row),
        'PATCH /databases/d1': (request) async {
          await answer.future;
          row.addAll((jsonDecode(request.body) as Map).cast());
          return FakeCoolify.json({'message': 'updated'});
        },
      });
      await pumpRecord(
        tester,
        coolify,
        const DatabaseFormPage(
          serviceType: DatabaseServiceType.postgresql,
          databaseUuid: 'd1',
        ),
      );
    }

    testWidgets('stays open after saving and the bar goes', (tester) async {
      await pump(tester);
      expect(saveButton, findsNothing);
      await tester.enterText(inputOf('name'), 'orders');
      await save(tester);
      expect(find.text('Database updated.'), findsOneWidget);
      // The title, and the input.
      expect(find.text('orders'), findsNWidgets(2));
      expect(saveButton, findsNothing);
      await dropToasts(tester);
    });

    testWidgets('counts as saved when only the reload fails', (tester) async {
      await pump(tester);
      await tester.enterText(inputOf('name'), 'orders');
      down = true;
      await save(tester);
      expect(find.textContaining('could not be loaded'), findsOneWidget);
      expect(find.text('Save failed'), findsNothing);
      expect(textOf(tester, 'name'), 'orders');
      expect(saveButton, findsNothing);
      await dropToasts(tester);
    });

    testWidgets('keeps what is typed while it saves', (tester) async {
      await pump(tester);
      await tester.enterText(inputOf('name'), 'orders');
      answer = Completer();
      await tester.pump();
      await tester.tap(saveButton);
      await tester.pump();
      expect(find.text('Saving…'), findsOneWidget);
      await tester.enterText(inputOf('description'), 'typed meanwhile');
      answer.complete();
      await settleRequests(tester);
      await settleRequests(tester);

      expect(coolify.lastBody('PATCH /databases/d1'), {'name': 'orders'});
      expect(textOf(tester, 'description'), 'typed meanwhile');
      await dropToasts(tester);
      await save(tester);
      expect(coolify.lastBody('PATCH /databases/d1'), {
        'description': 'typed meanwhile',
      });
      await dropToasts(tester);
    });

    testWidgets('reset puts everything back', (tester) async {
      await pump(tester);
      await tester.enterText(inputOf('name'), 'orders');
      final toggle = find.byType(ShadSwitch).first;
      final before = tester.widget<ShadSwitch>(toggle).value;
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(tester.widget<ShadSwitch>(toggle).value, !before);
      await tester.tap(find.byKey(const Key('draft-reset')));
      await tester.pumpAndSettle();
      expect(textOf(tester, 'name'), 'pg');
      expect(tester.widget<ShadSwitch>(toggle).value, before);
      expect(saveButton, findsNothing);
      expect(coolify.writes, isEmpty);
    });
  });

  testWidgets('a server stays open, with the key that was picked', (
    tester,
  ) async {
    var key = 1;
    final coolify = FakeCoolify({
      'GET /servers/s1': (_) => FakeCoolify.json({
        'uuid': 's1',
        'name': 'localhost',
        'ip': '203.0.113.7',
        'port': 22,
        'user': 'root',
        'private_key_id': key,
        'settings': <String, Object?>{},
      }),
      'PATCH /servers/s1': (_) {
        key = 2;
        return FakeCoolify.json({'uuid': 's1'});
      },
      'GET /security/keys': (_) => FakeCoolify.json([
        {'id': 1, 'uuid': 'k1', 'name': 'old key'},
        {'id': 2, 'uuid': 'k2', 'name': 'new key'},
      ]),
    });
    await pumpRecord(tester, coolify, const ServerEditorPage(uuid: 's1'));
    Future<void> pick(String name) async {
      await tester.tap(find.widgetWithText(ShadButton, 'Change'));
      await settleRequests(tester);
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    expect(find.text('old key'), findsOneWidget);
    await pick('new key');
    expect(find.text('new key'), findsOneWidget);
    await tester.tap(find.byKey(const Key('draft-reset')));
    await tester.pumpAndSettle();
    expect(find.text('old key'), findsOneWidget);

    await pick('new key');
    await save(tester);
    expect(coolify.lastBody('PATCH /servers/s1'), {
      'private_key_uuid': 'k2',
      'instant_validate': true,
    });
    expect(find.text('Server updated.'), findsOneWidget);
    expect(find.text('new key'), findsOneWidget);
    expect(saveButton, findsNothing);
    await dropToasts(tester);
  });

  testWidgets('a key stays open and the list shows its new name', (
    tester,
  ) async {
    var name = 'deploy';
    Map<String, Object?> row() => {'uuid': 'k1', 'name': name};
    final coolify = FakeCoolify({
      'GET /security/keys': (_) => FakeCoolify.json([row()]),
      'GET /security/keys/k1': (_) => FakeCoolify.json(row()),
      'PATCH /security/keys/k1': (request) {
        name = (jsonDecode(request.body) as Map)['name'] as String;
        return FakeCoolify.json({'uuid': 'k1'});
      },
    });
    await pumpRecord(tester, coolify, const Scaffold(body: KeysTokensPage()));
    await tester.tap(find.text('deploy'));
    await tester.pumpAndSettle();
    await settleRequests(tester);
    await tester.enterText(inputOf('name'), 'hetzner');
    await save(tester);
    expect(find.byType(PrivateKeyEditorPage), findsOneWidget);
    expect(saveButton, findsNothing);
    await dropToasts(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await settleRequests(tester);
    expect(find.byType(PrivateKeyEditorPage), findsNothing);
    expect(find.text('hetzner'), findsOneWidget);
  });

  testWidgets('a port that is no number is said, not dropped', (tester) async {
    final coolify = FakeCoolify({
      'GET /notifications/email': (_) =>
          FakeCoolify.json({'smtp_enabled': false, 'smtp_port': 587}),
    });
    await pumpRecord(
      tester,
      coolify,
      const NotificationChannelPage(channel: NotificationChannel.email),
    );
    await tester.enterText(inputOf('smtp_port'), '58x');
    await save(tester);
    expect(find.textContaining('must be a whole number'), findsOneWidget);
    expect(coolify.writes, isEmpty);
    expect(textOf(tester, 'smtp_port'), '58x');
    await dropToasts(tester);
  });

  testWidgets('a new storage closes once its connection works', (tester) async {
    final storages = <Map<String, Object?>>[];
    final coolify = FakeCoolify({
      'GET /s3-storages': (_) => FakeCoolify.json(storages),
      'POST /s3-storages': (request) {
        storages.add({
          ...(jsonDecode(request.body) as Map).cast<String, Object?>(),
          'uuid': 'n1',
          'is_usable': true,
        });
        return FakeCoolify.json({'uuid': 'n1'});
      },
      'POST /s3-storages/n1/validate': (_) => FakeCoolify.json({'valid': true}),
      'GET /s3-storages/n1': (_) => FakeCoolify.json(storages.single),
    });
    await pumpRecord(
      tester,
      coolify,
      const Scaffold(body: BackupStoragesPage()),
    );
    await tester.tap(find.text('New storage'));
    await tester.pumpAndSettle();
    for (final (id, text) in [
      ('name', 'Offsite'),
      ('endpoint', 'https://s3.example.com'),
      ('bucket', 'coolify'),
      ('key', 'access'),
      ('secret', 'hush'),
    ]) {
      await tester.enterText(inputOf(id), text);
    }
    await save(tester);
    await tester.pumpAndSettle();
    await settleRequests(tester);
    expect(inputOf('bucket'), findsNothing);
    expect(find.text('Offsite'), findsOneWidget);
    await dropToasts(tester);
  });

  testWidgets('a key without a name goes by what else it has', (tester) async {
    await pumpRecord(
      tester,
      FakeCoolify({
        'GET /security/keys': (_) => FakeCoolify.json([
          {'uuid': 'k1', 'fingerprint': 'SHA256:aaa'},
          {'uuid': 'k2', 'public_key': 'ssh-ed25519 B\nmore'},
          {'uuid': 'k3'},
        ]),
      }),
      Scaffold(body: KeysTokensPage(key: UniqueKey())),
    );
    expect(find.text('SHA256:aaa'), findsWidgets);
    expect(find.text('ssh-ed25519 B'), findsWidgets);
    expect(find.text('Unnamed key'), findsOneWidget);
    await tester.tap(find.text('New key'));
    await tester.pumpAndSettle();
    expect(find.byType(PrivateKeyEditorPage), findsOneWidget);
  });

  testWidgets('a choice the app does not know shows the first', (tester) async {
    await pumpRecord(
      tester,
      FakeCoolify({
        'GET /notifications/email': (_) =>
            FakeCoolify.json({'smtp_enabled': true, 'smtp_encryption': 'ssl'}),
      }),
      const NotificationChannelPage(channel: NotificationChannel.email),
    );
    expect(find.text('None'), findsOneWidget);
  });
}
