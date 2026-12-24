import 'dart:async';
import 'dart:io';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/api/api_changes.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/api_contract.dart';

CoolifyVersion v(String text) => CoolifyVersion.parse(text);

void main() {
  group('CoolifyVersion', () {
    test('sorts as Coolify releases', () {
      const inOrder = [
        '4.4.0',
        '4.7.9',
        '4.7.12',
        '4.8.0-beta.1',
        '4.8.0-rc.2',
        '4.8.0-rc.10',
        '4.8.0',
        '5.0.0',
      ];
      for (final (i, a) in inOrder.indexed) {
        for (final (j, b) in inOrder.indexed) {
          expect(v(a).compareTo(v(b)).sign, i.compareTo(j), reason: '$a $b');
        }
      }
    });

    test('a build of a fork counts as its release', () {
      expect(v('v4.7.12-fcm'), v('4.7.12'));
      expect(v('4.7.12-fcm').hashCode, v('4.7.12').hashCode);
      expect('${v('v4.7.12-fcm')}', '4.7.12-fcm');
    });

    test('refuses what is no version', () {
      for (final text in ['', 'OK', '4.7', '<html>', '4.7.x']) {
        expect(CoolifyVersion.tryParse(text), isNull, reason: text);
      }
    });
  });

  // The table says for every release exactly what its spec says.
  test('CoolifyServer knows every endpoint and field of every release', () {
    final operations = <String, Set<String>>{};
    final specs = <String, Map<String, Set<String>>>{};
    for (final version in knownReleases) {
      final spec = specs[version] = {
        for (final operation in ApiContract.release(version).operations)
          operation.name.replaceAll(RegExp(r'\{\w+\}'), '{}'): {
            ...operation.bodyFields,
            for (final name in operation.queryParameters) '?$name',
          },
      };
      spec.forEach((name, fields) => (operations[name] ??= {}).addAll(fields));
    }
    // Coolify took it before the spec had it.
    operations['PATCH /databases/{}']!.remove('instant_deploy');

    final wrong = <String>[];
    for (final MapEntry(key: version, value: spec) in specs.entries) {
      final server = CoolifyServer(v(version));
      operations.forEach((name, fields) {
        final [method, path] = name.split(' ');
        if (server.has(method, path) != spec.containsKey(name)) {
          wrong.add('$version $name');
        }
        if (!spec.containsKey(name)) return;
        for (final field in fields) {
          if (server.takes(method, path, field) !=
              spec[name]!.contains(field)) {
            wrong.add('$version $name $field');
          }
        }
      });
    }
    expect(wrong, isEmpty);
  });

  test('a server newer than known counts as the newest one', () {
    final server = CoolifyServer(v('99.0.0'));
    expect(server.isNewerThanKnown, isTrue);
    expect(server.takes('PATCH', '/servers/s1', 'public_ipv4'), isTrue);
    expect(CoolifyServer(CoolifyServer.newest).isNewerThanKnown, isFalse);
  });

  group('connect', () {
    Future<CoolifyApi> connect(
      FutureOr<http.Response> Function(http.Request) answer,
    ) => CoolifyApi.connect(
      baseUrl: 'https://coolify.test',
      apiToken: 'secret',
      httpClient: MockClient((request) async => answer(request)),
    );

    Matcher failsWith(CoolifyConnectProblem problem, [String text = '']) =>
        throwsA(
          isA<CoolifyConnectException>()
              .having((e) => e.problem, 'problem', problem)
              .having((e) => '$e', 'message', contains(text)),
        );

    test('asks for the version with the token', () async {
      late http.Request seen;
      final api = await connect((request) {
        seen = request;
        return http.Response('4.7.12', 200);
      });
      expect(seen.url.path, '/api/v1/version');
      expect(seen.headers['Authorization'], 'Bearer secret');
      expect('${api.server.version}', '4.7.12');
    });

    test('says what is wrong', () async {
      http.Response Function(http.Request) answer(String body, int status) =>
          (_) => http.Response(body, status);

      await expectLater(
        connect((_) => throw const SocketException('refused')),
        failsWith(CoolifyConnectProblem.unreachable, 'cannot be reached'),
      );
      await expectLater(
        connect((_) => throw TimeoutException('slow')),
        failsWith(CoolifyConnectProblem.unreachable, 'in time'),
      );
      await expectLater(
        connect(answer('Bad gateway', 502)),
        failsWith(CoolifyConnectProblem.unreachable, '502'),
      );
      await expectLater(
        connect(answer('{"message":"Unauthenticated."}', 401)),
        failsWith(CoolifyConnectProblem.invalidToken),
      );
      await expectLater(
        connect(answer('{"message":"API is disabled."}', 403)),
        failsWith(CoolifyConnectProblem.forbidden, 'API is disabled.'),
      );
      await expectLater(
        connect(answer('<html>Welcome</html>', 200)),
        failsWith(CoolifyConnectProblem.notCoolify),
      );
      await expectLater(
        connect(answer('4.3.9', 200)),
        failsWith(CoolifyConnectProblem.tooOld, '4.3.9'),
      );
    });
  });

  test('does not send what the server would not understand', () async {
    final sent = <String>[];
    final api = CoolifyApi(
      baseUrl: 'https://coolify.test',
      apiToken: 'secret',
      version: v('4.6.0'),
      httpClient: MockClient((request) async {
        sent.add('${request.method} ${request.url.path}');
        return http.Response('{}', 200);
      }),
    );
    Future<void> patch(Map<String, Object> body) => api.client.invokeAPI(
      '/servers/s1',
      'PATCH',
      [],
      body,
      {},
      {},
      'application/json',
    );
    await expectLater(
      patch({'public_ipv4': '192.0.2.1'}),
      throwsA(
        isA<UnsupportedByServerException>().having(
          (e) => '$e',
          'message',
          '"public_ipv4" needs Coolify 4.7.7. This server runs 4.6.0.',
        ),
      ),
    );
    await expectLater(
      api.giteaApps.listGiteaApps(),
      throwsA(isA<UnsupportedByServerException>()),
    );
    expect(sent, isEmpty);
    await expectLater(
      api.databases.deleteDatabaseByUuid('d1', deleteBackups: true),
      throwsA(isA<UnsupportedByServerException>()),
    );
    expect(sent, isEmpty);
    await patch({'wildcard_domain': 'https://example.com'});
    expect(sent, ['PATCH /api/v1/servers/s1']);
  });
}
