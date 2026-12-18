import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/core/services/coolify_client_service.dart';
import 'package:coolify_mobile/core/services/credentials_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  group('shared client', () {
    setUp(() {
      FlutterSecureStorage.setMockInitialValues({
        'coolify_base_url': 'https://coolify.test',
        'coolify_api_token': 'token',
      });
    });

    test('pages get the same client, so connections are reused', () async {
      final first = await CoolifyClientService.createClient();
      final second = await CoolifyClientService.createClient();
      expect(identical(first, second), isTrue);
    });

    test('another login gets a new client with the new token', () async {
      final before = await CoolifyClientService.createClient();
      await CredentialsService.instance.setCredentials(
        baseUrl: 'https://other.test',
        apiToken: 'other',
      );
      final after = await CoolifyClientService.createClient();

      expect(identical(before, after), isFalse);
      expect(after.baseUrl, 'https://other.test');
      expect(after.apiToken, 'other');
    });

    test('after logout there is no client', () async {
      await CoolifyClientService.createClient();
      await CredentialsService.instance.clear();
      expect(CoolifyClientService.createClient(), throwsStateError);
    });
  });

  group('deployment lists', () {
    http.Response list(int count, String log) => http.Response(
      jsonEncode({
        'count': count,
        'deployments': [
          for (var i = 0; i < count; i++)
            {'deployment_uuid': 'd$i', 'status': 'finished', 'logs': log},
        ],
      }),
      200,
    );

    test('leave out the logs, small and large bodies alike', () async {
      final small = await decodeJsonListInBackground(
        list(2, '[]'),
        wrapperKey: 'deployments',
        dropKeys: const {'logs'},
      );
      // large enough to be decoded in a background isolate
      final large = await decodeJsonListInBackground(
        list(5, 'x' * 40000),
        wrapperKey: 'deployments',
        dropKeys: const {'logs'},
      );

      expect(small.map((d) => d['deployment_uuid']), ['d0', 'd1']);
      expect(large, hasLength(5));
      expect([...small, ...large].any((d) => d.containsKey('logs')), isFalse);
    });

    test('an error status is still an error', () {
      expect(
        decodeJsonListInBackground(http.Response('nope', 500)),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
