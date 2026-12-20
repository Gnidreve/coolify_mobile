import 'dart:async';
import 'dart:convert';

import 'package:coolify_mobile/components/private_key_picker.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/pages/servers/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  late List<String> paths;
  late Completer<void> keysGate;
  Map<String, dynamic>? patched;

  http.Client fakeApi() => MockClient((request) async {
    final path = request.url.path;
    paths.add('${request.method} $path');
    Object body;
    if (path.endsWith('/servers/s1') && request.method == 'PATCH') {
      patched = jsonDecode(request.body) as Map<String, dynamic>;
      body = {'uuid': 's1'};
    } else if (path.endsWith('/servers/s1')) {
      body = {
        'uuid': 's1',
        'name': 'localhost',
        'ip': 'host.docker.internal',
        'port': 22,
        'user': 'root',
        'private_key_uuid': 'k1',
        'proxy': {'type': 'TRAEFIK'},
        'settings': {'concurrent_builds': 2},
      };
    } else if (path.endsWith('/security/keys/k1')) {
      body = {
        'uuid': 'k1',
        'name': 'localhost key',
        'fingerprint': 'SHA256:aaa',
      };
    } else if (path.endsWith('/security/keys')) {
      await keysGate.future;
      body = [
        {'uuid': 'k1', 'name': 'localhost key', 'fingerprint': 'SHA256:aaa'},
        {'uuid': 'k2', 'name': 'hetzner deploy', 'fingerprint': 'SHA256:bbb'},
      ];
    } else {
      return http.Response('{}', 404);
    }
    return http.Response(
      jsonEncode(body),
      200,
      headers: {'content-type': 'application/json'},
    );
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('one page, the key in use, and a picker that loads the keys', (
    tester,
  ) async {
    paths = [];
    keysGate = Completer<void>();
    patched = null;
    FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    });
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await http.runWithClient(() async {
      await tester.pumpWidget(
        ShadApp(
          theme: buildDarkTheme(),
          home: const ServerEditorPage(uuid: 's1'),
        ),
      );
      await settle(tester);

      // No tabs: all sections on one page.
      expect(find.byType(ShadTabs<Object>), findsNothing);
      expect(find.text('General'), findsOneWidget);
      expect(find.text('Private key'), findsOneWidget);
      // The key in use, by name, without loading the whole list.
      expect(find.text('localhost key'), findsOneWidget);
      expect(paths, isNot(contains('GET /api/v1/security/keys')));
      // The proxy comes from `proxy.type`.
      await tester.scrollUntilVisible(
        find.text('traefik'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('traefik'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Change'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Change'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      // Skeleton rows until the keys arrive.
      expect(find.byType(PrivateKeyPicker), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(PrivateKeyPicker),
          matching: find.byType(CoolSkeleton),
        ),
        findsNWidgets(9),
      );

      keysGate.complete();
      await settle(tester);
      expect(find.text('hetzner deploy'), findsOneWidget);
      await tester.tap(find.text('hetzner deploy'));
      await tester.pumpAndSettle();
      expect(find.byType(PrivateKeyPicker), findsNothing);
      expect(find.text('hetzner deploy'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await settle(tester);
      expect(patched?['private_key_uuid'], 'k2');
      // The proxy is unchanged, so it is not sent (an empty or repeated
      // value would be rejected or restart the proxy).
      expect(patched!.containsKey('proxy_type'), isFalse);
    }, fakeApi);
  });
}
