import 'dart:async';

import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/pages/dashboard/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:coolify_mobile/pages/projects/application_deployment_details_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

Map<String, dynamic> deployment(
  String uuid,
  String status,
  DateTime createdAt,
  String message,
) => {
  'deployment_uuid': uuid,
  'status': status,
  'created_at': createdAt.toUtc().toIso8601String(),
  'commit_message': message,
};

void main() {
  final now = DateTime.now();
  final coolify = FakeCoolify({
    'GET /applications': (_) => FakeCoolify.json([
      {'uuid': 'a1', 'name': 'web'},
      {'uuid': 'a2', 'name': 'api'},
    ]),
    'GET /deployments/applications/a1': (_) => FakeCoolify.json({
      'count': 3,
      'deployments': [
        deployment(
          'd1',
          'finished',
          now.subtract(const Duration(hours: 5)),
          'fix css',
        ),
        deployment(
          'd2',
          'failed',
          now.subtract(const Duration(days: 2)),
          'bad config',
        ),
        deployment(
          'd3',
          'finished',
          now.subtract(const Duration(days: 9)),
          'oldest-a',
        ),
      ],
    }),
    'GET /deployments/applications/a2': (_) => FakeCoolify.json({
      'count': 4,
      'deployments': [
        deployment(
          'd4',
          'in_progress',
          now.subtract(const Duration(minutes: 2)),
          'add endpoint',
        ),
        deployment(
          'd5',
          'queued',
          now.subtract(const Duration(hours: 1)),
          'queued one',
        ),
        deployment(
          'd6',
          'cancelled-by-user',
          now.subtract(const Duration(days: 1)),
          'cancelled one',
        ),
        deployment(
          'd7',
          'finished',
          now.subtract(const Duration(days: 20)),
          'oldest-b',
        ),
      ],
    }),
  });

  testWidgets('shows every loaded deployment across apps with badges', (
    tester,
  ) async {
    await tester.pumpWidget(
      coolify.scope(
        ShadApp(
          theme: buildLightTheme(),
          home: const Scaffold(body: DashboardPage()),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();

    // Running and queued ones, then the newest first.
    final order = [
      'add endpoint',
      'queued one',
      'fix css',
      'cancelled one',
      'bad config',
      'oldest-a',
      'oldest-b',
    ];
    final positions = [
      for (final m in order) tester.getTopLeft(find.text(m)).dy,
    ];
    expect(positions, [...positions]..sort());

    expect(find.text('In Progress'), findsOneWidget);
    expect(find.text('Queued'), findsOneWidget);
    expect(find.text('Finished'), findsNWidgets(3));
    expect(find.text('Failed'), findsOneWidget);
    expect(find.text('Cancelled By User'), findsOneWidget);
    expect(find.text('2 min ago'), findsOneWidget);

    expect(
      coolify.requests
          .map((r) => r.url)
          .where((u) => u.path.contains('/deployments/applications/')),
      everyElement(predicate<Uri>((u) => u.queryParameters['take'] == '5')),
    );
  });

  Future<void> show(WidgetTester tester, FakeCoolify coolify) =>
      tester.pumpWidget(
        coolify.scope(
          ShadApp(
            theme: buildLightTheme(),
            home: const Scaffold(body: DashboardPage()),
          ),
        ),
      );

  Future<void> answers(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  Map<String, dynamic> active(String uuid, String status, Duration age) => {
    ...deployment(uuid, status, now.subtract(age), 'message $uuid'),
    'application_name': 'web',
  };

  int skeletons(WidgetTester tester) =>
      tester.widgetList(find.byType(CoolSkeleton)).length ~/ 4;

  group('fills in step by step', () {
    late Completer<void> applications, a1, a2;
    late FakeCoolify coolify;

    setUp(() {
      applications = Completer();
      a1 = Completer();
      a2 = Completer();
      coolify = FakeCoolify({
        // An object, as Coolify sends it when the sort moved an entry.
        'GET /deployments': (_) => FakeCoolify.json({
          '1': active('r1', 'in_progress', const Duration(minutes: 2)),
          '0': active('r2', 'queued', const Duration(minutes: 1)),
        }),
        'GET /applications': (_) async {
          await applications.future;
          return FakeCoolify.json([
            {'uuid': 'a1', 'name': 'web'},
            {'uuid': 'a2', 'name': 'api'},
          ]);
        },
        'GET /deployments/applications/a1': (_) async {
          await a1.future;
          return FakeCoolify.json({
            'deployments': [
              active('r1', 'finished', const Duration(minutes: 2)),
              active('r2', 'queued', const Duration(minutes: 1)),
              active('h1', 'finished', const Duration(hours: 3)),
            ],
          });
        },
        'GET /deployments/applications/a2': (_) async {
          await a2.future;
          return FakeCoolify.json({
            'deployments': [active('h2', 'failed', const Duration(hours: 1))],
          });
        },
      });
    });

    testWidgets('running ones first, then each application', (tester) async {
      await show(tester, coolify);
      expect(find.text('Deployments'), findsOneWidget);
      expect(skeletons(tester), 5);

      await answers(tester);
      expect(find.text('message r1'), findsOneWidget);
      expect(find.text('message r2'), findsOneWidget);
      expect(find.text('In Progress'), findsOneWidget);
      expect(skeletons(tester), 3);
      final row = tester.getSize(find.byKey(const ValueKey('r1'))).height;
      final well = tester.getSize(find.byType(CoolWell)).height;

      applications.complete();
      a1.complete();
      await answers(tester);
      await answers(tester);
      // The history knew more than the list of running ones.
      expect(find.text('In Progress'), findsNothing);
      expect(find.text('message r1'), findsOneWidget);
      expect(find.text('message h1'), findsOneWidget);
      expect(skeletons(tester), 2);
      // A row takes exactly the place of its skeleton.
      expect(tester.getSize(find.byType(CoolWell)).height, well);
      expect(row, greaterThan(56));

      a2.complete();
      await answers(tester);
      await tester.pumpAndSettle();
      expect(skeletons(tester), 0);
      final positions = [
        for (final id in ['r2', 'r1', 'h2', 'h1'])
          tester.getTopLeft(find.text('message $id')).dy,
      ];
      expect(positions, [...positions]..sort());
    });

    testWidgets('more than a screenful still waits for the last one', (
      tester,
    ) async {
      coolify.on('GET /deployments/applications/a1', (_) {
        return FakeCoolify.json({
          'deployments': [
            for (var i = 0; i < 5; i++)
              active('m$i', 'finished', Duration(hours: i + 1)),
          ],
        });
      });
      applications.complete();
      await show(tester, coolify);
      await answers(tester);
      await answers(tester);
      expect(find.text('message m4', skipOffstage: false), findsOneWidget);
      expect(find.byType(CoolSkeleton, skipOffstage: false), findsNWidgets(4));

      a2.complete();
      await answers(tester);
      await tester.pumpAndSettle();
      expect(find.byType(CoolSkeleton, skipOffstage: false), findsNothing);
      expect(find.text('message h2', skipOffstage: false), findsOneWidget);
    });

    testWidgets('a reload keeps the rows', (tester) async {
      applications.complete();
      a1.complete();
      a2.complete();
      await show(tester, coolify);
      await answers(tester);
      await answers(tester);
      expect(skeletons(tester), 0);

      final hold = Completer<void>();
      coolify.on('GET /applications', (_) async {
        await hold.future;
        return FakeCoolify.json([
          {'uuid': 'a2', 'name': 'api'},
        ]);
      });
      coolify.on('GET /deployments', (_) => FakeCoolify.json([]));
      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pump(const Duration(seconds: 1));
      await answers(tester);
      expect(find.text('message h1'), findsOneWidget);

      hold.complete();
      await answers(tester);
      await answers(tester);
      await tester.pumpAndSettle();
      // Gone on the server, so gone here once everything answered.
      expect(find.text('message h1'), findsNothing);
      expect(find.text('message h2'), findsOneWidget);
    });

    testWidgets('works without the list of running ones', (tester) async {
      coolify.on('GET /deployments', (_) => FakeCoolify.json({}, 500));
      applications.complete();
      a1.complete();
      a2.complete();
      await show(tester, coolify);
      await answers(tester);
      await answers(tester);
      expect(find.text('message h2'), findsOneWidget);
      expect(skeletons(tester), 0);
    });

    testWidgets('no deployments at all', (tester) async {
      coolify.on('GET /deployments', (_) => FakeCoolify.json([]));
      coolify.on('GET /applications', (_) => FakeCoolify.json([]));
      await show(tester, coolify);
      expect(find.text('No deployments yet'), findsNothing);
      await answers(tester);
      await answers(tester);
      expect(find.text('No deployments yet'), findsOneWidget);
    });
  });

  testWidgets('a deployment opens and the list is loaded again', (
    tester,
  ) async {
    final coolify = FakeCoolify({
      'GET /applications': (_) => FakeCoolify.json([
        {'uuid': 'a1', 'name': 'web'},
      ]),
      'GET /deployments/applications/a1': (_) => FakeCoolify.json({
        'count': 2,
        'deployments': [
          {
            'deployment_uuid': 'd2',
            'status': 'finished',
            'commit_message': 'no date',
          },
          deployment('d1', 'finished', now, 'fix css'),
        ],
      }),
      'GET /deployments/d1': (_) =>
          FakeCoolify.json({'deployment_uuid': 'd1', 'status': 'finished'}),
    });
    await pumpRecord(tester, coolify, const Scaffold(body: DashboardPage()));
    // The one without a date comes last.
    expect(
      tester.getTopLeft(find.textContaining('fix css')).dy,
      lessThan(tester.getTopLeft(find.textContaining('no date')).dy),
    );
    await tester.tap(find.textContaining('fix css'));
    await tester.pumpAndSettle();
    await settleRequests(tester);
    expect(find.byType(ApplicationDeploymentDetailsPage), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await settleRequests(tester);
    expect(coolify.sent('GET /applications'), hasLength(2));
  });

  testWidgets('says so when no application answers', (tester) async {
    final coolify = FakeCoolify({
      'GET /applications': (_) => FakeCoolify.json([
        {'uuid': 'a1', 'name': 'web'},
      ]),
      'GET /deployments': (_) => FakeCoolify.json(<Object?>[]),
    });
    await pumpRecord(tester, coolify, const Scaffold(body: DashboardPage()));
    expect(find.text('Retry'), findsOneWidget);
    await dropToasts(tester);
  });
}
