import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/environment_variables.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  late FakeCoolify coolify;

  Map<String, Object?> variable(
    String key, {
    Object? value = 'v',
    bool preview = false,
    bool locked = false,
    bool readable = true,
  }) => {
    'uuid': 'uuid-$key',
    'key': key,
    if (readable && !locked) 'value': value,
    'comment': null,
    'is_preview': preview,
    'is_shown_once': locked,
    'is_literal': false,
    'is_multiline': false,
    'is_buildtime': true,
    'is_runtime': true,
  };

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pump(
    WidgetTester tester,
    List<Map<String, Object?>> variables, {
    OwnerKind kind = OwnerKind.application,
    Set<String> credentials = const {},
  }) async {
    final path = '/${kind.path}/r1/envs';
    coolify = FakeCoolify({
      'GET $path': (_) => FakeCoolify.json(variables),
      'POST $path': (_) => FakeCoolify.json({'uuid': 'new'}, 201),
      'PATCH $path': (_) => FakeCoolify.json({'uuid': 'x'}, 201),
      'DELETE $path/*': (_) => FakeCoolify.json({'message': 'deleted'}),
    });
    tester.view.physicalSize = const Size(1236, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      coolify.scope(
        ShadApp(
          theme: buildLightTheme(),
          builder: (context, child) => ShadSonner(child: child!),
          home: Scaffold(
            body: SingleChildScrollView(
              child: EnvironmentVariablesSection(
                owner: (kind: kind, uuid: 'r1'),
                credentials: credentials,
              ),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Finder input(String id) => find.descendant(
    of: find.byWidgetPredicate((w) => w is ShadInputFormField && w.id == id),
    matching: find.byType(EditableText),
  );

  Future<void> open(WidgetTester tester, String key) async {
    await tester.tap(find.text(key));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('record-save')));
    await settle(tester);
  }

  Object? sentBody() => jsonDecode(coolify.writes.single.body);

  Future<void> dropToasts(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 10));

  testWidgets('adds a variable with the defaults of Coolify', (tester) async {
    await pump(tester, [variable('OLD')]);
    await tester.tap(find.byKey(const Key('env-add')));
    await tester.pumpAndSettle();
    await tester.enterText(input('env_key'), ' NEW ');
    await tester.enterText(input('env_value'), ' spaced ');
    await save(tester);

    expect(coolify.writes.single.method, 'POST');
    expect(sentBody(), {
      'key': 'NEW',
      'value': ' spaced ',
      'is_multiline': false,
      'is_literal': false,
      'is_buildtime': true,
      'is_runtime': true,
    });
    expect(find.text('NEW added. Redeploy to apply.'), findsOneWidget);
    expect(coolify.sent('GET /applications/r1/envs'), hasLength(2));
    await dropToasts(tester);
  });

  testWidgets('refuses bad and taken names before asking the API', (
    tester,
  ) async {
    await pump(tester, [variable('OLD')]);
    await tester.tap(find.byKey(const Key('env-add')));
    await tester.pumpAndSettle();
    await tester.enterText(input('env_key'), '1-BAD');
    await save(tester);
    expect(find.textContaining('must not start'), findsOneWidget);
    await tester.enterText(input('env_key'), 'OLD');
    await save(tester);
    expect(find.text('OLD already exists.'), findsOneWidget);
    expect(coolify.writes, isEmpty);
  });

  testWidgets('sends only what changed, with the value untouched', (
    tester,
  ) async {
    await pump(tester, [variable('KEY', value: 'a\nb\n')]);
    await open(tester, 'KEY');
    expect(input('env_value'), findsNothing);
    await tester.tap(find.byTooltip('Show value'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(input('env_value')).controller.text,
      'a\nb\n',
    );
    await tester.tap(find.text('Literal'));
    await tester.tap(find.byKey(const Key('is_buildtime')));
    await tester.pumpAndSettle();
    expect(find.text('Not available during build'), findsOneWidget);
    await save(tester);
    expect(sentBody(), {
      'key': 'KEY',
      'is_literal': true,
      'is_buildtime': false,
    });
    await dropToasts(tester);
  });

  testWidgets('nothing changed sends nothing', (tester) async {
    await pump(tester, [variable('KEY')]);
    await open(tester, 'KEY');
    await save(tester);
    expect(coolify.writes, isEmpty);
    expect(find.byKey(const Key('record-save')), findsNothing);
  });

  testWidgets('preview variables are apart and named as such', (tester) async {
    await pump(tester, [variable('PROD'), variable('PREV', preview: true)]);
    expect(find.text('PREV'), findsNothing);
    await tester.tap(find.text('Preview deployments'));
    await tester.pumpAndSettle();
    expect(find.text('PROD'), findsNothing);

    await open(tester, 'PREV');
    await tester.tap(find.byTooltip('Show value'));
    await tester.pumpAndSettle();
    await tester.enterText(input('env_value'), 'x');
    await save(tester);
    expect(sentBody(), {'key': 'PREV', 'is_preview': true, 'value': 'x'});
    await dropToasts(tester);
  });

  testWidgets('a locked value is kept unless replaced', (tester) async {
    await pump(tester, [variable('SECRET', locked: true)]);
    expect(find.textContaining('read:sensitive'), findsNothing);
    await open(tester, 'SECRET');
    expect(find.textContaining('Locked:'), findsOneWidget);
    expect(find.byTooltip('Lock variable'), findsNothing);
    await tester.enterText(input('env_comment'), 'note');
    await save(tester);
    expect(sentBody(), {'key': 'SECRET', 'comment': 'note'});
    await dropToasts(tester);
  });

  testWidgets('says when the token may not read values', (tester) async {
    await pump(tester, [variable('KEY', readable: false)]);
    expect(find.textContaining('read:sensitive'), findsOneWidget);
    await open(tester, 'KEY');
    await tester.enterText(input('env_value'), 'new');
    await save(tester);
    expect(sentBody(), {'key': 'KEY', 'value': 'new'});
    await dropToasts(tester);
  });

  testWidgets('locking and deleting ask first', (tester) async {
    await pump(tester, [variable('KEY')]);
    await open(tester, 'KEY');
    await tester.tap(find.byTooltip('Lock variable'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(coolify.writes, isEmpty);

    await tester.tap(find.byTooltip('Lock variable'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ShadButton, 'Lock'));
    await settle(tester);
    expect(sentBody(), {'key': 'KEY', 'is_shown_once': true});

    await dropToasts(tester);
    await open(tester, 'KEY');
    await tester.tap(find.byTooltip('Delete variable'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ShadButton, 'Delete variable'));
    await settle(tester);
    expect(coolify.writes.last.method, 'DELETE');
    expect(coolify.writes.last.url.path, endsWith('/envs/uuid-KEY'));
    await dropToasts(tester);
  });

  testWidgets('what Coolify manages is read-only', (tester) async {
    await pump(tester, [variable('SERVICE_URL_WEB')]);
    await open(tester, 'SERVICE_URL_WEB');
    expect(find.byKey(const Key('record-save')), findsNothing);
    expect(find.byTooltip('Delete variable'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Close'), findsNothing);
  });

  testWidgets('a refusal stays in the dialog with what was typed', (
    tester,
  ) async {
    await pump(tester, [variable('KEY')]);
    coolify.on(
      'POST /applications/r1/envs',
      (_) => FakeCoolify.json({'message': 'No permission.'}, 403),
    );
    await tester.tap(find.byKey(const Key('env-add')));
    await tester.pumpAndSettle();
    await tester.enterText(input('env_key'), 'NEW');
    await save(tester);
    expect(find.text('No permission.'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
  });

  testWidgets('databases and services have no stages', (tester) async {
    for (final kind in [OwnerKind.database, OwnerKind.service]) {
      await tester.pumpWidget(const SizedBox());
      await pump(tester, [variable('KEY')], kind: kind);
      expect(find.text('Preview deployments'), findsNothing);
      await tester.tap(find.byKey(const Key('env-add')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('is_buildtime')), findsNothing);
      await tester.enterText(input('env_key'), 'NEW');
      await save(tester);
      expect(sentBody(), {
        'key': 'NEW',
        'value': '',
        'is_multiline': false,
        'is_literal': false,
      });
      expect(find.text('NEW added. Restart to apply.'), findsOneWidget);
      await dropToasts(tester);
    }
  });

  testWidgets('a credential cannot be emptied', (tester) async {
    await pump(
      tester,
      [variable('REDIS_PASSWORD')],
      kind: OwnerKind.database,
      credentials: {'REDIS_PASSWORD'},
    );
    await open(tester, 'REDIS_PASSWORD');
    expect(find.byKey(const Key('is_literal')), findsNothing);
    await tester.tap(find.byTooltip('Show value'));
    await tester.pumpAndSettle();
    await tester.enterText(input('env_value'), '');
    await save(tester);
    expect(find.text('REDIS_PASSWORD must not be empty.'), findsOneWidget);
    expect(coolify.writes, isEmpty);
  });

  testWidgets('long lists can be searched', (tester) async {
    await pump(tester, [for (var i = 0; i < 9; i++) variable('KEY_$i')]);
    await tester.enterText(find.byKey(const Key('env-search')), 'key_7');
    await tester.pumpAndSettle();
    expect(find.text('KEY_7'), findsOneWidget);
    expect(find.text('KEY_1'), findsNothing);
  });

  testWidgets('search says when nothing fits, a missing value is marked', (
    tester,
  ) async {
    await pump(tester, [
      for (var i = 0; i < 9; i++) variable('KEY_$i'),
      {...variable('NEEDED', value: ''), 'is_really_required': true},
    ]);
    expect(find.text('Required'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'other');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
  });

  testWidgets('a tap on the hidden value shows it', (tester) async {
    await pump(tester, [variable('OLD', value: 'secret')]);
    await open(tester, 'OLD');
    expect(input('env_value'), findsNothing);
    await tester.tap(input('env_obscured'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(input('env_value')).controller.text,
      'secret',
    );
  });
}
