import 'dart:convert';

import 'package:coolify_mobile/components/resource_tags.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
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
      'status': 'exited:unhealthy',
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
    'POST /databases/d1/start': (_) =>
        FakeCoolify.json({'message': 'Database starting request queued.'}),
    'DELETE /databases/d1': (_) => FakeCoolify.json({'message': 'queued'}),
  });

  Future<void> pump(WidgetTester tester) async {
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
            databaseUuid: 'd1',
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

  Future<void> openSection(WidgetTester tester, String title) async {
    await tester.tap(find.byKey(const Key('database-section')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title).last);
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester, String label) async {
    await tester.pump();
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
    await pump(tester);
    await tester.enterText(input('name'), 'orders');
    await tapSave(tester, 'Save changes');

    expect(coolify.writes, hasLength(1));
    expect(coolify.writes.single.method, 'PATCH');
    expect(coolify.writes.single.url.path, '/api/v1/databases/d1');
    expect(jsonDecode(coolify.writes.single.body), {'name': 'orders'});
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('emptying a field clears it', (tester) async {
    await pump(tester);
    await tester.enterText(input('description'), '');
    await tapSave(tester, 'Save changes');

    expect(jsonDecode(coolify.writes.single.body), {'description': null});
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a number that is none stays on the page with a message', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.enterText(input('public_port_timeout'), 'abc');
    await tapSave(tester, 'Save changes');

    expect(coolify.writes, isEmpty);
    expect(find.text('Proxy timeout must be a whole number.'), findsOne);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('changes of both tabs are sent together', (tester) async {
    await pump(tester);
    await tester.enterText(input('name'), 'orders');
    await tester.enterText(input('public_port'), '5433');
    await openSection(tester, 'Resource Limits');
    await tester.enterText(input('limits_memory_swappiness'), '10');
    await tapSave(tester, 'Save changes');

    expect(jsonDecode(coolify.writes.single.body), {
      'name': 'orders',
      'public_port': 5433,
      'limits_memory_swappiness': 10,
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('there is nothing to save without changes', (tester) async {
    await pump(tester);
    expect(find.text('Save changes'), findsNothing);
  });

  testWidgets('a stopped database can be started from the menu', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Open actions'));
    await tester.pumpAndSettle();
    expect(find.text('Stop'), findsNothing);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(coolify.sent('POST /databases/d1/start'), hasLength(1));
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('shows the tags of the database', (tester) async {
    await pump(tester);
    await openSection(tester, 'Tags');
    await tester.pumpAndSettle();
    expect(find.byType(ResourceTagsSection), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('deleting needs the name and sends the options', (tester) async {
    await pump(tester);
    await openSection(tester, 'Danger Zone');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ShadButton, 'Delete database'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'main');
    await tester.pumpAndSettle();
    await tapSave(tester, 'Delete permanently');

    final url = coolify.sent('DELETE /databases/d1').single.url;
    expect(url.queryParameters['delete_volumes'], 'true');
    expect(url.queryParameters['delete_backups'], 'false');
    await tester.pump(const Duration(seconds: 10));
  });

  String decoded(Object? value) => utf8.decode(base64Decode(value as String));

  testWidgets('a configuration is sent base64 encoded', (tester) async {
    await pump(tester);
    await tester.enterText(input('postgres_conf'), 'max_connections = 50');
    await tapSave(tester, 'Save changes');
    final patch = jsonDecode(coolify.writes.single.body) as Map;
    expect(patch.keys, ['postgres_conf']);
    expect(decoded(patch['postgres_conf']), 'max_connections = 50');
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('what was typed stays while the logs are open', (tester) async {
    await pump(tester);
    await tester.enterText(input('name'), 'orders');
    await tester.tap(find.text('Logs'));
    await tester.pumpAndSettle();
    expect(find.text('Save changes'), findsNothing);
    await tester.tap(find.text('Config'));
    await tester.pumpAndSettle();
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(coolify.lastBody('PATCH /databases/d1'), {'name': 'orders'});
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a database becomes public by choice', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Private'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Public through TCP proxy').last);
    await tester.pumpAndSettle();
    await tapSave(tester, 'Save changes');
    expect(jsonDecode(coolify.writes.single.body), {'is_public': true});
    await tester.pump(const Duration(seconds: 10));
  });
}
