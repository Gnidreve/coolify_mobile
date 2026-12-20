import 'dart:convert';

import 'package:coolify_mobile/components/application_action_menu_button.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  test('actions follow Coolify: deploy when exited, redeploy otherwise', () {
    expect(
      applicationActions(status: 'exited:unhealthy', buildPack: 'nixpacks'),
      [
        ApplicationAction.deploy,
        ApplicationAction.deployWithoutCache,
        ApplicationAction.removeContainer,
      ],
    );
    expect(
      applicationActions(status: 'running:healthy', buildPack: 'nixpacks'),
      [
        ApplicationAction.redeploy,
        ApplicationAction.redeployWithoutCache,
        ApplicationAction.restart,
        ApplicationAction.stop,
      ],
    );
    // Compose applications have no restart.
    expect(
      applicationActions(status: 'running:healthy', buildPack: 'dockercompose'),
      isNot(contains(ApplicationAction.restart)),
    );
  });

  group('menu', () {
    late List<http.Request> requests;

    http.Client fakeApi() => MockClient((request) async {
      requests.add(request);
      return http.Response(
        jsonEncode({'message': 'Queued.'}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    Future<void> pumpButton(WidgetTester tester, String status) async {
      requests = [];
      FlutterSecureStorage.setMockInitialValues({
        'coolify_base_url': 'https://coolify.test',
        'coolify_api_token': 'token',
      });
      await tester.pumpWidget(
        ShadApp(
          theme: buildDarkTheme(),
          home: Scaffold(
            appBar: AppBar(
              actions: [
                ApplicationActionMenuButton(
                  applicationUuid: 'a1',
                  applicationName: 'shop',
                  status: status,
                  buildPack: 'nixpacks',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Open actions'));
      await tester.pumpAndSettle();
    }

    Future<void> settle(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('redeploy without cache sends force', (tester) async {
      await http.runWithClient(() async {
        await pumpButton(tester, 'running:healthy');
        expect(find.byType(ApplicationActionMenu), findsOneWidget);
        expect(find.text('Deploy'), findsNothing);

        await tester.tap(find.text('Redeploy (without cache)'));
        await settle(tester);
        expect(find.byType(ApplicationActionMenu), findsNothing);
        expect(requests, hasLength(1));
        expect(requests.single.method, 'POST');
        expect(requests.single.url.path, endsWith('/applications/a1/start'));
        expect(requests.single.url.queryParameters['force'], 'true');
      }, fakeApi);
    });

    testWidgets('stop asks first and sends nothing on cancel', (tester) async {
      await http.runWithClient(() async {
        await pumpButton(tester, 'running:healthy');
        await tester.tap(find.text('Stop'));
        await tester.pumpAndSettle();
        expect(find.text('Confirm Application Stopping?'), findsOneWidget);

        await tester.tap(find.text('Cancel'));
        await settle(tester);
        expect(requests, isEmpty);

        await tester.tap(find.byTooltip('Open actions'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Stop'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ShadButton, 'Stop'));
        await settle(tester);
        expect(requests, hasLength(1));
        expect(requests.single.url.path, endsWith('/applications/a1/stop'));
      }, fakeApi);
    });

    testWidgets('an exited application deploys', (tester) async {
      await http.runWithClient(() async {
        await pumpButton(tester, 'exited:unhealthy');
        expect(find.text('Redeploy'), findsNothing);
        expect(find.text('Remove container'), findsOneWidget);

        await tester.tap(find.text('Deploy'));
        await settle(tester);
        expect(requests.single.url.path, endsWith('/applications/a1/start'));
        expect(
          requests.single.url.queryParameters.containsKey('force'),
          isFalse,
        );
      }, fakeApi);
    });
  });
}
