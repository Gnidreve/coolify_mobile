import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/runtime_log_sheet.dart';
import 'package:coolify_mobile/components/runtime_logs.dart';
import 'package:coolify_mobile/core/utils/runtime_logs.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/services/service_page.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/fake_device.dart';

String _line(int i) =>
    '2026-12-20T10:${(i ~/ 60 % 60).toString().padLeft(2, '0')}'
    ':${(i % 60).toString().padLeft(2, '0')}.000000001Z Line $i';

void main() {
  group('parsing', () {
    test('takes the timestamp off, keeps lines without one', () {
      final lines = parseRuntimeLog('${_line(1)}\n\nplain\n');
      expect(lines.map((l) => l.text), ['Line 1', 'plain']);
      expect(lines.first.timestamp?.toUtc().hour, 10);
      expect(lines.last.timestamp, isNull);
    });

    test('only what is new, null when the logs do not touch', () {
      List<RuntimeLogLine> range(int from, int to) => parseRuntimeLog(
        [for (var i = from; i <= to; i++) _line(i)].join('\n'),
      );
      Iterable<String>? added(List<RuntimeLogLine> a, List<RuntimeLogLine> b) =>
          newRuntimeLines(a, b)?.map((l) => l.text);
      expect(added(range(1, 5), range(3, 7)), ['Line 6', 'Line 7']);
      expect(added(range(1, 5), range(1, 5)), isEmpty);
      expect(added(range(1, 5), range(8, 9)), isNull);
      expect(added([], range(1, 1)), ['Line 1']);
    });

    // The cases of Coolify's runtime-logs.test.js.
    test('levels as in Coolify', () {
      for (final MapEntry(:key, :value) in {
        'fatal: boom': LogLevel.error,
        'warning: disk': LogLevel.warning,
        'trace id=1': LogLevel.debug,
        'ready': LogLevel.info,
        'time=2026-10-30T16:35:49Z level=DEBUG msg="read failed" err=EOF':
            LogLevel.debug,
        '{"level":"info","msg":"conn closed","err":"EOF"}': LogLevel.info,
        'level=error msg="db down"': LogLevel.error,
        '{"level":50,"msg":"failed"}': LogLevel.error,
        '2026-10-29T03:17:00.849341Z  INFO logs: pruned 840 requests, 0 error '
                'events':
            LogLevel.info,
        '2026/10/30 16:35:49 [debug] read failed': LogLevel.debug,
        'warn: retry failed': LogLevel.warning,
        'connection failed': LogLevel.error,
        '[ntgcalls] 2026/12/13 17:31:45 [info] (media.cpp:38) ffmpeg -v error':
            LogLevel.info,
      }.entries) {
        expect(logLevelOf(key), value, reason: key);
      }
    });
  });

  group('sheet', () {
    const poll = Duration(seconds: 2);
    late List<http.Request> requests;

    Future<void> show(
      WidgetTester tester,
      FakeRoute answer, {
      List<String>? services,
    }) async {
      requests = [];
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final coolify = FakeCoolify({
        'GET /applications/a1/logs': (request) {
          requests.add(request);
          return answer(request);
        },
      });
      await tester.pumpWidget(
        coolify.scope(
          ShadApp(
            theme: buildLightTheme(),
            home: Scaffold(
              body: RuntimeLogsSection(
                owner: (kind: OwnerKind.application, uuid: 'a1'),
                containers: services == null
                    ? null
                    : {for (final name in services) name: ''},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> next(WidgetTester tester) async {
      await tester.pump(poll);
      await tester.pump();
      await tester.pump();
    }

    /// The end of a log of [count] lines, as long as the request asks for.
    http.Response tail(http.Request request, int count) {
      final lines = int.parse(request.url.queryParameters['lines']!);
      return FakeCoolify.json({
        'logs': [
          for (var i = (count - lines).clamp(0, count) + 1; i <= count; i++)
            _line(i),
        ].join('\n'),
      });
    }

    ScrollPosition position(WidgetTester tester) => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(RuntimeLogSheet),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;

    testWidgets('one block per service, each opens its own log', (
      tester,
    ) async {
      await show(
        tester,
        (r) => FakeCoolify.json({
          'logs': 'from ${r.url.queryParameters['service_name']}',
        }),
        services: ['web', 'db', 'worker'],
      );
      expect(find.byType(CoolLogView), findsNWidgets(3));
      // Nothing is loaded before one is opened.
      expect(requests, isEmpty);
      for (final service in ['db', 'worker']) {
        await tester.tap(find.text(service));
        await tester.pumpAndSettle();
        expect(find.text('from $service'), findsOneWidget);
        expect(find.text('$service · 1 lines'), findsOneWidget);
        await tester.tap(find.byIcon(LucideIcons.x));
        await tester.pumpAndSettle();
      }
      final before = requests.length;
      await tester.pump(const Duration(minutes: 1));
      expect(requests.length, before);
    });

    testWidgets('copies the log as Coolify sent it', (tester) async {
      final copied = fakeClipboard();
      await show(tester, (request) => tail(request, 2));
      await tester.tap(find.text('Runtime logs'));
      await tester.pumpAndSettle();
      await next(tester);
      await tester.tap(find.byIcon(LucideIcons.copy));
      await tester.pump();
      expect(copied(), '${_line(1)}\n${_line(2)}');
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('says why a Compose application lists no services', (
      tester,
    ) async {
      await show(tester, (request) => tail(request, 1), services: const []);
      expect(find.textContaining('no readable'), findsOneWidget);
    });

    testWidgets('a single container needs no service name', (tester) async {
      await show(tester, (r) => tail(r, 3));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(requests.first.url.queryParameters, {
        'lines': '500',
        'show_timestamps': 'true',
      });
      expect(find.text('Logs · 3 lines'), findsOneWidget);
    });

    testWidgets('adds new lines and leaves a reader in place', (tester) async {
      var count = 600;
      await show(tester, (r) => tail(r, count));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Logs · 500 lines'), findsOneWidget);
      expect(position(tester).pixels, position(tester).maxScrollExtent);

      count = 610;
      await next(tester);
      expect(requests.last.url.queryParameters['lines'], '100');
      expect(find.text('Logs · 510 lines'), findsOneWidget);
      expect(position(tester).pixels, position(tester).maxScrollExtent);

      await tester.drag(find.byType(RuntimeLogSheet), const Offset(0, 300));
      await tester.pump();
      final at = position(tester).pixels;
      final reading = tester.getTopLeft(find.text('Line 590'));
      count = 650;
      await next(tester);
      expect(find.text('Logs · 550 lines'), findsOneWidget);
      expect(position(tester).pixels, at);
      expect(tester.getTopLeft(find.text('Line 590')), reading);
    });

    testWidgets('a burst is loaded in full', (tester) async {
      var count = 10;
      await show(tester, (r) => tail(r, count));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      count = 300;
      await next(tester);
      expect(find.text('Logs · 300 lines'), findsOneWidget);
    });

    testWidgets('says why there is no log, and shows it once there is', (
      tester,
    ) async {
      var running = false;
      await show(
        tester,
        (r) => running
            ? tail(r, 2)
            : FakeCoolify.json({'message': 'Application is not running.'}, 400),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Application is not running.'), findsOneWidget);
      running = true;
      await next(tester);
      await next(tester);
      expect(find.text('Line 2'), findsOneWidget);
      // Lost afterwards: the log stays, the title tells.
      running = false;
      await next(tester);
      expect(find.text('Reconnecting…'), findsOneWidget);
      expect(find.text('Line 2'), findsOneWidget);
    });
  });

  group('the page of', () {
    Future<FakeCoolify> show(
      WidgetTester tester,
      Widget page,
      Map<String, FakeRoute> routes,
    ) async {
      tester.view.physicalSize = const Size(1080, 9000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final coolify = FakeCoolify(routes);
      await tester.pumpWidget(
        coolify.scope(ShadApp(theme: buildLightTheme(), home: page)),
      );
      await tester.pumpAndSettle();
      return coolify;
    }

    testWidgets('a service has one per container, with its status', (
      tester,
    ) async {
      final coolify = await show(
        tester,
        const ServicePage(serviceUuid: 's1', fallbackTitle: 'Service'),
        {
          'GET /services/s1': (_) => FakeCoolify.json({
            'uuid': 's1',
            'name': 'stack',
            'status': 'running:healthy',
            'applications': [
              {'uuid': 'c1', 'name': 'web', 'status': 'running:healthy'},
            ],
            'databases': [
              {'uuid': 'c2', 'name': 'db', 'status': 'exited'},
            ],
          }),
          'GET /services/s1/logs': (_) => FakeCoolify.json({'logs': _line(1)}),
        },
      );
      await tester.tap(find.text('Logs'));
      await tester.pumpAndSettle();
      expect(find.byType(CoolLogView), findsNWidgets(2));
      expect(find.text('Exited'), findsOneWidget);
      await tester.tap(find.text('db'));
      await tester.pumpAndSettle();
      expect(find.text('db · 1 lines'), findsOneWidget);
      expect(coolify.requests.last.url.queryParameters, {
        'sub_service_name': 'db',
        'lines': '500',
        'show_timestamps': 'true',
      });
    });

    testWidgets('a database has one', (tester) async {
      final coolify = await show(
        tester,
        const DatabaseFormPage(
          serviceType: DatabaseServiceType.redis,
          databaseUuid: 'd1',
        ),
        {
          'GET /databases/d1': (_) => FakeCoolify.json({
            'uuid': 'd1',
            'name': 'cache',
            'status': 'running:healthy',
          }),
          'GET /databases/d1/logs': (_) => FakeCoolify.json({'logs': _line(1)}),
        },
      );
      await tester.tap(find.text('Logs'));
      await tester.pumpAndSettle();
      expect(find.text('Save changes'), findsNothing);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Logs · 1 lines'), findsOneWidget);
      expect(coolify.requests.last.url.path, endsWith('/databases/d1/logs'));
    });
  });
}
