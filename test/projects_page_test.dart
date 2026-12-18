import 'dart:convert';

import 'package:coolify_mobile/pages/projects/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  final requests = <http.Request>[];

  http.Response json(Object body) => http.Response(
    jsonEncode(body),
    200,
    headers: {'content-type': 'application/json'},
  );

  http.Client fakeApi() => MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    if (request.method == 'PATCH' && path.endsWith('/projects/p2')) {
      return http.Response(
        jsonEncode({'uuid': 'p2'}),
        201,
        headers: {'content-type': 'application/json'},
      );
    }
    if (path.endsWith('/projects')) {
      return json([
        {'id': 1, 'uuid': 'p1', 'name': 'ultrasonic.wiki', 'description': ''},
        {
          'id': 2,
          'uuid': 'p2',
          'name': 'Everding IT',
          'description': 'Dieses Projekt umfasst alles.',
        },
      ]);
    }
    if (path.endsWith('/projects/p1/environments')) {
      return json([
        {'id': 10, 'name': 'production', 'uuid': 'e10'},
      ]);
    }
    if (path.endsWith('/projects/p2/environments')) {
      return json([
        {'id': 20, 'name': 'everding.it', 'uuid': 'e20'},
        {'id': 21, 'name': 'webseite.plus', 'uuid': 'e21'},
      ]);
    }
    if (path.endsWith('/resources')) {
      return json([
        {'uuid': 'a', 'name': 'a', 'type': 'application', 'environment_id': 10},
        {'uuid': 'b', 'name': 'b', 'type': 'service', 'environment_id': 20},
        {'uuid': 'c', 'name': 'c', 'type': 'application', 'environment_id': 21},
        {
          'uuid': 'd',
          'name': 'd',
          'type': 'standalone-redis',
          'environment_id': 21,
        },
        {'uuid': 'e', 'name': 'e', 'type': 'application', 'environment_id': 99},
      ]);
    }
    return http.Response('not found', 404);
  });

  Future<void> pumpPage(WidgetTester tester) async {
    requests.clear();
    FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    });
    await tester.pumpWidget(
      ShadApp(
        theme: buildLightTheme(),
        home: const Scaffold(body: ProjectsPage()),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows title, New Project, search and sort in one row', (
    tester,
  ) async {
    await http.runWithClient(() => pumpPage(tester), fakeApi);

    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('New Project'), findsOneWidget);
    expect(find.text('Search projects'), findsOneWidget);
    expect(find.text('Sort'), findsOneWidget);
    expect(find.text('Canvas'), findsNothing);

    final search = tester.getRect(find.byType(ShadInput));
    final sort = tester.getRect(find.text('Sort'));
    expect((search.center.dy - sort.center.dy).abs(), lessThan(30));
    expect(sort.left, greaterThan(search.right - 1));
    // search gets two thirds, sort the remaining third
    expect(search.width, greaterThan(sort.width * 1.5));
  });

  testWidgets('cards show description, environment and resource counts', (
    tester,
  ) async {
    await http.runWithClient(() => pumpPage(tester), fakeApi);

    expect(find.text('Dieses Projekt umfasst alles.'), findsOneWidget);
    expect(find.text('1 environment · 1 resource'), findsOneWidget);
    expect(find.text('2 environments · 3 resources'), findsOneWidget);
    expect(find.byTooltip('Add resource'), findsNWidgets(2));
    expect(find.byTooltip('Edit project'), findsNWidgets(2));
  });

  testWidgets('sorts by name and filters with the search', (tester) async {
    await http.runWithClient(() => pumpPage(tester), fakeApi);

    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Everding IT'), lessThan(top('ultrasonic.wiki')));

    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name Z–A'));
    await tester.pumpAndSettle();
    expect(top('ultrasonic.wiki'), lessThan(top('Everding IT')));

    await tester.enterText(find.byType(EditableText), 'ultra');
    await tester.pumpAndSettle();
    expect(find.text('Everding IT'), findsNothing);
    expect(find.text('ultrasonic.wiki'), findsOneWidget);
  });

  testWidgets('offers the four sort options and sorts by counts', (
    tester,
  ) async {
    await http.runWithClient(() => pumpPage(tester), fakeApi);

    double top(String name) => tester.getTopLeft(find.text(name)).dy;

    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    for (final label in [
      'Name A–Z',
      'Name Z–A',
      'Most resources',
      'Most environments',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    // Everding IT: 3 resources / 2 environments, ultrasonic.wiki: 1 / 1
    await tester.tap(find.text('Most resources'));
    await tester.pumpAndSettle();
    expect(top('Everding IT'), lessThan(top('ultrasonic.wiki')));

    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name Z–A'));
    await tester.pumpAndSettle();
    expect(top('ultrasonic.wiki'), lessThan(top('Everding IT')));

    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Most environments'));
    await tester.pumpAndSettle();
    expect(top('Everding IT'), lessThan(top('ultrasonic.wiki')));
  });

  testWidgets('the gear edits name and description via PATCH', (tester) async {
    await http.runWithClient(() async {
      await pumpPage(tester);

      await tester.tap(find.byTooltip('Edit project').first);
      await tester.pumpAndSettle();
      expect(find.text('Edit project'), findsWidgets);

      final fields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(EditableText),
      );
      await tester.enterText(fields.first, 'Everding IT GmbH');
      await tester.tap(find.text('Save'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
    }, fakeApi);

    final patch = requests.singleWhere((r) => r.method == 'PATCH');
    expect(patch.url.path, endsWith('/projects/p2'));
    final body = jsonDecode(patch.body) as Map<String, dynamic>;
    expect(body['name'], 'Everding IT GmbH');
    expect(body['description'], 'Dieses Projekt umfasst alles.');
  });

  testWidgets('"+" asks for the environment when there are several', (
    tester,
  ) async {
    await http.runWithClient(() async {
      await pumpPage(tester);

      // sorted A-Z: Everding IT (2 environments) first
      await tester.tap(find.byTooltip('Add resource').first);
      await tester.pumpAndSettle();
    }, fakeApi);

    expect(find.text('Add resource to environment'), findsOneWidget);
    expect(find.text('everding.it'), findsOneWidget);
    expect(find.text('webseite.plus'), findsOneWidget);
  });

  testWidgets('there is no delete action anywhere on the page', (tester) async {
    await http.runWithClient(() => pumpPage(tester), fakeApi);

    expect(find.textContaining('Delete'), findsNothing);
    expect(find.byIcon(LucideIcons.trash2), findsNothing);
  });
}
