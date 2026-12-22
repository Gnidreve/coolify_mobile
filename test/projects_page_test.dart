import 'dart:convert';

import 'package:coolify_mobile/pages/projects/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  final coolify = FakeCoolify({
    'PATCH /projects/p2': (_) => FakeCoolify.json({'uuid': 'p2'}, 201),
    'GET /projects': (_) => FakeCoolify.json([
      {'id': 1, 'uuid': 'p1', 'name': 'ultrasonic.wiki', 'description': ''},
      {
        'id': 2,
        'uuid': 'p2',
        'name': 'Everding IT',
        'description': 'Dieses Projekt umfasst alles.',
      },
    ]),
    'GET /projects/p1/environments': (_) => FakeCoolify.json([
      {'id': 10, 'name': 'production', 'uuid': 'e10'},
    ]),
    'GET /projects/p2/environments': (_) => FakeCoolify.json([
      {'id': 20, 'name': 'everding.it', 'uuid': 'e20'},
      {'id': 21, 'name': 'webseite.plus', 'uuid': 'e21'},
    ]),
    'GET /resources': (_) => FakeCoolify.json([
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
    ]),
  });

  Future<void> pumpPage(WidgetTester tester) async {
    coolify.requests.clear();
    await tester.pumpWidget(
      coolify.scope(
        ShadApp(
          theme: buildLightTheme(),
          home: const Scaffold(body: ProjectsPage()),
        ),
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
    await pumpPage(tester);

    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('New project'), findsOneWidget);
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
    await pumpPage(tester);

    expect(find.text('Dieses Projekt umfasst alles.'), findsOneWidget);
    expect(find.text('1 environment · 1 resource'), findsOneWidget);
    expect(find.text('2 environments · 3 resources'), findsOneWidget);
    expect(find.byTooltip('Add resource'), findsNWidgets(2));
    expect(find.byTooltip('Project settings'), findsNWidgets(2));
  });

  testWidgets('sorts by name and filters with the search', (tester) async {
    await pumpPage(tester);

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
    await pumpPage(tester);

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
    await pumpPage(tester);

    await tester.tap(find.byTooltip('Project settings').first);
    await tester.pumpAndSettle();
    expect(find.text('Project settings'), findsWidgets);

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

    final patch = coolify.sent('PATCH /projects/p2').single;
    final body = jsonDecode(patch.body) as Map<String, dynamic>;
    expect(body['name'], 'Everding IT GmbH');
    expect(body['description'], 'Dieses Projekt umfasst alles.');
  });

  testWidgets('"+" asks for the environment when there are several', (
    tester,
  ) async {
    await pumpPage(tester);

    // sorted A-Z: Everding IT (2 environments) first
    await tester.tap(find.byTooltip('Add resource').first);
    await tester.pumpAndSettle();

    expect(find.text('Add resource to environment'), findsOneWidget);
    expect(find.text('everding.it'), findsOneWidget);
    expect(find.text('webseite.plus'), findsOneWidget);
  });

  testWidgets('there is no delete action anywhere on the page', (tester) async {
    await pumpPage(tester);

    expect(find.textContaining('Delete'), findsNothing);
    expect(find.byIcon(LucideIcons.trash2), findsNothing);
  });
}
