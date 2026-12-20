import 'dart:convert';

import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/projects/resource_create_selection.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  final sent = <http.Request>[];

  // A Postgres database as v4.7.12 reports it: no public port, no limits.
  http.Client fakeApi() => MockClient((request) async {
    final path = request.url.path;
    if (request.method != 'GET') sent.add(request);
    Object body;
    if (path.endsWith('/databases/d1') && request.method == 'GET') {
      body = {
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
      };
    } else {
      body = {'uuid': 'd1'};
    }
    return http.Response(
      jsonEncode(body),
      200,
      headers: {'content-type': 'application/json'},
    );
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
    sent.clear();
    FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    });
    tester.view.physicalSize = const Size(1080, 12000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await http.runWithClient(() async {
      await tester.pumpWidget(
        ShadApp(
          theme: buildLightTheme(),
          builder: (context, child) => ShadSonner(child: child!),
          home: DatabaseFormPage(
            serviceType: DatabaseServiceType.postgresql,
            context: context,
            databaseUuid: uuid,
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    }, fakeApi);
  }

  Finder input(String key) => find.descendant(
    of: find.byWidgetPredicate((w) => w is ShadInputFormField && w.id == key),
    matching: find.byType(EditableText),
  );

  Future<void> tapSave(WidgetTester tester, String label) async {
    await http.runWithClient(() async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }, fakeApi);
  }

  testWidgets('editing sends only what changed, no 0 for an empty number', (
    tester,
  ) async {
    await pump(tester, uuid: 'd1');
    await tester.enterText(input('name'), 'orders');
    await tapSave(tester, 'Save');

    expect(sent, hasLength(1));
    expect(sent.single.method, 'PATCH');
    expect(sent.single.url.path, '/api/v1/databases/d1');
    expect(jsonDecode(sent.single.body), {'name': 'orders'});
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('emptying a field clears it', (tester) async {
    await pump(tester, uuid: 'd1');
    await tester.enterText(input('description'), '');
    await tapSave(tester, 'Save');

    expect(jsonDecode(sent.single.body), {'description': null});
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

    expect(sent, isEmpty);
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

    expect(jsonDecode(sent.single.body), {
      'name': 'orders',
      'public_port': 5433,
      'limits_memory_swappiness': null,
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('saving without changes sends nothing', (tester) async {
    await pump(tester, uuid: 'd1');
    await tapSave(tester, 'Save');

    expect(sent, isEmpty);
    expect(find.text('Nothing to save.'), findsOne);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('creating sends the filled fields and the placement only', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(input('name'), 'main');
    await tapSave(tester, 'Create');

    expect(sent, hasLength(1));
    expect(sent.single.method, 'POST');
    expect(sent.single.url.path, '/api/v1/databases/postgresql');
    expect(jsonDecode(sent.single.body), {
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
}
