import 'dart:async';

import 'package:coolify_mobile/core/utils/draft.dart';
import 'package:coolify_mobile/core/utils/draft_editor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const fields = [
    DraftField('name', DraftType.text, blank: Blank.error),
    DraftField('note', DraftType.text),
    DraftField('on', DraftType.boolean),
  ];
  late DraftEditor draft;
  setUp(() => draft = DraftEditor(fields, initial: {'name': 'a', 'note': 'n'}));

  Future<bool> ok(Map<String, dynamic> _) async => true;

  test('inputs and values follow each other', () {
    var told = 0;
    draft.addListener(() => told++);
    draft.controller('name').text = 'typed';
    expect(draft.text('name'), 'typed');
    draft['name'] = 'set';
    expect(draft.controller('name').text, 'set');
    draft.reset();
    expect(draft.controller('name').text, 'a');
    expect(told, 3);
  });

  test('sends only the edits and takes over the answer', () async {
    draft['name'] = 'B';
    Map<String, dynamic>? body;
    final result = await draft.save(
      send: (b) async {
        body = b;
        expect(draft.saving, isTrue);
        return true;
      },
      // The instance may store it differently.
      reload: () async =>
          draft.report({'name': 'b', 'note': 'new', 'on': true}),
    );
    expect(result.outcome, SaveOutcome.saved);
    expect(body, {'name': 'B'});
    expect(draft.values, {'name': 'b', 'note': 'new', 'on': true});
    expect((draft.isDirty, draft.saving), (false, false));
  });

  for (final reload in <String, Future<void> Function()?>{
    'fails': () async => throw Exception('down'),
    'is not there': null,
  }.entries) {
    test('what was saved stays when the reload ${reload.key}', () async {
      draft['name'] = 'b';
      final result = await draft.save(send: ok, reload: reload.value);
      expect(result.outcome.isSaved, isTrue);
      expect(result.outcome == SaveOutcome.savedUnread, reload.value != null);
      expect(draft.text('name'), 'b');
      expect(draft.isDirty, isFalse);
    });
  }

  for (final reloads in [true, false]) {
    test('typing meanwhile is the next edit, reload: $reloads', () async {
      final answer = Completer<bool>();
      draft['name'] = 'b';
      final saved = draft.save(
        send: (_) => answer.future,
        reload: reloads
            ? () async => draft.report({'name': 'b', 'note': 'n'})
            : null,
      );
      draft.controller('name').text = 'bc';
      draft['note'] = 'more';
      answer.complete(true);
      await saved;
      expect(draft.changeSet().body, {'name': 'bc', 'note': 'more'});
    });
  }

  test('edits stay when it was not saved', () async {
    draft['name'] = '';
    var sent = 0;
    Future<bool> count(Map<String, dynamic> _) async {
      sent++;
      return false;
    }

    final refused = await draft.save(send: count);
    expect(refused.outcome, SaveOutcome.refused);
    expect(refused.message, contains('must not be empty'));
    expect(sent, 0);

    draft['name'] = 'b';
    expect((await draft.save(send: count)).outcome, SaveOutcome.cancelled);
    final failed = await draft.save(send: (_) async => throw Exception('no'));
    expect(failed.outcome, SaveOutcome.failed);
    expect(draft.changeSet().body, {'name': 'b'});

    draft.reset();
    expect((await draft.save(send: count)).outcome, SaveOutcome.unchanged);
  });

  test('a second save waits for the first', () async {
    final answer = Completer<bool>();
    draft['name'] = 'b';
    final first = draft.save(send: (_) => answer.future);
    expect((await draft.save(send: ok)).outcome, SaveOutcome.cancelled);
    answer.complete(true);
    expect((await first).outcome, SaveOutcome.saved);
  });

  test('a page that closed meanwhile is no problem', () async {
    final answer = Completer<bool>();
    draft['name'] = 'b';
    final saved = draft.save(send: (_) => answer.future);
    draft.dispose();
    answer.complete(true);
    expect((await saved).outcome, SaveOutcome.saved);
  });

  testWidgets('fields can come and go with what the instance has', (
    tester,
  ) async {
    draft['note'] = 'mine';
    draft.report(
      {'note': 'theirs', 'web': 'x'},
      fields: const [
        DraftField('note', DraftType.text),
        DraftField('web', DraftType.text),
      ],
    );
    expect(draft.values, {'note': 'mine', 'web': 'x'});
    expect(draft.changedKeys, ['note']);
    expect(draft.controller('web').text, 'x');
    expect(() => draft.controller('name'), throwsArgumentError);
    await tester.pump();
  });
}
