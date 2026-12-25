import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/coolify_scope.dart';
import 'package:coolify_mobile/core/services/coolify_connection.dart';
import 'package:coolify_mobile/core/services/credentials_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/fake_coolify.dart';

void main() {
  // What the instance answers to `GET /version`.
  late http.Response Function() version;
  // What it answers to `GET /token`; most versions do not have it.
  late http.Response Function() token;
  CoolifyConnection connect() => CoolifyConnection(
    httpClientFactory: () => MockClient((request) async {
      if (request.url.path == '/api/v1/token') return token();
      expect(request.url.path, '/api/v1/version');
      return version();
    }),
  );

  group('CoolifyConnection', () {
    setUp(() {
      version = () => http.Response('4.5.0', 200);
      token = () => http.Response('not found', 404);
    });

    test('knows the version of the instance', () async {
      final connection = connect();
      final api = await connection.client();
      expect('${api.server.version}', '4.5.0');
      expect(connection.server, same(api.server));
    });

    test('sees an update of the server, and survives an outage', () async {
      final connection = connect();
      await connection.client();
      version = () => http.Response('4.7.12', 200);
      await connection.refresh();
      expect('${connection.server.version}', '4.7.12');
      version = () => http.Response('down', 503);
      await connection.refresh();
      expect('${connection.server.version}', '4.7.12');
    });

    test('tries again after a failure', () async {
      final connection = connect();
      version = () => http.Response('down', 503);
      await expectLater(
        connection.client(),
        throwsA(isA<CoolifyConnectException>()),
      );
      version = () => http.Response('4.7.12', 200);
      expect(await connection.client(), isA<CoolifyApi>());
    });

    test('pages that ask at once share one connection', () async {
      final connection = connect();
      final both = await Future.wait([
        connection.client(),
        connection.client(),
      ]);
      expect(both.first, same(both.last));
    });

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({
        'coolify_base_url': 'https://coolify.test',
        'coolify_api_token': 'token',
      });
      CredentialsService.instance.resetCache();
    });

    test('hands out one client while the credentials stay the same', () async {
      final connection = connect();
      expect(
        identical(await connection.client(), await connection.client()),
        isTrue,
      );
    });

    test('a login with other credentials gets a new client', () async {
      final connection = connect();
      final before = await connection.client();
      await CredentialsService.instance.setCredentials(
        baseUrl: 'https://other.test',
        apiToken: 'other',
      );
      final after = await connection.client();

      expect(identical(before, after), isFalse);
      expect(after.client.basePath, startsWith('https://other.test/'));
    });

    test('a login is saved and its client kept', () async {
      var asked = 0;
      version = () {
        asked++;
        return http.Response('4.7.12', 200);
      };
      final connection = connect();
      await connection.login(baseUrl: 'https://new.test', apiToken: 'new');
      final api = await connection.client();
      expect(api.client.basePath, startsWith('https://new.test/'));
      expect(await CredentialsService.instance.getApiToken(), 'new');
      expect(asked, 1);
    });

    test('a login that does not connect changes nothing', () async {
      final connection = connect();
      final before = await connection.client();
      version = () => http.Response('no', 401);
      await expectLater(
        connection.login(baseUrl: 'https://new.test', apiToken: 'wrong'),
        throwsA(isA<CoolifyConnectException>()),
      );
      expect(await connection.client(), same(before));
    });

    test('without credentials there is no client', () async {
      await CredentialsService.instance.clear();
      expect(CoolifyConnection().client(), throwsStateError);
    });

    test('a fixed connection needs no credentials', () async {
      await CredentialsService.instance.clear();
      final coolify = FakeCoolify();
      expect(await coolify.connection.client(), same(coolify.api));
    });
  });

  group('CoolifyScope', () {
    testWidgets('gives the pages below the connection it holds', (
      tester,
    ) async {
      final coolify = FakeCoolify();
      late CoolifyConnection found;
      await tester.pumpWidget(
        coolify.scope(
          Builder(
            builder: (context) {
              found = CoolifyScope.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(found, same(coolify.connection));
    });
  });

  group('FakeCoolify', () {
    test('answers matching routes and records what was sent', () async {
      final coolify = FakeCoolify({
        'GET /servers': (_) => FakeCoolify.json([
          {'uuid': 's1'},
        ]),
        'PATCH /servers/*': (_) => FakeCoolify.json({'uuid': 's1'}),
      });

      final servers = await coolify.api.servers.listServers();
      expect(servers, hasLength(1));
      await coolify.api.client.invokeAPI(
        '/servers/s1',
        'PATCH',
        const [],
        {'name': 'box'},
        {},
        {},
        'application/json',
      );

      expect(coolify.sent('PATCH /servers/*'), hasLength(1));
      expect(coolify.lastBody('PATCH /servers/*'), {'name': 'box'});
      expect(coolify.unhandled, isEmpty);
    });

    test('answers 404 for a route nobody handles and says so', () async {
      final coolify = FakeCoolify();
      await coolify.api.servers.listServers().catchError((_) => null);
      expect(coolify.unhandled, hasLength(1));
    });
  });
}
