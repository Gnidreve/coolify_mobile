import 'dart:async';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/core/services/favicon_service.dart';
import 'package:coolify_mobile/core/services/service_logo_service.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/projects/environment_resources_page.dart';
import 'package:coolify_mobile/pages/services/service_page.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  group('favicon parsing', () {
    test('takes the first domain and adds a scheme', () {
      expect(
        pageUriFromFqdn('https://app.example.com, https://b.example.com'),
        Uri.parse('https://app.example.com'),
      );
      expect(
        pageUriFromFqdn('app.example.com'),
        Uri.parse('https://app.example.com'),
      );
      expect(pageUriFromFqdn(''), isNull);
      expect(pageUriFromFqdn('ftp://example.com'), isNull);
    });

    test('reads icon links in any attribute order and resolves them', () {
      const html = '''
<html><head>
<link rel="stylesheet" href="/app.css">
<link href="/apple.png" rel="apple-touch-icon">
<link rel='shortcut icon' type="image/svg+xml" href='/logo.svg'>
<link rel="icon" href="https://cdn.example.com/f.png">
</head></html>''';
      final icons = iconUrisFromHtml(html, Uri.parse('https://example.com'));
      expect(icons.map((u) => u.toString()), [
        'https://example.com/logo.svg',
        'https://cdn.example.com/f.png',
        'https://example.com/apple.png',
      ]);
    });

    test('ignores javascript and data urls', () {
      const html =
          '<link rel="icon" href="data:image/png;base64,AAAA">'
          '<link rel="icon" href="javascript:alert(1)">';
      expect(iconUrisFromHtml(html, Uri.parse('https://example.com')), isEmpty);
    });

    test('falls back to /favicon.ico when the page has no icon link', () async {
      final requested = <String>[];
      final service = FaviconService(
        client: MockClient((request) async {
          requested.add(request.url.path);
          if (request.url.path == '/favicon.ico') {
            return http.Response.bytes(
              [1, 2, 3],
              200,
              headers: {'content-type': 'image/x-icon'},
            );
          }
          return http.Response(
            '<html></html>',
            200,
            headers: {'content-type': 'text/html'},
          );
        }),
      );
      final icon = await service.fetch('app.example.com');
      expect(icon, isNotNull);
      expect(icon!.isSvg, isFalse);
      expect(requested, ['', '/favicon.ico']);
    });

    test('a miss is cached and does not throw', () async {
      var calls = 0;
      final service = FaviconService(
        client: MockClient((request) async {
          calls++;
          return http.Response('nope', 404);
        }),
      );
      expect(await service.fetch('gone.example.com'), isNull);
      final first = calls;
      expect(await service.fetch('gone.example.com'), isNull);
      expect(calls, first);
    });
  });

  group('service logos', () {
    const svg = '<svg xmlns="http://www.w3.org/2000/svg"></svg>';

    test('tries the full template name, then the name before -with-', () {
      expect(logoNameCandidates('authentik'), ['authentik']);
      expect(logoNameCandidates('nextcloud-with-postgres'), [
        'nextcloud-with-postgres',
        'nextcloud',
      ]);
    });

    test(
      'loads /svgs/<type>.svg from the instance without the token',
      () async {
        final requests = <http.Request>[];
        final service = ServiceLogoService(
          baseUrl: () async => 'https://coolify.test',
          client: MockClient((request) async {
            requests.add(request);
            return http.Response(
              svg,
              200,
              headers: {'content-type': 'image/svg+xml'},
            );
          }),
        );

        final logo = await service.fetch('authentik');
        expect(logo, isNotNull);
        expect(logo!.isSvg, isTrue);
        expect(
          requests.single.url.toString(),
          'https://coolify.test/svgs/authentik.svg',
        );
        expect(requests.single.headers.containsKey('authorization'), isFalse);
      },
    );

    test('falls back to the shorter name and rejects HTML answers', () async {
      final paths = <String>[];
      final service = ServiceLogoService(
        baseUrl: () async => 'https://coolify.test',
        client: MockClient((request) async {
          paths.add(request.url.path);
          if (request.url.path == '/svgs/nextcloud.svg') {
            return http.Response(svg, 200);
          }
          // A catch-all page answers 200 with HTML.
          return http.Response('<html>app</html>', 200);
        }),
      );

      final logo = await service.fetch('nextcloud-with-postgres');
      expect(logo, isNotNull);
      expect(paths, [
        '/svgs/nextcloud-with-postgres.svg',
        '/svgs/nextcloud.svg',
      ]);
    });

    test(
      'services without a template and misses give null, misses are cached',
      () async {
        var calls = 0;
        final service = ServiceLogoService(
          baseUrl: () async => 'https://coolify.test',
          client: MockClient((request) async {
            calls++;
            return http.Response('nope', 404);
          }),
        );

        expect(await service.fetch(null), isNull);
        expect(await service.fetch(''), isNull);
        expect(calls, 0);
        expect(await service.fetch('unknown'), isNull);
        final first = calls;
        expect(await service.fetch('unknown'), isNull);
        expect(calls, first);
      },
    );
  });

  test('database engines are recognised with the standalone- prefix', () {
    expect(
      DatabaseServiceType.fromApiValue('standalone-postgresql'),
      DatabaseServiceType.postgresql,
    );
    expect(
      DatabaseServiceType.fromApiValue('standalone-sqlite'),
      DatabaseServiceType.sqlite,
    );
    expect(
      DatabaseServiceType.fromApiValue('postgresql'),
      DatabaseServiceType.postgresql,
    );
  });

  group('environment page', () {
    Map<String, FakeRoute> defaultRoutes() => {
      'GET /applications': (_) => FakeCoolify.json([
        {
          'uuid': 'a1',
          'name': 'gesetzimnetz-web',
          'status': 'running:healthy',
          'fqdn': 'https://gesetzimnetz.de',
          'git_repository': 'Gnidreve/gesetzimnetz',
          'build_pack': 'nixpacks',
          'environment_id': 7,
        },
        {
          'uuid': 'a2',
          'name': 'other-env-app',
          'status': 'running',
          'environment_id': 99,
        },
      ]),
      'GET /databases': (_) => FakeCoolify.json([
        {
          'uuid': 'd1',
          'name': 'main-db',
          'type': 'standalone-postgresql',
          'status': 'exited:unhealthy',
          'environment_id': 7,
        },
      ]),
      'GET /resources': (_) => FakeCoolify.json([
        {
          'uuid': 's1',
          'name': 'supabase-stack',
          'type': 'service',
          'status': 'running:healthy',
          'environment_id': 7,
        },
        {
          'uuid': 'a1',
          'name': 'gesetzimnetz-web',
          'type': 'application',
          'status': 'running',
          'environment_id': 7,
        },
      ]),
    };

    Future<void> pumpPage(
      WidgetTester tester,
      FakeCoolify coolify, {
      ServiceLogoService? serviceLogoService,
      int settleMs = 200,
    }) async {
      await tester.pumpWidget(
        coolify.scope(
          ShadApp(
            theme: buildLightTheme(),
            home: ProjectEnvironmentResourcesPage(
              projectName: 'Gesetz im Netz',
              projectUuid: 'p1',
              environment: Environment(id: 7, name: 'production', uuid: 'e1'),
              faviconService: FaviconService(
                client: MockClient((_) async => http.Response('', 404)),
              ),
              serviceLogoService: serviceLogoService,
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(Duration(milliseconds: settleMs)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('groups resources, shows type, status and repo, no dummy', (
      tester,
    ) async {
      await pumpPage(tester, FakeCoolify(defaultRoutes()));

      expect(find.text('Applications'), findsOneWidget);
      expect(find.text('Databases'), findsOneWidget);
      expect(find.text('Services'), findsOneWidget);
      expect(find.text('gesetzimnetz-web'), findsOneWidget);
      expect(find.text('other-env-app'), findsNothing);
      expect(find.text('Gnidreve/gesetzimnetz'), findsOneWidget);
      expect(find.text('https://gesetzimnetz.de'), findsOneWidget);
      expect(find.text('Application'), findsOneWidget);
      expect(find.text('Database'), findsOneWidget);
      expect(find.text('Service'), findsOneWidget);
      expect(find.text('Running'), findsNWidgets(2));
      expect(find.text('Exited'), findsOneWidget);
      expect(find.text('supabase-stack'), findsOneWidget);
      expect(find.text('Supabase Stack'), findsNothing);
      expect(find.textContaining('72.60'), findsNothing);
    });

    testWidgets('the four lists are requested at once, not one by one', (
      tester,
    ) async {
      // Every answer waits until all four requests have arrived: loaded one
      // after the other, the page would never get past the first.
      final arrived = <String>{};
      final allThere = Completer<void>();
      FakeRoute gated(String name, FakeRoute answer) => (request) async {
        arrived.add(name);
        if (arrived.containsAll({
          'applications',
          'databases',
          'resources',
          'services',
        })) {
          if (!allThere.isCompleted) allThere.complete();
        }
        await allThere.future;
        return answer(request);
      };
      final routes = defaultRoutes();
      final coolify = FakeCoolify({
        for (final name in ['applications', 'databases', 'resources'])
          'GET /$name': gated(name, routes['GET /$name']!),
        'GET /services': gated(
          'services',
          (_) => http.Response('not found', 404),
        ),
      });

      await pumpPage(tester, coolify);

      expect(find.text('gesetzimnetz-web'), findsOneWidget);
    });

    testWidgets('a service asks for the logo of its template', (tester) async {
      final coolify = FakeCoolify({
        'GET /services': (_) => FakeCoolify.json([
          {
            'uuid': 's1',
            'name': 'authentik-la4u56',
            'service_type': 'authentik',
            'environment_id': 7,
          },
        ]),
        'GET /resources': (_) => FakeCoolify.json([
          {
            'uuid': 's1',
            'name': 'authentik-la4u56',
            'type': 'service',
            'status': 'exited',
            'environment_id': 7,
          },
        ]),
        'GET /applications': (_) => FakeCoolify.json([]),
        'GET /databases': (_) => FakeCoolify.json([]),
      });
      final logoPaths = <String>[];
      final logos = ServiceLogoService(
        baseUrl: () async => 'https://coolify.test',
        client: MockClient((request) async {
          logoPaths.add(request.url.path);
          return http.Response('nope', 404);
        }),
      );

      await pumpPage(tester, coolify, serviceLogoService: logos, settleMs: 300);

      expect(find.text('authentik-la4u56'), findsOneWidget);
      expect(logoPaths, ['/svgs/authentik.svg']);
    });

    testWidgets('lists each group alphabetically, ignoring case', (
      tester,
    ) async {
      final coolify = FakeCoolify({
        'GET /applications': (_) => FakeCoolify.json([
          {'uuid': '1', 'name': 'Shoutrrr', 'environment_id': 7},
          {'uuid': '2', 'name': 'clone-of-goclaw', 'environment_id': 7},
          {'uuid': '3', 'name': 'LÖSCHEN Jaya', 'environment_id': 7},
          {'uuid': '4', 'name': 'authentik-app', 'environment_id': 7},
        ]),
        'GET /databases': (_) => FakeCoolify.json([]),
        'GET /resources': (_) => FakeCoolify.json([]),
      });
      await pumpPage(tester, coolify);

      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      final order = [
        'authentik-app',
        'clone-of-goclaw',
        'LÖSCHEN Jaya',
        'Shoutrrr',
      ];
      for (var i = 0; i < order.length - 1; i++) {
        expect(top(order[i]), lessThan(top(order[i + 1])));
      }
    });

    testWidgets('search filters across groups and hides empty ones', (
      tester,
    ) async {
      await pumpPage(tester, FakeCoolify(defaultRoutes()));

      await tester.enterText(find.byType(EditableText), 'postgres');
      await tester.pumpAndSettle();
      expect(find.text('main-db'), findsOneWidget);
      expect(find.text('gesetzimnetz-web'), findsNothing);
      expect(find.text('Applications'), findsNothing);
      expect(find.text('Services'), findsNothing);

      await tester.enterText(find.byType(EditableText), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No resources match your search.'), findsOneWidget);
    });

    testWidgets('coming back shows the new name and status', (tester) async {
      var name = 'supabase-stack';
      var fails = false;
      var answer = Completer<void>()..complete();
      final coolify = FakeCoolify({
        ...defaultRoutes(),
        'GET /resources': (_) async {
          await answer.future;
          if (fails) return http.Response('down', 500);
          return FakeCoolify.json([
            {
              'uuid': 's1',
              'name': name,
              'type': 'service',
              'status': 'running:healthy',
              'environment_id': 7,
            },
          ]);
        },
        'GET /services/s1': (_) => FakeCoolify.json({
          'uuid': 's1',
          'name': name,
          'applications': [],
          'databases': [],
        }),
      });
      await pumpPage(tester, coolify);
      Future<void> openAndReturn() async {
        await tester.tap(find.text(name));
        await tester.pumpAndSettle();
        name = 'renamed';
        answer = Completer<void>();
        await tester.binding.handlePopRoute();
        // Until the closed page has slid away.
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(find.byType(ServicePage), findsNothing);
      }

      final before = name;
      await openAndReturn();
      // The list stays on screen while it loads.
      expect(find.text(before), findsOneWidget);
      answer.complete();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
      expect(find.text('renamed'), findsOneWidget);

      fails = true;
      await openAndReturn();
      answer.complete();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
      expect(find.text('renamed'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('a service card opens the service', (tester) async {
      final coolify = FakeCoolify({
        ...defaultRoutes(),
        'GET /services/s1': (_) => FakeCoolify.json({
          'uuid': 's1',
          'name': 'supabase-stack',
          'applications': [],
          'databases': [],
        }),
      });
      await pumpPage(tester, coolify);
      await tester.tap(find.text('supabase-stack'));
      await tester.pumpAndSettle();
      expect(find.byType(ServicePage), findsOneWidget);
    });

    testWidgets('a created database opens, back shows the reloaded list', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final coolify = FakeCoolify({
        ...defaultRoutes(),
        'GET /servers': (_) => FakeCoolify.json([
          {
            'uuid': 'srv',
            'name': 'localhost',
            'settings': {'is_reachable': true, 'is_usable': true},
          },
        ]),
        'GET /servers/srv/destinations': (_) => FakeCoolify.json([
          {
            'uuid': 'dest',
            'name': 'Coolify',
            'network': 'coolify',
            'type': 'standalone',
          },
        ]),
        'POST /databases/mysql': (_) => FakeCoolify.json({'uuid': 'new'}, 201),
        'GET /databases/new': (_) => FakeCoolify.json({
          'uuid': 'new',
          'name': 'mysql-database-x1',
          'status': 'exited',
        }),
      });
      Future<void> settle() async {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pumpAndSettle();
      }

      await pumpPage(tester, coolify);
      await tester.tap(find.byIcon(LucideIcons.plus).first);
      await settle();
      await tester.tap(find.text('MySQL'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      for (var i = 0; i < 3; i++) {
        await settle();
      }

      expect(find.byType(DatabaseFormPage), findsOneWidget);
      expect(find.text('mysql-database-x1'), findsWidgets);
      final loads = coolify.sent('GET /databases').length;

      await tester.binding.handlePopRoute();
      await settle();
      expect(find.text('gesetzimnetz-web'), findsOneWidget);
      expect(coolify.sent('GET /databases').length, loads + 1);
    });

    testWidgets('has a search field and no New Resource button in the body', (
      tester,
    ) async {
      await pumpPage(tester, FakeCoolify(defaultRoutes()));

      expect(find.text('Search resources'), findsOneWidget);
      expect(find.text('New Resource'), findsNothing);
    });
  });
}
