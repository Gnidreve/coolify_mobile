import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/scheduled_tasks.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

void main() {
  late FakeCoolify coolify;
  late List<Map<String, Object?>> runs;

  const path = '/applications/a1/scheduled-tasks';
  const task = {
    'uuid': 't1',
    'name': 'Cleanup',
    'command': 'php artisan cleanup',
    'frequency': 'daily',
    'container': null,
    'timeout': 300,
    'use_shell': true,
    'enabled': true,
    'disabled_reason': null,
  };

  Map<String, Object?> run(String uuid, String status) => {
    'uuid': uuid,
    'status': status,
    'message': 'output of $uuid',
    'duration': status == 'running' ? null : '2.5',
    'created_at': '2026-01-01T00:00:00Z',
  };

  Future<void> pump(
    WidgetTester tester, {
    Map<String, Object?> task = task,
    List<String>? containers,
  }) async {
    coolify = FakeCoolify({
      'GET $path': (_) => FakeCoolify.json([task]),
      'POST $path': (_) => FakeCoolify.json(task, 201),
      'PATCH $path/*': (request) => FakeCoolify.json({
        ...task,
        ...jsonDecode(request.body) as Map<String, dynamic>,
      }),
      'DELETE $path/*': (_) => FakeCoolify.json({'message': 'ok'}),
      'GET $path/*/executions': (_) => FakeCoolify.json(runs),
      'POST $path/*/execute': (_) => FakeCoolify.json({'message': 'queued'}),
    });
    await pumpRecord(
      tester,
      coolify,
      Scaffold(
        body: SingleChildScrollView(
          child: ScheduledTasksSection(
            owner: (kind: OwnerKind.application, uuid: 'a1'),
            containers: containers,
          ),
        ),
      ),
    );
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('Cleanup'));
    await tester.pumpAndSettle();
    await settleRequests(tester);
  }

  Future<void> save(WidgetTester tester) async {
    await tester.pump();
    await tester.tap(find.byKey(const Key('draft-save')));
    await settleRequests(tester);
  }

  Object? sent() => jsonDecode(coolify.writes.single.body);

  setUp(() => runs = []);

  testWidgets('adds a task with the defaults of Coolify', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('task-add')));
    await tester.pumpAndSettle();
    await save(tester);
    expect(find.textContaining('Schedule must not be empty.'), findsOneWidget);
    expect(coolify.writes, isEmpty);
    await dropToasts(tester);

    await tester.enterText(inputOf('name'), 'New');
    await tester.enterText(inputOf('command'), 'ls');
    await tester.tap(find.text('hourly'));
    await save(tester);
    expect(sent(), {
      'name': 'New',
      'command': 'ls',
      'frequency': 'hourly',
      'timeout': 300,
      'use_shell': true,
      'enabled': true,
    });
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('draft-save')), findsNothing);
    expect(coolify.sent('GET $path'), hasLength(2));
    await dropToasts(tester);
  });

  testWidgets('several containers: one has to be chosen', (tester) async {
    await pump(tester, containers: ['web', 'worker']);
    await tester.tap(find.byKey(const Key('task-add')));
    await tester.pumpAndSettle();
    await tester.enterText(inputOf('name'), 'New');
    await tester.enterText(inputOf('command'), 'ls');
    await tester.enterText(inputOf('frequency'), 'daily');
    await save(tester);
    expect(find.text('Container must not be empty.'), findsOneWidget);
    await dropToasts(tester);

    await tester.tap(find.byKey(const Key('task-container')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('worker').last);
    await tester.pumpAndSettle();
    await save(tester);
    expect(sent(), containsPair('container', 'worker'));
    await dropToasts(tester);
  });

  testWidgets('sends only what changed and stays open', (tester) async {
    await pump(tester);
    await open(tester);
    await tester.tap(find.byKey(const Key('enabled')));
    await save(tester);
    expect(sent(), {'enabled': false});
    expect(find.text('Task saved.'), findsOneWidget);
    expect(find.byKey(const Key('draft-save')), findsNothing);
    await dropToasts(tester);
  });

  testWidgets('a hidden command is kept', (tester) async {
    await pump(tester, task: {...task}..remove('command'));
    await open(tester);
    expect(find.textContaining('read:sensitive'), findsOneWidget);
    await tester.enterText(inputOf('timeout'), '60');
    await save(tester);
    expect(sent(), {'timeout': 60});
    await dropToasts(tester);
  });

  testWidgets('says why Coolify turned a task off', (tester) async {
    await pump(
      tester,
      task: {...task, 'enabled': false, 'disabled_reason': 'It failed.'},
    );
    expect(find.text('Disabled'), findsOneWidget);
    await open(tester);
    expect(find.textContaining('It failed. Fix the task'), findsOneWidget);
  });

  testWidgets('follows a run it started until it is done', (tester) async {
    await pump(tester);
    await open(tester);
    expect(find.text('No executions yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('task-execute')));
    await settleRequests(tester);
    expect(coolify.writes.single.url.path, endsWith('/t1/execute'));

    runs = [run('r1', 'running')];
    await tester.pump(const Duration(seconds: 3));
    await settleRequests(tester);
    expect(find.text('Running'), findsOneWidget);

    runs = [run('r1', 'success')];
    await tester.pump(const Duration(seconds: 3));
    await settleRequests(tester);
    expect(find.text('Success'), findsOneWidget);
    expect(find.text('2.5 s'), findsOneWidget);

    final loads = coolify.sent('GET $path/*/executions').length;
    await tester.pump(const Duration(seconds: 10));
    await settleRequests(tester);
    expect(coolify.sent('GET $path/*/executions'), hasLength(loads));

    await tester.tap(find.text('Success'));
    await tester.pumpAndSettle();
    expect(find.text('output of r1'), findsOneWidget);
  });

  testWidgets('a long history opens in parts', (tester) async {
    runs = [for (var i = 0; i < 25; i++) run('r$i', 'success')];
    await pump(tester);
    await open(tester);
    expect(find.text('Success'), findsNWidgets(20));
    await tester.ensureVisible(find.text('Show 5 more'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show 5 more'));
    await tester.pumpAndSettle();
    expect(find.text('Success'), findsNWidgets(25));
  });

  testWidgets('deleting asks first, then leaves', (tester) async {
    await pump(tester);
    await open(tester);
    await tester.tap(find.text('Delete task'));
    await tester.pumpAndSettle();
    expect(coolify.writes, isEmpty);
    await tester.tap(find.text('Delete task').last);
    await settleRequests(tester);
    await tester.pumpAndSettle();
    expect(coolify.writes.single.method, 'DELETE');
    expect(find.byKey(const Key('draft-save')), findsNothing);
    await dropToasts(tester);
  });

  testWidgets('says when the runs do not load, or an action fails', (
    tester,
  ) async {
    runs = [run('r1', 'success')];
    await pump(tester);
    coolify
      ..on('GET $path/*/executions', (_) => FakeCoolify.json({}, 500))
      ..on(
        'POST $path/*/execute',
        (_) => FakeCoolify.json({'message': 'Not running.'}, 400),
      );
    await open(tester);
    expect(find.text('Retry'), findsOneWidget);
    coolify.on('GET $path/*/executions', (_) => FakeCoolify.json(runs));
    await tester.tap(find.text('Retry'));
    await settleRequests(tester);
    expect(find.text('Retry'), findsNothing);

    await tester.tap(find.text('Execute now'));
    await settleRequests(tester);
    expect(find.textContaining('Not running.'), findsOneWidget);
    await dropToasts(tester);

    await tester.tap(find.byType(CoolListRow).last);
    await tester.pumpAndSettle();
    expect(find.textContaining('output of r1'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.x));
    await tester.pumpAndSettle();
    expect(find.textContaining('output of r1'), findsNothing);
  });
}
