import 'package:coolify_mobile/components/coolify_scope.dart';
import 'package:coolify_mobile/core/services/coolify_connection.dart';
import 'package:coolify_mobile/core/services/credentials_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_coolify.dart';

void main() {
  group('CoolifyConnection', () {
    setUp(() {
      FlutterSecureStorage.setMockInitialValues({
        'coolify_base_url': 'https://coolify.test',
        'coolify_api_token': 'token',
      });
      CredentialsService.instance.resetCache();
    });

    test('hands out one client while the credentials stay the same', () async {
      final connection = CoolifyConnection();
      expect(
        identical(await connection.client(), await connection.client()),
        isTrue,
      );
    });

    test('a login with other credentials gets a new client', () async {
      final connection = CoolifyConnection();
      final before = await connection.client();
      await CredentialsService.instance.setCredentials(
        baseUrl: 'https://other.test',
        apiToken: 'other',
      );
      final after = await connection.client();

      expect(identical(before, after), isFalse);
      expect(after.baseUrl, 'https://other.test');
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
      await coolify.api.isHealthy();
      expect(coolify.unhandled, hasLength(1));
    });
  });
}
