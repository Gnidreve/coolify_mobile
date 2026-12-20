import 'dart:async';
import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';

import 'package:coolify_mobile/pages/projects/application_deployment_details_page.dart';
import 'package:coolify_mobile/pages/projects/deployment_log_sheet.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  var calls = 0;

  /// Holds the first answer back, to see the page before it arrives.
  var gate = Completer<void>();

  String logs(int count) => jsonEncode([
    for (var i = 1; i <= count; i++)
      {
        'command': null,
        'output': 'Step $i',
        'type': 'stdout',
        'timestamp': '2026-12-20T10:27:18Z',
        'hidden': false,
        'batch': 1,
        'order': i,
      },
    {
      'command': 'docker run helper',
      'output': 'pulling helper',
      'type': 'stderr',
      'timestamp': '2026-12-20T10:27:19Z',
      'hidden': true,
      'batch': 2,
      'order': count + 1,
    },
  ]);

  // Details and logs come from the same call; the second answers more.
  http.Client fakeApi() => MockClient((request) async {
    calls++;
    if (calls == 1) await gate.future;
    return http.Response(
      jsonEncode({
        'deployment_uuid': 'd1',
        'application_name': 'shop',
        'status': 'finished',
        'logs': logs(calls == 1 ? 6 : 7),
      }),
      200,
      headers: {'content-type': 'application/json'},
    );
  });

  testWidgets('list data and skeletons first, the whole log in the sheet', (
    tester,
  ) async {
    calls = 0;
    gate = Completer<void>();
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
          theme: buildLightTheme(),
          home: ApplicationDeploymentDetailsPage(
            deploymentUuid: 'd1',
            parentCrumbs: const ['Dashboard', 'Deployment'],
            // As the deployments list has it.
            initial: ApplicationDeploymentQueue(
              deploymentUuid: 'd1',
              applicationName: 'shop',
              commitMessage: 'Fix checkout',
              status: 'finished',
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();

      // Before the answer: header from the list, labels, skeletons, and a
      // disabled Open.
      expect(calls, 1);
      expect(find.text('Fix checkout'), findsOneWidget);
      expect(find.text('Application'), findsOneWidget);
      expect(find.text('Triggered'), findsOneWidget);
      expect(find.byType(CoolSkeleton), findsNWidgets(8));
      final open = tester.widget<ShadButton>(
        find.ancestor(of: find.text('Open'), matching: find.byType(ShadButton)),
      );
      expect(open.enabled, isFalse);

      gate.complete();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      // Loaded: values in, no skeletons, and no preview of the log.
      expect(find.byType(CoolSkeleton), findsNothing);
      expect(find.text('Logs · 6 lines', findRichText: true), findsOneWidget);
      expect(find.text('Step 6'), findsNothing);
      expect(find.textContaining('"order"'), findsNothing);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(DeploymentLogSheet), findsOneWidget);
      expect(find.text('Step 1'), findsOneWidget);
      expect(find.text('pulling helper'), findsNothing);

      await tester.tap(find.byTooltip('Show debug lines'));
      await tester.pump();
      expect(find.text('[CMD]: docker run helper'), findsOneWidget);
      expect(find.text('pulling helper'), findsOneWidget);

      // Refresh loads the deployment again and shows the new lines.
      await tester.tap(find.byIcon(LucideIcons.refreshCw));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.text('Step 7'), findsWidgets);

      // Pulling the log down from the top reloads it as well.
      await tester.fling(find.text('Step 1'), const Offset(0, 400), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(calls, 3);

      await tester.tap(find.byIcon(LucideIcons.x));
      await tester.pumpAndSettle();
      expect(find.byType(DeploymentLogSheet), findsNothing);
      expect(find.text('Logs · 7 lines', findRichText: true), findsOneWidget);
    }, fakeApi);
  });
}
