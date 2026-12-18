import 'dart:convert';

import 'package:coolify_mobile/pages/servers/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  http.Client fakeApi() => MockClient((request) async {
    if (request.url.path.endsWith('/servers')) {
      return http.Response(
        jsonEncode([
          {
            'uuid': 's1',
            'name': 'localhost',
            'ip': 'host.docker.internal',
            'description': 'This is the server where Coolify is running',
          },
          {'uuid': 's2', 'name': 'build-box', 'ip': '10.0.0.5'},
        ]),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    return http.Response('not found', 404);
  });

  Future<void> pumpPage(WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    });
    await tester.pumpWidget(
      ShadApp(
        theme: buildLightTheme(),
        home: const Scaffold(body: ServersPage()),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows title, New Server button, search and one card per server', (
    tester,
  ) async {
    await http.runWithClient(() => pumpPage(tester), fakeApi);

    expect(find.text('Servers'), findsOneWidget);
    expect(find.text('New Server'), findsOneWidget);
    expect(find.text('Search servers'), findsOneWidget);
    expect(find.text('localhost'), findsOneWidget);
    expect(find.text('build-box'), findsOneWidget);
    expect(
      find.text('This is the server where Coolify is running'),
      findsOneWidget,
    );

    // New Server sits on the right, level with the title.
    final title = tester.getCenter(find.text('Servers'));
    final button = tester.getCenter(find.text('New Server'));
    expect(button.dx, greaterThan(title.dx));
    expect((button.dy - title.dy).abs(), lessThan(20));
  });

  testWidgets('search filters by name, description and ip', (tester) async {
    await http.runWithClient(() => pumpPage(tester), fakeApi);

    await tester.enterText(find.byType(EditableText), 'build');
    await tester.pumpAndSettle();
    expect(find.text('build-box'), findsOneWidget);
    expect(find.text('localhost'), findsNothing);

    await tester.enterText(find.byType(EditableText), 'coolify is');
    await tester.pumpAndSettle();
    expect(find.text('localhost'), findsOneWidget);
    expect(find.text('build-box'), findsNothing);

    await tester.enterText(find.byType(EditableText), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No servers match your search.'), findsOneWidget);
  });
}
