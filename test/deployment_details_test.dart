import 'dart:async';
import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';

import 'package:coolify_mobile/pages/projects/application_deployment_details_page.dart';
import 'package:coolify_mobile/pages/projects/deployment_log_sheet.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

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
  FakeCoolify newCoolify() => FakeCoolify({
    'GET /deployments/d1': (_) async {
      calls++;
      if (calls == 1) await gate.future;
      return FakeCoolify.json({
        'deployment_uuid': 'd1',
        'application_name': 'shop',
        'status': 'finished',
        'logs': logs(calls == 1 ? 6 : 7),
      });
    },
  });

  testWidgets('list data and skeletons first, the whole log in the sheet', (
    tester,
  ) async {
    calls = 0;
    gate = Completer<void>();
    final coolify = newCoolify();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    {
      await tester.pumpWidget(
        coolify.scope(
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
    }
  });

  group('a running deployment', () {
    const poll = Duration(seconds: 2);
    late List<Object> answers;
    late int loads;

    Map<String, dynamic> answer(String status, int count) => {
      'deployment_uuid': 'd1',
      'application_name': 'shop',
      'status': status,
      'logs': logs(count),
    };

    // The line count shows twice: in the sheet and on the page below it.

    /// Opens the sheet. The last of [answers] repeats.
    Future<void> open(WidgetTester tester, List<Object> then) async {
      answers = then;
      loads = 0;
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final coolify = FakeCoolify({
        'GET /deployments/d1': (_) {
          loads++;
          final next = answers.length > 1 ? answers.removeAt(0) : answers.first;
          return next is int
              ? FakeCoolify.json({'message': 'no'}, next)
              : FakeCoolify.json(next);
        },
      });
      await tester.pumpWidget(
        coolify.scope(
          ShadApp(
            theme: buildLightTheme(),
            home: const ApplicationDeploymentDetailsPage(deploymentUuid: 'd1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(loads, 1);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    ScrollPosition log(WidgetTester tester) => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(DeploymentLogSheet),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;

    testWidgets('is polled until its last lines are in', (tester) async {
      await open(tester, [
        answer('in_progress', 2),
        answer('in_progress', 3),
        answer('in_progress', 4),
        answer('failed', 4),
        answer('failed', 5),
      ]);
      // At once when it opens, then every two seconds.
      expect(loads, 2);
      expect(find.text('Logs · 3 lines'), findsNWidgets(2));
      await tester.pump(poll);
      await tester.pump();
      expect(loads, 3);
      expect(find.text('Logs · 4 lines'), findsNWidgets(2));
    });

    testWidgets('lines written after the final status still arrive', (
      tester,
    ) async {
      await open(tester, [
        answer('in_progress', 2),
        answer('in_progress', 3),
        answer('failed', 4),
        answer('failed', 5),
      ]);
      for (var i = 0; i < 10; i++) {
        await tester.pump(poll);
        await tester.pump();
      }
      // 1 page, 1 open, 2 with news, 1 without: then it is over.
      expect(loads, 5);
      expect(find.text('Logs · 5 lines'), findsNWidgets(2));
      expect(find.byTooltip('Stop following logs'), findsNothing);
      expect(find.byIcon(LucideIcons.refreshCw), findsOneWidget);
    });

    testWidgets('closing the sheet ends the polling', (tester) async {
      await open(tester, [answer('in_progress', 2)]);
      await tester.pump(poll);
      await tester.tap(find.byIcon(LucideIcons.x));
      await tester.pumpAndSettle();
      final before = loads;
      await tester.pump(const Duration(minutes: 1));
      expect(loads, before);
    });

    testWidgets('a finished or cancelled one is not polled', (tester) async {
      await open(tester, [answer('cancelled-by-user', 2)]);
      await tester.pump(const Duration(minutes: 1));
      expect(loads, 1);
    });

    testWidgets('rests while the app is in the background', (tester) async {
      await open(tester, [answer('in_progress', 2)]);
      final before = loads;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump(const Duration(minutes: 1));
      expect(loads, before);
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      expect(loads, before + 1);
    });

    testWidgets('a failed poll waits longer and keeps the log', (tester) async {
      await open(tester, [
        answer('in_progress', 2),
        answer('in_progress', 3),
        429,
        answer('in_progress', 4),
      ]);
      await tester.pump(poll);
      await tester.pump();
      expect(loads, 3);
      expect(find.text('Reconnecting…'), findsOneWidget);
      expect(find.text('Step 3'), findsOneWidget);
      await tester.pump(poll);
      await tester.pump();
      expect(loads, 3);
      await tester.pump(poll);
      await tester.pump();
      expect(loads, 4);
      expect(find.text('Logs · 4 lines'), findsNWidgets(2));
    });

    testWidgets('follows the end until the reader scrolls up', (tester) async {
      await open(tester, [
        for (var i = 0; i < 40; i++) answer('in_progress', 60 + i * 5),
      ]);
      Future<void> next() async {
        await tester.pump(poll);
        await tester.pump();
        await tester.pump();
      }

      await next();
      expect(log(tester).pixels, log(tester).maxScrollExtent);

      // Scrolled up: new lines come, the position stays.
      await tester.drag(find.byType(DeploymentLogSheet), const Offset(0, 200));
      await tester.pump();
      expect(find.byTooltip('Follow logs'), findsOneWidget);
      final (at, end) = (log(tester).pixels, log(tester).maxScrollExtent);
      await next();
      expect(log(tester).maxScrollExtent, greaterThan(end));
      expect(log(tester).pixels, at);

      // Back at the end it follows again.
      await tester.drag(
        find.byType(DeploymentLogSheet),
        const Offset(0, -3000),
      );
      await tester.pump();
      expect(find.byTooltip('Stop following logs'), findsOneWidget);
      await next();
      expect(log(tester).pixels, log(tester).maxScrollExtent);

      // Off with the button stays off, also at the end.
      await tester.tap(find.byTooltip('Stop following logs'));
      await tester.pump();
      await tester.drag(
        find.byType(DeploymentLogSheet),
        const Offset(0, -3000),
      );
      await tester.pump();
      expect(find.byTooltip('Follow logs'), findsOneWidget);
      await next();
      expect(log(tester).pixels, lessThan(log(tester).maxScrollExtent));

      await tester.tap(find.byTooltip('Follow logs'));
      await tester.pump();
      await tester.pump();
      expect(log(tester).pixels, log(tester).maxScrollExtent);
    });
  });
}
