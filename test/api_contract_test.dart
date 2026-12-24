import 'dart:convert';
import 'dart:io';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/pages/databases/create_database.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/keys_tokens/index.dart';
import 'package:coolify_mobile/pages/projects/create_project_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:coolify_sdk/src/api_changes.g.dart';

import 'support/api_contract.dart';
import 'support/api_spec_gaps.dart';
import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

/// Every test checks its requests against Coolify's published spec (see
/// [ApiContract]). These cover what no other test sends.
void main() {
  final contract = ApiContract.current!;

  http.Request request(String method, String path, [Object? body]) =>
      http.Request(method, Uri.parse('https://coolify.test/api/v1$path'))
        ..body = body == null ? '' : jsonEncode(body);

  // Such as `/servers/{uuid}` against `/servers/{server_uuid}`.
  String shape(String method, String path) =>
      '$method ${path.replaceAll(RegExp(r'\{\w+\}'), '{}')}';

  test('Coolify has every endpoint of the generated client the app calls', () {
    final fields = {
      for (final match
          in RegExp(
            r'^    (\w+) = (\w+Api)\(client\);',
            multiLine: true,
          ).allMatches(
            File(
              'packages/coolify_sdk/lib/src/coolify_api.dart',
            ).readAsStringSync(),
          ))
        match[1]!: match[2]!,
    };
    expect(fields, isNotEmpty);

    // Class and method of the client -> its endpoint.
    final endpoints = <(String, String), String>{};
    final method = RegExp(
      r"Future<Response> (\w+)WithHttpInfo\(.*?path = r'([^']+)'.*?"
      r"'(GET|POST|PUT|PATCH|DELETE)'",
      dotAll: true,
    );
    for (final file in _dartFiles('packages/coolify_api/lib/api')) {
      final source = file.readAsStringSync();
      final name = RegExp(r'^class (\w+)', multiLine: true).firstMatch(source);
      for (final match in method.allMatches(source)) {
        endpoints[(name![1]!, match[1]!)] = shape(match[3]!, match[2]!);
      }
    }

    final call = RegExp('\\b(${fields.keys.join('|')})\\s*\\.\\s*(\\w+)');
    final used = {
      for (final file in _dartFiles('lib'))
        for (final match in call.allMatches(file.readAsStringSync()))
          ?endpoints[(
            fields[match[1]]!,
            match[2]!.replaceFirst('WithHttpInfo', ''),
          )],
    };
    expect(used.length, greaterThan(50), reason: 'The search found too little');

    final known = {
      for (final operation in contract.operations)
        shape(operation.method, operation.path),
    };
    expect(used.difference(known), isEmpty);

    // In every release as well, or the SDK knows since when.
    for (final version in knownReleases) {
      final server = CoolifyServer(CoolifyVersion.parse(version));
      final there = {
        for (final operation in ApiContract.release(version).operations)
          shape(operation.method, operation.path),
      };
      for (final endpoint in used) {
        final [method, path] = endpoint.split(' ');
        expect(
          server.has(method, path),
          there.contains(endpoint),
          reason: '$endpoint in $version',
        );
      }
    }
  });

  test('the spec still has every gap we allow', () {
    final closed = <String>[];
    for (final MapEntry(key: name, value: gaps) in apiSpecGaps.entries) {
      final operation = contract.operations.firstWhere((o) => o.name == name);
      final properties = operation.bodySchema?['properties'] as Map?;
      final required = operation.bodySchema?['required'] as List? ?? const [];
      for (final gap in gaps) {
        final [field, problem] = gap.split(': ');
        final property = properties?[field] as Map?;
        final open = switch (problem) {
          'unknown field' => property == null,
          'must not be null' =>
            property != null && property['nullable'] != true,
          'required, but missing' => required.contains(field),
          _ => throw StateError('Unknown kind of gap: $gap'),
        };
        if (!open) closed.add('$name: $gap');
      }
    }
    for (final path in unlistedEndpoints) {
      if (contract.operations.any((o) => o.path == path)) closed.add(path);
    }
    expect(closed, isEmpty, reason: 'Remove these, also from API_GAPS.md');
  });

  test('finds what the spec does not allow', () {
    List<String> problems(String method, String path, [Object? body]) =>
        contract.problemsOf(request(method, path, body));

    expect(problems('GET', '/servers'), isEmpty);
    expect(problems('GET', '/nowhere'), hasLength(1));
    expect(problems('GET', '/servers?colour=red'), hasLength(1));
    expect(problems('PATCH', '/projects/p1', {'name': 'x'}), isEmpty);
    expect(problems('PATCH', '/projects/p1', {'name': 1}), hasLength(1));
    expect(problems('PATCH', '/projects/p1', {'nome': 'x'}), hasLength(1));
    expect(problems('PATCH', '/projects/p1', {'name': null}), hasLength(1));
    // Without the required fields.
    expect(problems('POST', '/applications/public', {}), isNotEmpty);
  });

  group('sends what the spec allows:', () {
    late FakeCoolify coolify;

    setUp(() {
      coolify = FakeCoolify(
        const {},
        (_) => FakeCoolify.json({'uuid': 'new', 'name': 'old', 'logs': ''}),
      );
    });

    for (final type in DatabaseServiceType.values) {
      test('create ${type.name}', () async {
        final images = databaseImages[type];
        await createDatabase(coolify.api, type, {
          'project_uuid': 'p1',
          'environment_uuid': 'e1',
          'environment_name': 'production',
          'server_uuid': 's1',
          'destination_uuid': 'd1',
          if (images != null) 'image': images.first.$1,
        });
        expect(coolify.writes, hasLength(1));
      });
    }

    test('environment and logs', () async {
      await coolify.api.projects.createEnvironment(
        'p1',
        CreateEnvironmentRequest(name: 'staging'),
      );
      await coolify.api.applications.getApplicationLogsByUuid(
        'a1',
        lines: '500',
      );
      expect(coolify.requests, hasLength(2));
    });

    testWidgets('project', (tester) async {
      await pumpRecord(tester, coolify, const CreateProjectPage());
      await tester.enterText(inputOf('name'), 'shop');
      await tester.tap(find.text('Create project'));
      await settleRequests(tester);
      expect(coolify.sent('POST /projects'), hasLength(1));
      await dropToasts(tester);
    });

    for (final uuid in [null, 'k1']) {
      testWidgets(uuid == null ? 'new key' : 'changed key', (tester) async {
        await pumpRecord(tester, coolify, PrivateKeyEditorPage(uuid: uuid));
        await tester.enterText(inputOf('name'), 'deploy');
        if (uuid == null) {
          await tester.enterText(inputOf('private_key'), 'not a real key');
        }
        await tester.pump();
        await tester.pump();
        await tester.tap(find.byKey(const Key('draft-save')));
        await settleRequests(tester);
        expect(coolify.writes, hasLength(1));
        await dropToasts(tester);
      });
    }
  });
}

Iterable<File> _dartFiles(String folder) => Directory(folder)
    .listSync(recursive: true)
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'));
