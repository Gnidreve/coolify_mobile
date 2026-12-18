import 'dart:async';
import 'dart:convert';

import 'package:coolify_api/api.dart';
import 'package:coolify_mobile/core/services/favicon_service.dart';
import 'package:coolify_mobile/core/services/service_logo_service.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/projects/environment_resources_page.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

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
    http.Client fakeApi() => MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/applications')) {
        return http.Response(
          jsonEncode([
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
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (path.endsWith('/databases')) {
        return http.Response(
          jsonEncode([
            {
              'uuid': 'd1',
              'name': 'main-db',
              'type': 'standalone-postgresql',
              'status': 'exited:unhealthy',
              'environment_id': 7,
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (path.endsWith('/resources')) {
        return http.Response(
          jsonEncode([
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
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('not found', 404);
    });

    Future<void> pumpPage(WidgetTester tester) async {
      FlutterSecureStorage.setMockInitialValues({
        'coolify_base_url': 'https://coolify.test',
        'coolify_api_token': 'token',
      });
      await tester.pumpWidget(
        ShadApp(
          theme: buildLightTheme(),
          home: ProjectEnvironmentResourcesPage(
            projectName: 'Gesetz im Netz',
            projectUuid: 'p1',
            environment: Environment(id: 7, name: 'production', uuid: 'e1'),
            faviconService: FaviconService(
              client: MockClient((_) async => http.Response('', 404)),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('groups resources, shows type, status and repo, no dummy', (
      tester,
    ) async {
      await http.runWithClient(() => pumpPage(tester), fakeApi);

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
      final inner = fakeApi();
      final api = MockClient((request) async {
        arrived.add(request.url.path.split('/').last);
        if (arrived.containsAll({
          'applications',
          'databases',
          'resources',
          'services',
        })) {
          if (!allThere.isCompleted) allThere.complete();
        }
        await allThere.future;
        return http.Response.fromStream(
          await inner.send(http.Request(request.method, request.url)),
        );
      });

      await http.runWithClient(() => pumpPage(tester), () => api);

      expect(find.text('gesetzimnetz-web'), findsOneWidget);
    });

    testWidgets('a service asks for the logo of its template', (tester) async {
      final headers = {'content-type': 'application/json'};
      final api = MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/services')) {
          return http.Response(
            jsonEncode([
              {
                'uuid': 's1',
                'name': 'authentik-la4u56',
                'service_type': 'authentik',
                'environment_id': 7,
              },
            ]),
            200,
            headers: headers,
          );
        }
        if (path.endsWith('/resources')) {
          return http.Response(
            jsonEncode([
              {
                'uuid': 's1',
                'name': 'authentik-la4u56',
                'type': 'service',
                'status': 'exited',
                'environment_id': 7,
              },
            ]),
            200,
            headers: headers,
          );
        }
        return http.Response('[]', 200, headers: headers);
      });
      final logoPaths = <String>[];
      final logos = ServiceLogoService(
        baseUrl: () async => 'https://coolify.test',
        client: MockClient((request) async {
          logoPaths.add(request.url.path);
          return http.Response('nope', 404);
        }),
      );

      FlutterSecureStorage.setMockInitialValues({
        'coolify_base_url': 'https://coolify.test',
        'coolify_api_token': 'token',
      });
      await http.runWithClient(() async {
        await tester.pumpWidget(
          ShadApp(
            theme: buildLightTheme(),
            home: ProjectEnvironmentResourcesPage(
              projectName: 'p',
              projectUuid: 'p1',
              environment: Environment(id: 7, name: 'production', uuid: 'e1'),
              serviceLogoService: logos,
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pumpAndSettle();
      }, () => api);

      expect(find.text('authentik-la4u56'), findsOneWidget);
      expect(logoPaths, ['/svgs/authentik.svg']);
    });

    testWidgets('lists each group alphabetically, ignoring case', (
      tester,
    ) async {
      final api = MockClient((request) async {
        final path = request.url.path;
        final headers = {'content-type': 'application/json'};
        if (path.endsWith('/applications')) {
          return http.Response(
            jsonEncode([
              {'uuid': '1', 'name': 'Shoutrrr', 'environment_id': 7},
              {'uuid': '2', 'name': 'clone-of-goclaw', 'environment_id': 7},
              {'uuid': '3', 'name': 'LÖSCHEN Jaya', 'environment_id': 7},
              {'uuid': '4', 'name': 'authentik-app', 'environment_id': 7},
            ]),
            200,
            headers: headers,
          );
        }
        if (path.endsWith('/databases') || path.endsWith('/resources')) {
          return http.Response('[]', 200, headers: headers);
        }
        return http.Response('not found', 404);
      });
      await http.runWithClient(() => pumpPage(tester), () => api);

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
      await http.runWithClient(() => pumpPage(tester), fakeApi);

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

    testWidgets('has a search field and no New Resource button in the body', (
      tester,
    ) async {
      await http.runWithClient(() => pumpPage(tester), fakeApi);

      expect(find.text('Search resources'), findsOneWidget);
      expect(find.text('New Resource'), findsNothing);
    });
  });
}
