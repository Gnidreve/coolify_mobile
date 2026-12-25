import 'dart:async';
import 'dart:convert';

import 'package:coolify_mobile/components/state_views.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/pages/projects/create_environment_resource_page.dart';
import 'package:coolify_mobile/pages/projects/create_project_page.dart';
import 'package:coolify_mobile/pages/projects/created_resource.dart';
import 'package:coolify_mobile/pages/projects/environment_resources_page.dart';
import 'package:coolify_mobile/pages/projects/index.dart';
import 'package:coolify_mobile/pages/services/service_page.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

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
      of: find.byType(CoolDialog),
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

  Finder inDialog(Finder finder) =>
      find.descendant(of: find.byType(CoolDialog), matching: finder);

  /// Two projects: one with an environment, one without.
  FakeCoolify small() => FakeCoolify({
    'GET /projects': (_) => FakeCoolify.json([
      {'id': 1, 'uuid': 'p1', 'name': 'Shop'},
      {'id': 2, 'uuid': 'p2', 'name': 'Empty'},
    ]),
    'GET /projects/p1/environments': (_) => FakeCoolify.json([
      {'id': 10, 'name': 'production', 'uuid': 'e10', 'description': 'live'},
    ]),
    'GET /projects/p2/environments': (_) => FakeCoolify.json([]),
    'GET /resources': (_) => FakeCoolify.json([]),
  });

  Future<void> pumpSmall(WidgetTester tester, FakeCoolify coolify) async {
    await pumpRecord(tester, coolify, const Scaffold(body: ProjectsPage()));
    await settleRequests(tester);
  }

  testWidgets('says when there are no projects, or none matches', (
    tester,
  ) async {
    await pumpSmall(
      tester,
      FakeCoolify({
        'GET /projects': (_) => FakeCoolify.json([]),
        'GET /resources': (_) => FakeCoolify.json([]),
      }),
    );
    expect(find.byType(EmptyStateView), findsOneWidget);
  });

  testWidgets('project settings need a name and say when saving fails', (
    tester,
  ) async {
    final coolify = small()
      ..on(
        'PATCH /projects/*',
        (_) => FakeCoolify.json({'message': 'Name is taken.'}, 409),
      );
    await pumpSmall(tester, coolify);
    await tester.tap(find.byTooltip('Project settings').last);
    await tester.pumpAndSettle();
    final name = inDialog(find.byType(EditableText)).first;
    await tester.enterText(name, ' ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Name is required.'), findsOneWidget);
    expect(coolify.writes, isEmpty);

    await tester.enterText(name, 'Shop 2');
    await tester.tap(find.text('Save'));
    await settleRequests(tester);
    expect(
      find.descendant(
        of: find.byType(CoolDialog),
        matching: find.textContaining('Name is taken.'),
      ),
      findsOneWidget,
    );
    expect(find.byType(CoolDialog), findsOneWidget);
    await dropToasts(tester);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(CoolDialog), findsNothing);
  });

  testWidgets('a new project appears in the list', (tester) async {
    final coolify = small();
    final projects = [
      {'id': 1, 'uuid': 'p1', 'name': 'Shop'},
    ];
    coolify
      ..on('GET /projects', (_) => FakeCoolify.json(projects))
      ..on('GET /projects/p3/environments', (_) => FakeCoolify.json([]))
      ..on('POST /projects', (_) {
        projects.add({'id': 3, 'uuid': 'p3', 'name': 'Wiki'});
        return FakeCoolify.json({'uuid': 'p3'}, 201);
      });
    await pumpSmall(tester, coolify);
    await tester.tap(find.text('New project'));
    await tester.pumpAndSettle();
    await tester.enterText(inputOf('name'), 'Wiki');
    await tester.pump();
    await tester.tap(find.byKey(const Key('draft-save')));
    await settleRequests(tester);
    await settleRequests(tester);
    await dropToasts(tester);
    expect(find.byType(CreateProjectPage), findsNothing);
    expect(find.text('Wiki'), findsOneWidget);
  });

  testWidgets('"+" needs an environment and goes on with the only one', (
    tester,
  ) async {
    await pumpSmall(tester, small());
    // Sorted by name: Empty, Shop.
    await tester.tap(find.byTooltip('Add resource').first);
    await tester.pumpAndSettle();
    expect(find.text('This project has no environment yet.'), findsOneWidget);
    await dropToasts(tester);
    await tester.tap(find.byTooltip('Add resource').last);
    await tester.pumpAndSettle();
    expect(find.byType(CreateEnvironmentResourcePage), findsOneWidget);
    Navigator.of(
      tester.element(find.byType(CreateEnvironmentResourcePage)),
    ).pop(const CreatedService('s1'));
    await tester.pumpAndSettle();
    await settleRequests(tester);
    expect(find.byType(ServicePage), findsOneWidget);
    await dropToasts(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await settleRequests(tester);
    expect(find.text('Shop'), findsOneWidget);
    await dropToasts(tester);
  });

  testWidgets('"+" goes on with the environment that was picked', (
    tester,
  ) async {
    await pumpPage(tester);
    await tester.tap(find.byTooltip('Add resource').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('webseite.plus'));
    await tester.pumpAndSettle();
    final page = tester.widget<CreateEnvironmentResourcePage>(
      find.byType(CreateEnvironmentResourcePage),
    );
    expect(page.environment.uuid, 'e21');
  });

  group('the environments of a project', () {
    testWidgets('open from the project, also when they were not loaded', (
      tester,
    ) async {
      final coolify = small()
        ..on('GET /projects/p1/environments', (_) => FakeCoolify.json([], 500));
      await pumpSmall(tester, coolify);
      await dropToasts(tester);
      await tester.tap(find.text('Shop'));
      await settleRequests(tester);
      expect(find.text('Shop'), findsOneWidget);
      expect(find.byType(ShadToast), findsOneWidget);
      await dropToasts(tester);

      coolify.on(
        'GET /projects/p1/environments',
        (_) => FakeCoolify.json([
          {'id': 10, 'name': 'production', 'uuid': 'e10'},
          {'id': 11, 'name': 'staging', 'uuid': 'e11'},
        ]),
      );
      await tester.tap(find.text('Shop'));
      await settleRequests(tester);
      await tester.pumpAndSettle();
      expect(find.text('staging'), findsOneWidget);
      await tester.tap(find.text('staging'));
      await settleRequests(tester);
      await tester.pumpAndSettle();
      expect(find.byType(ProjectEnvironmentResourcesPage), findsOneWidget);
      await dropToasts(tester);
    });

    testWidgets('can be added, with a name', (tester) async {
      final coolify = small()
        ..on(
          'POST /projects/p2/environments',
          (_) => FakeCoolify.json({'message': 'Name is taken.'}, 409),
        );
      await pumpSmall(tester, coolify);
      await tester.tap(find.text('Empty'));
      await tester.pumpAndSettle();
      await settleRequests(tester);
      expect(find.text('No environments found.'), findsOneWidget);

      final add = find.byIcon(LucideIcons.plus).last;
      await tester.tap(add);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Name is required.'), findsOneWidget);

      final name = inDialog(find.byType(EditableText));
      await tester.enterText(name, 'staging');
      await tester.tap(find.text('Save'));
      await settleRequests(tester);
      expect(find.textContaining('Name is taken.'), findsOneWidget);
      await dropToasts(tester);

      coolify
        ..on(
          'POST /projects/p2/environments',
          (_) => FakeCoolify.json({'uuid': 'e12'}, 201),
        )
        ..on(
          'GET /projects/p2/environments',
          (_) => FakeCoolify.json([
            {'id': 12, 'name': 'staging', 'uuid': 'e12'},
          ]),
        );
      await tester.showKeyboard(name);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settleRequests(tester);
      await settleRequests(tester);
      await tester.pumpAndSettle();
      expect(coolify.lastBody('POST /projects/p2/environments'), {
        'name': 'staging',
      });
      expect(find.byType(CoolDialog), findsNothing);
      expect(find.text('staging'), findsOneWidget);
      await dropToasts(tester);
    });
  });

  testWidgets('says when the environments do not load after adding one', (
    tester,
  ) async {
    final coolify = small();
    await pumpSmall(tester, coolify);
    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    coolify.on('POST /projects/p1/environments', (_) {
      coolify.on(
        'GET /projects/p1/environments',
        (_) => FakeCoolify.json({'message': 'down'}, 500),
      );
      return FakeCoolify.json({'uuid': 'e11'}, 201);
    });
    await tester.tap(find.byIcon(LucideIcons.plus).last);
    await tester.pumpAndSettle();
    await tester.enterText(inDialog(find.byType(EditableText)).first, 'stage');
    await tester.tap(inDialog(find.text('Save')));
    await settleRequests(tester);
    await settleRequests(tester);
    expect(find.text('Retry'), findsOneWidget);
    await dropToasts(tester);
    final answer = Completer<void>();
    coolify.on('GET /projects/p1/environments', (_) async {
      await answer.future;
      return FakeCoolify.json([
        {'id': 11, 'name': 'stage', 'uuid': 'e11'},
      ]);
    });
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(LoadingStateView), findsOneWidget);
    answer.complete();
    await settleRequests(tester);
    expect(find.text('stage'), findsOneWidget);
  });
}
