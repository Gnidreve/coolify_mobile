import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/core/utils/coolify_labels.dart';
import 'package:coolify_mobile/core/utils/draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Draft draft({Map<String, Object?> initial = const {}}) => Draft(const [
    DraftField('name', DraftType.text, blank: Blank.error),
    DraftField('description', DraftType.text),
    DraftField('public_port', DraftType.integer),
    DraftField('is_public', DraftType.boolean),
    DraftField('image', DraftType.text, blank: Blank.omit),
    DraftField('compose_domains', DraftType.jsonList),
  ], initial: initial);

  group('editing', () {
    test('nothing changed, nothing sent', () {
      final d = draft(initial: {'name': 'web', 'public_port': 5432});
      expect(d.isDirty, isFalse);
      expect(d.changeSet().isEmpty, isTrue);
    });

    test('sends only the fields that changed, typed', () {
      final d = draft(initial: {'name': 'web', 'public_port': 5432});
      d['name'] = ' api ';
      d['public_port'] = '6000';
      d['is_public'] = true;
      final set = d.changeSet();
      expect(set.isValid, isTrue);
      expect(set.body, {'name': 'api', 'public_port': 6000, 'is_public': true});
      expect(d.changedKeys, ['name', 'public_port', 'is_public']);
    });

    test('blanks around a value are not a change', () {
      final d = draft(initial: {'name': 'web'});
      d['name'] = '  web ';
      expect(d.isDirty, isFalse);
    });

    test('emptying a field clears it, an empty number is null and not 0', () {
      final d = draft(initial: {'description': 'old', 'public_port': 5432});
      d['description'] = '';
      d['public_port'] = '  ';
      final set = d.changeSet();
      expect(set.isValid, isTrue);
      expect(set.body, {'description': null, 'public_port': null});
      expect(set.body.containsKey('public_port'), isTrue);
    });

    test('an empty required field is an error with the label', () {
      final d = draft(initial: {'name': 'web'});
      d['name'] = '';
      final set = d.changeSet();
      expect(set.isValid, isFalse);
      expect(set.errors.single.key, 'name');
      expect(set.message, 'Name must not be empty.');
    });

    test('a field marked omit is never sent empty', () {
      final d = draft(initial: {'image': 'redis:7'});
      d['image'] = '';
      expect(d.isDirty, isTrue);
      expect(d.changeSet().body, isEmpty);
    });

    test('a number that is none is an error, not 0', () {
      final d = draft();
      d['public_port'] = '12ab';
      final set = d.changeSet();
      expect(set.errors.single.message, 'Public port must be a whole number.');
      expect(set.body, isEmpty);
    });

    test('collects every error, not only the first', () {
      final d = draft(initial: {'name': 'web'});
      d['name'] = '';
      d['public_port'] = 'x';
      expect(d.changeSet().errors.map((e) => e.key), ['name', 'public_port']);
    });

    test('a boolean back to its old value is not a change', () {
      final d = draft(initial: {'is_public': true});
      d['is_public'] = false;
      expect(d.isChanged('is_public'), isTrue);
      d['is_public'] = true;
      expect(d.isDirty, isFalse);
    });

    test('numbers and flags from JSON become text and bool', () {
      final d = draft(initial: {'public_port': 5432, 'is_public': 1});
      expect(d['public_port'], '5432');
      expect(d['is_public'], true);
      expect(d.isDirty, isFalse);
    });

    test('json lists are parsed; emptied while editing is an empty list', () {
      final d = draft(initial: {'compose_domains': '[{"name":"web"}]'});
      d['compose_domains'] = '[{"name":"web","domain":"https://a.com"}]';
      expect(d.changeSet().body['compose_domains'], [
        {'name': 'web', 'domain': 'https://a.com'},
      ]);
      d['compose_domains'] = '';
      expect(d.changeSet().body, {'compose_domains': <Object>[]});
    });

    test('invalid json lists are errors', () {
      final d = draft();
      d['compose_domains'] = '{oops';
      expect(d.changeSet().message, 'Compose domains must be valid JSON.');
      d['compose_domains'] = '{"a":1}';
      expect(
        d.changeSet().message,
        'Compose domains must be a JSON array of objects.',
      );
      d['compose_domains'] = '[1]';
      expect(d.changeSet().isValid, isFalse);
    });

    test('rebase makes what was sent the new baseline', () {
      final d = draft(initial: {'name': 'web'});
      d['name'] = 'api';
      final sent = d.values;
      d['name'] = 'typed later';
      d.rebase(sent);
      expect(d.isDirty, isTrue);
      d['name'] = 'api';
      expect(d.isDirty, isFalse);
      d['name'] = 'web';
      expect(d.changeSet().body, {'name': 'web'});
    });

    test('load replaces both the baseline and the edits', () {
      final d = draft(initial: {'name': 'web'});
      d['name'] = 'api';
      d.load({'name': 'from-server', 'description': 'd'});
      expect(d['name'], 'from-server');
      expect(d['public_port'], '');
      expect(d.isDirty, isFalse);
    });
  });

  group('creating', () {
    test('sends what was filled in and leaves empty fields out', () {
      final d = draft();
      d['name'] = 'db';
      d['public_port'] = '';
      final set = d.changeSet(creating: true);
      expect(set.isValid, isTrue);
      expect(set.body, {'name': 'db', 'is_public': false});
    });

    test('an empty required field is still an error', () {
      final set = draft().changeSet(creating: true);
      expect(set.message, 'Name must not be empty.');
    });

    test('only the visible fields are sent; fixed values are added', () {
      final d = draft();
      d['name'] = 'db';
      d['description'] = 'hidden for this type';
      final set = d.changeSet(
        creating: true,
        only: {'name', 'is_public'},
        fixed: {'server_uuid': 's1'},
      );
      expect(set.body, {'name': 'db', 'is_public': false, 'server_uuid': 's1'});
    });

    test('a field with a default is sent even though it was not edited', () {
      final d = draft(initial: {'name': 'from-default'});
      expect(d.changeSet(creating: true).body['name'], 'from-default');
    });
  });

  test('a key that is not a field is a mistake, not a silent no-op', () {
    expect(() => draft()['nme'] = 'x', throwsArgumentError);
    expect(() => draft()['nme'], throwsArgumentError);
  });

  test('labelFor reads like the labels of Coolify', () {
    expect(labelFor('build_pack'), 'Build strategy');
    expect(labelFor('name'), 'Name');
  });

  group('requestFromMap with explicitNulls', () {
    JsonMap toJson(CreateProjectRequest r) => r.toJson();

    test('keeps a cleared field as null in the body that is sent', () {
      final request = requestFromMap(
        {'name': 'p', 'description': null},
        CreateProjectRequest.fromJson,
        toJson,
        explicitNulls: true,
      );
      expect(intendedBodies[request], {'name': 'p', 'description': null});
    });

    test('still drops nulls by default', () {
      final request = requestFromMap(
        {'name': 'p', 'description': null},
        CreateProjectRequest.fromJson,
        toJson,
      );
      expect(intendedBodies[request], {'name': 'p'});
    });

    test('a null for an unknown key is refused too', () {
      expect(
        () => requestFromMap(
          {'colour': null},
          CreateProjectRequest.fromJson,
          toJson,
          explicitNulls: true,
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('colour'),
          ),
        ),
      );
    });
  });

  test('base64 text is edited plain, sent encoded and cannot be cleared', () {
    final draft = Draft(
      const [DraftField('mysql_conf', DraftType.base64Text)],
      initial: {'mysql_conf': '[mysqld]'},
    );
    expect(draft.text('mysql_conf'), '[mysqld]');
    expect(draft.changeSet().isEmpty, isTrue);

    draft['mysql_conf'] = '[mysqld]\nport=1';
    expect(draft.changeSet().body, {'mysql_conf': 'W215c3FsZF0KcG9ydD0x'});

    draft['mysql_conf'] = '';
    expect(draft.changeSet().isValid, isFalse);
    // A new database simply has none.
    expect(draft.changeSet(creating: true).isValid, isTrue);
    expect(draft.changeSet(creating: true).body, isEmpty);
  });

  test('flags come in every form, errors read as their message', () {
    for (final (value, on) in [('1', true), ('TRUE', true), ('0', false)]) {
      expect(draft(initial: {'is_public': value}).flag('is_public'), on);
    }
    expect(
      '${const DraftError('name', 'Name must not be empty.')}',
      'Name must not be empty.',
    );
  });
}
