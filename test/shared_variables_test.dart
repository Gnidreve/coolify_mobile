import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/environment_variables.dart';
import 'package:coolify_mobile/pages/shared_variables/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

void main() {
  late FakeCoolify coolify;

  Map<String, Object?> variable(int id, String key, {bool locked = false}) => {
    'id': id,
    'key': key,
    if (!locked) 'value': 'v$id',
    'comment': null,
    'is_shown_once': locked,
    'is_literal': false,
    'is_multiline': false,
  };

  FakeCoolify instance(
    List<Map<String, Object?>> variables, {
    String? version,
  }) => FakeCoolify(
    {
      for (final path in [
        '/team/envs',
        '/projects/*/envs',
        '/projects/*/environments/*/envs',
        '/servers/*/envs',
      ]) ...{
        'GET $path': (_) => FakeCoolify.json(variables),
        'POST $path': (_) => FakeCoolify.json({'id': 9}, 201),
        'PATCH $path/*': (_) => FakeCoolify.json(variables.first),
        'DELETE $path/*': (_) => FakeCoolify.json({'message': 'ok'}),
      },
      'GET /projects': (_) => FakeCoolify.json([
        {'id': 1, 'uuid': 'p1', 'name': 'shop'},
        {'id': 2, 'uuid': 'p2', 'name': 'empty'},
      ]),
      'GET /projects/*/environments': (r) => FakeCoolify.json([
        if (r.url.path.contains('p1'))
          {'id': 1, 'uuid': 'e1', 'name': 'production'},
      ]),
      'GET /servers': (_) => FakeCoolify.json([
        {'uuid': 's1', 'name': 'box'},
      ]),
    },
    null,
    true,
    version,
  );

  Future<void> pumpEditor(
    WidgetTester tester,
    VariableScope scope,
    List<Map<String, Object?>> variables, {
    String? version,
  }) async {
    coolify = instance(variables, version: version);
    await pumpRecord(
      tester,
      coolify,
      SharedVariablesEditorPage(title: 'Shared', scope: scope),
    );
  }

  Future<void> open(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
    await settleRequests(tester);
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('record-save')));
    await settleRequests(tester);
  }

  for (final (entry, owner, path) in [
    ('Team wide', null, '/team/envs'),
    ('Project wide', 'shop', '/projects/p1/envs'),
    ('Environment wide', 'production', '/projects/p1/environments/e1/envs'),
    ('Server wide', 'box', '/servers/s1/envs'),
  ]) {
    testWidgets('$entry leads to its variables', (tester) async {
      coolify = instance([variable(1, 'TOKEN')]);
      await pumpRecord(
        tester,
        coolify,
        const Scaffold(body: SharedVariablesPage()),
      );
      await open(tester, entry);
      if (owner != null) await open(tester, owner);
      expect(coolify.sent('GET $path'), hasLength(1));
      expect(find.text('TOKEN'), findsOneWidget);
      expect(find.byType(EnvironmentVariablesSection), findsOneWidget);
    });
  }

  testWidgets('says so when there is nothing to choose from', (tester) async {
    coolify = instance([])..on('GET /servers', (_) => FakeCoolify.json([]));
    await pumpRecord(
      tester,
      coolify,
      const Scaffold(body: SharedVariablesPage()),
    );
    await open(tester, 'Server wide');
    expect(find.text('No servers yet'), findsOneWidget);
  });

  testWidgets('a list that failed can be loaded again', (tester) async {
    coolify = instance([])
      ..on('GET /servers', (_) => FakeCoolify.json({'message': 'down'}, 500));
    await pumpRecord(
      tester,
      coolify,
      const Scaffold(body: SharedVariablesPage()),
    );
    await open(tester, 'Server wide');
    expect(find.text('down'), findsOneWidget);
    coolify.on(
      'GET /servers',
      (_) => FakeCoolify.json([
        {'uuid': 's1', 'name': 'box'},
      ]),
    );
    await open(tester, 'Retry');
    expect(find.text('box'), findsOneWidget);
  });

  testWidgets('adds one without the options only resources have', (
    tester,
  ) async {
    await pumpEditor(tester, VariableScope.team, []);
    expect(find.text('No shared variables'), findsOneWidget);
    expect(find.text('Production'), findsNothing);
    await tester.tap(find.byKey(const Key('env-add')));
    await tester.pumpAndSettle();
    expect(find.text('New Shared Variable'), findsOneWidget);
    expect(find.byKey(const Key('is_buildtime')), findsNothing);
    await tester.enterText(inputOf('env_key'), 'TOKEN');
    await tester.enterText(inputOf('env_value'), 'abc');
    await save(tester);
    expect(coolify.lastBody('POST /team/envs'), {
      'key': 'TOKEN',
      'value': 'abc',
      'is_multiline': false,
      'is_literal': false,
    });
    expect(
      find.textContaining('Redeploy the resources that use it to apply.'),
      findsOneWidget,
    );
    await dropToasts(tester);
  });

  testWidgets('renames, but not to a name in use', (tester) async {
    await pumpEditor(tester, const VariableScope.project('p1'), [
      variable(7, 'OLD'),
      variable(8, 'USED'),
    ]);
    await open(tester, 'OLD');
    expect(find.textContaining('{{project.OLD}}'), findsOneWidget);
    await tester.enterText(inputOf('env_key'), 'USED');
    await save(tester);
    expect(find.text('USED already exists.'), findsOneWidget);
    expect(coolify.writes, isEmpty);
    expect(find.textContaining('old name'), findsOneWidget);
    await tester.enterText(inputOf('env_key'), 'NEW');
    await save(tester);
    expect(coolify.lastBody('PATCH /projects/p1/envs/7'), {'key': 'NEW'});
    await dropToasts(tester);
  });

  testWidgets('locks and deletes by id', (tester) async {
    await pumpEditor(tester, VariableScope.team, [variable(7, 'TOKEN')]);
    await open(tester, 'TOKEN');
    await tester.tap(find.byTooltip('Lock variable'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ShadButton, 'Lock'));
    await settleRequests(tester);
    expect(coolify.lastBody('PATCH /team/envs/7'), {'is_shown_once': true});
    await dropToasts(tester);

    await open(tester, 'TOKEN');
    await tester.tap(find.byTooltip('Delete variable'));
    await tester.pumpAndSettle();
    expect(find.textContaining('{{team.TOKEN}} no longer'), findsOneWidget);
    await tester.tap(find.text('Delete variable'));
    await settleRequests(tester);
    expect(coolify.sent('DELETE /team/envs/7'), hasLength(1));
    await dropToasts(tester);
  });

  testWidgets('what Coolify sets about a server can only be copied', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpEditor(tester, const VariableScope.server('s1'), [
      variable(1, 'COOLIFY_SERVER_NAME'),
    ]);
    await open(tester, 'COOLIFY_SERVER_NAME');
    expect(find.textContaining('sets this variable itself'), findsOneWidget);
    expect(find.byTooltip('Delete variable'), findsNothing);
    expect(find.byTooltip('Lock variable'), findsNothing);
    expect(find.byKey(const Key('record-save')), findsNothing);
    await tester.tap(find.byIcon(LucideIcons.copy));
    await settleRequests(tester);
    expect(copied, '{{server.COOLIFY_SERVER_NAME}}');
    await dropToasts(tester);
  });

  testWidgets('an older Coolify only shows them', (tester) async {
    await pumpEditor(tester, const VariableScope.project('p1'), [
      variable(1, 'TOKEN'),
    ], version: '4.5.0');
    expect(find.text('TOKEN'), findsOneWidget);
    expect(find.textContaining('needs Coolify 4.6.0'), findsOneWidget);
    await tester.tap(find.byKey(const Key('env-add')));
    await tester.pumpAndSettle();
    expect(find.text('New Shared Variable'), findsNothing);
  });
}
