import 'dart:convert';

import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/projects/resource_create_selection.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  final coolify = FakeCoolify({
    // A Postgres database as v4.7.12 reports it: no public port, no limits.
    'GET /databases/d1': (_) => FakeCoolify.json({
      'uuid': 'd1',
      'name': 'main',
      'description': 'orders',
      'image': 'postgres:16',
      'is_public': false,
      'public_port': null,
      'public_port_timeout': 3600,
      'limits_memory': '0',
      'limits_memory_swappiness': 60,
      'limits_cpu_shares': 1024,
      'postgres_user': 'postgres',
      'postgres_db': 'postgres',
      'instant_deploy': false,
    }),
    'PATCH /databases/d1': (_) => FakeCoolify.json({'uuid': 'd1'}),
    'POST /databases/*': (_) => FakeCoolify.json({'uuid': 'd1'}),
  });

  const context = DatabaseContext(
    projectName: 'shop',
    projectUuid: 'p1',
    environmentUuid: 'e1',
    environmentName: 'production',
    placement: ResourcePlacement(
      serverUuid: 's1',
      serverName: 'main',
      destinationUuid: 'dest1',
      destinationName: 'default',
      network: 'coolify',
    ),
  );

  Future<void> pump(WidgetTester tester, {String? uuid}) async {
    coolify.requests.clear();
    tester.view.physicalSize = const Size(1080, 12000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      coolify.scope(
        ShadApp(
          theme: buildLightTheme(),
          builder: (context, child) => ShadSonner(child: child!),
          home: DatabaseFormPage(
            serviceType: DatabaseServiceType.postgresql,
            context: context,
            databaseUuid: uuid,
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Finder input(String key) => find.descendant(
    of: find.byWidgetPredicate((w) => w is ShadInputFormField && w.id == key),
    matching: find.byType(EditableText),
  );

  Future<void> tapSave(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
  }

  testWidgets('editing sends only what changed, no 0 for an empty number', (
    tester,
  ) async {
    await pump(tester, uuid: 'd1');
    await tester.enterText(input('name'), 'orders');
    await tapSave(tester, 'Save');

    expect(coolify.writes, hasLength(1));
    expect(coolify.writes.single.method, 'PATCH');
    expect(coolify.writes.single.url.path, '/api/v1/databases/d1');
    expect(jsonDecode(coolify.writes.single.body), {'name': 'orders'});
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('emptying a field clears it', (tester) async {
    await pump(tester, uuid: 'd1');
    await tester.enterText(input('description'), '');
    await tapSave(tester, 'Save');

    expect(jsonDecode(coolify.writes.single.body), {'description': null});
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a number that is none stays on the page with a message', (
    tester,
  ) async {
    await pump(tester, uuid: 'd1');
    await tester.tap(find.text('Advanced'));
    await tester.pumpAndSettle();
    await tester.enterText(input('public_port_timeout'), 'abc');
    await tapSave(tester, 'Save');

    expect(coolify.writes, isEmpty);
    expect(find.text('Public port timeout must be a whole number.'), findsOne);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('changes of both tabs are sent together', (tester) async {
    await pump(tester, uuid: 'd1');
    await tester.enterText(input('name'), 'orders');
    await tester.tap(find.text('Advanced'));
    await tester.pumpAndSettle();
    await tester.enterText(input('public_port'), '5433');
    await tester.enterText(input('limits_memory_swappiness'), '');
    await tapSave(tester, 'Save');

    expect(jsonDecode(coolify.writes.single.body), {
      'name': 'orders',
      'public_port': 5433,
      'limits_memory_swappiness': null,
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('saving without changes sends nothing', (tester) async {
    await pump(tester, uuid: 'd1');
    await tapSave(tester, 'Save');

    expect(coolify.writes, isEmpty);
    expect(find.text('Nothing to save.'), findsOne);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('creating sends the filled fields and the placement only', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(input('name'), 'main');
    await tapSave(tester, 'Create');

    expect(coolify.writes, hasLength(1));
    expect(coolify.writes.single.method, 'POST');
    expect(coolify.writes.single.url.path, '/api/v1/databases/postgresql');
    expect(jsonDecode(coolify.writes.single.body), {
      'name': 'main',
      'server_uuid': 's1',
      'project_uuid': 'p1',
      'environment_name': 'production',
      'environment_uuid': 'e1',
      'destination_uuid': 'dest1',
      'is_public': false,
      'instant_deploy': false,
    });
    await tester.pump(const Duration(seconds: 10));
  });

  String decoded(Object? value) => utf8.decode(base64Decode(value as String));

  testWidgets('a configuration is sent base64 encoded', (tester) async {
    await pump(tester, uuid: 'd1');
    await tester.enterText(input('postgres_conf'), 'max_connections = 50');
    await tapSave(tester, 'Save');
    final patch = jsonDecode(coolify.writes.single.body) as Map;
    expect(patch.keys, ['postgres_conf']);
    expect(decoded(patch['postgres_conf']), 'max_connections = 50');
    await tester.pump(const Duration(seconds: 10));

    await tester.pumpWidget(const SizedBox());
    await pump(tester);
    await tester.enterText(input('postgres_conf'), 'max_connections = 60');
    await tapSave(tester, 'Create');
    final post = jsonDecode(coolify.writes.single.body) as Map;
    expect(decoded(post['postgres_conf']), 'max_connections = 60');
    await tester.pump(const Duration(seconds: 10));
  });
}
