import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/storages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

void main() {
  late FakeCoolify coolify;

  const volume = {
    'uuid': 'v1',
    'name': 'a1-data',
    'mount_path': '/data',
    'is_preview_suffix_enabled': true,
  };
  const file = {
    'uuid': 'f1',
    'fs_path': '/srv/app.conf',
    'mount_path': '/etc/app.conf',
    'is_directory': false,
    'is_host_file': false,
    'content': 'a = 1\n',
  };

  Future<void> pump(
    WidgetTester tester, {
    List<Object> volumes = const [],
    List<Object> files = const [],
    OwnerKind kind = OwnerKind.application,
    bool fromCompose = false,
    bool hasPreviews = false,
    Map<String, String> containers = const {},
  }) async {
    final path = '/${kind.path}/a1/storages';
    coolify = FakeCoolify({
      'GET $path': (_) => FakeCoolify.json({
        'persistent_storages': volumes,
        'file_storages': files,
      }),
      'POST $path': (_) => FakeCoolify.json({'uuid': 'new'}, 201),
      'PATCH $path': (_) => FakeCoolify.json({'uuid': 'x'}),
      'DELETE $path/*': (_) => FakeCoolify.json({'message': 'ok'}),
    });
    await pumpRecord(
      tester,
      coolify,
      Scaffold(
        body: SingleChildScrollView(
          child: StoragesSection(
            owner: (kind: kind, uuid: 'a1'),
            fromCompose: fromCompose,
            hasPreviews: hasPreviews,
            containers: containers,
          ),
        ),
      ),
    );
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('record-save')));
    await settleRequests(tester);
  }

  Object? sent() => jsonDecode(coolify.writes.single.body);

  for (final (kind, source, extra) in [
    ('Volume', 'data', {'type': 'persistent', 'name': 'data'}),
    ('File', '', {'type': 'file'}),
    (
      'Host file',
      '/etc/x',
      {'type': 'file', 'fs_path': '/etc/x', 'is_host_file': true},
    ),
    (
      'Directory',
      '/srv/x',
      {'type': 'file', 'fs_path': '/srv/x', 'is_directory': true},
    ),
  ]) {
    testWidgets('adds a ${kind.toLowerCase()}', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('storage-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('$kind mount'));
      await tester.pumpAndSettle();
      await tester.enterText(inputOf('storage_source'), source);
      await tester.enterText(inputOf('storage_mount_path'), '/app/x');
      expect(
        inputOf('storage_content'),
        kind == 'File' ? findsOneWidget : findsNothing,
      );
      await save(tester);
      expect(coolify.writes.single.method, 'POST');
      expect(sent(), {...extra, 'mount_path': '/app/x'});
      expect(find.text('$kind added. Redeploy to apply.'), findsOneWidget);
      await dropToasts(tester);
    });
  }

  testWidgets('asks for what is missing before the API does', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('storage-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volume mount'));
    await tester.pumpAndSettle();
    await save(tester);
    expect(find.text('Name must not be empty.'), findsOneWidget);
    expect(coolify.writes, isEmpty);
  });

  testWidgets('changes only the content of a file', (tester) async {
    await pump(tester, files: [file], kind: OwnerKind.database);
    await tester.tap(find.text('/etc/app.conf'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('preview-suffix')), findsNothing);
    await tester.enterText(inputOf('storage_content'), 'a = 2\n');
    await save(tester);
    expect(sent(), {'uuid': 'f1', 'type': 'file', 'content': 'a = 2\n'});
    expect(find.text('File saved. Restart to apply.'), findsOneWidget);
    await dropToasts(tester);
  });

  testWidgets('previews can share the storage of production', (tester) async {
    await pump(tester, volumes: [volume], hasPreviews: true);
    await tester.tap(find.text('/data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share volume'));
    await tester.pumpAndSettle();
    await save(tester);
    expect(sent(), containsPair('is_preview_suffix_enabled', false));
    expect(find.textContaining('Volume saved.'), findsOneWidget);
    await dropToasts(tester);
  });

  testWidgets('never offers a placeholder as content', (tester) async {
    for (final (field, hint) in [
      ('is_binary', 'binary file'),
      ('is_too_large', 'larger than 5 MB'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        files: [
          {...file, field: true},
        ],
      );
      await tester.tap(find.text('/etc/app.conf'));
      await tester.pumpAndSettle();
      expect(inputOf('storage_content'), findsNothing);
      expect(find.textContaining(hint), findsOneWidget);
      expect(find.byKey(const Key('record-save')), findsNothing);
    }
  });

  testWidgets('says when the token may not read the content', (tester) async {
    await pump(
      tester,
      files: [
        {...file}..remove('content'),
      ],
    );
    await tester.tap(find.text('/etc/app.conf'));
    await tester.pumpAndSettle();
    expect(find.textContaining('read:sensitive'), findsOneWidget);
    expect(find.byKey(const Key('record-save')), findsNothing);
  });

  testWidgets('a volume can move but not be renamed', (tester) async {
    await pump(tester, volumes: [volume], hasPreviews: true);
    await tester.tap(find.text('/data'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(inputOf('storage_source')).readOnly,
      isTrue,
    );
    await tester.enterText(inputOf('storage_mount_path'), '/new');
    await tester.tap(find.text('Add suffix'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share volume').last);
    await tester.pumpAndSettle();
    await save(tester);
    expect(sent(), {
      'uuid': 'v1',
      'type': 'persistent',
      'mount_path': '/new',
      'is_preview_suffix_enabled': false,
    });
    await dropToasts(tester);
  });

  testWidgets('volumes of a compose file are read-only', (tester) async {
    await pump(
      tester,
      kind: OwnerKind.service,
      fromCompose: true,
      volumes: [
        {...volume, 'resource_uuid': 'c1'},
      ],
      containers: {'c1': 'web'},
    );
    expect(find.byKey(const Key('storage-add')), findsNothing);
    expect(find.text('Volume mount · web'), findsOneWidget);
    await tester.tap(find.text('/data'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Delete storage'), findsNothing);
    expect(find.byKey(const Key('record-save')), findsNothing);
    expect(find.byTooltip('Close'), findsOneWidget);
  });

  testWidgets('deleting asks first and shows a refusal', (tester) async {
    await pump(tester, volumes: [volume]);
    coolify.on(
      'DELETE /applications/a1/storages/*',
      (_) => FakeCoolify.json({'message': 'Delete the backups first.'}, 422),
    );
    await tester.tap(find.text('/data'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete storage'));
    await tester.pumpAndSettle();
    expect(coolify.writes, isEmpty);
    expect(find.textContaining('data stay on the server'), findsOneWidget);
    await tester.tap(find.text('Delete storage').last);
    await settleRequests(tester);
    expect(coolify.writes.single.url.path, endsWith('/storages/v1'));
    expect(find.text('Delete the backups first.'), findsOneWidget);
  });

  testWidgets('a file can bring its content, and needs a destination', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('storage-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('File mount'));
    await tester.pumpAndSettle();
    await tester.enterText(inputOf('storage_content'), 'a = 1');
    await save(tester);
    expect(find.textContaining('must not be empty.'), findsOneWidget);
    await tester.enterText(inputOf('storage_mount_path'), '/app/x');
    await save(tester);
    expect(sent(), {
      'type': 'file',
      'mount_path': '/app/x',
      'content': 'a = 1',
    });
    await dropToasts(tester);
  });

  testWidgets('says what deleting does to the data, and can be left', (
    tester,
  ) async {
    for (final (row, hint) in [
      (file, 'the file is deleted on the server'),
      ({...file, 'is_host_file': true}, 'The file on the server stays'),
      ({...file, 'is_directory': true}, 'with everything in it'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pump(tester, files: [row]);
      await tester.tap(find.text('/etc/app.conf'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Delete storage'));
      await tester.pumpAndSettle();
      expect(find.textContaining(hint), findsOneWidget);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Delete storage'), findsNothing);
      expect(coolify.writes, isEmpty);
    }
  });
}
