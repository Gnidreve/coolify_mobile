import 'dart:convert';

import 'package:coolify_mobile/pages/services/service_page.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  late FakeCoolify coolify;

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pump(WidgetTester tester, {bool sensitive = true}) async {
    coolify = FakeCoolify({
      'GET /services/s1': (_) => FakeCoolify.json({
        'uuid': 's1',
        'name': 'stack',
        'description': null,
        'status': 'running:healthy',
        'connect_to_docker_network': false,
        if (sensitive) 'docker_compose_raw': 'services: {}',
        'applications': [
          {
            'name': 'web',
            'image': 'nginx:1.27',
            'status': 'running:healthy',
            'fqdn': 'https://a.test,https://b.test',
          },
        ],
        'databases': [
          {'name': 'db', 'image': 'postgres:18', 'status': 'running:healthy'},
        ],
      }),
      'PATCH /services/s1': (_) => FakeCoolify.json({'uuid': 's1'}),
      'POST /services/s1/*': (_) => FakeCoolify.json({'message': 'queued'}),
    });
    tester.view.physicalSize = const Size(1080, 9000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      coolify.scope(
        ShadApp(
          theme: buildLightTheme(),
          builder: (context, child) => ShadSonner(child: child!),
          home: const ServicePage(serviceUuid: 's1', fallbackTitle: 'Service'),
        ),
      ),
    );
    await settle(tester);
  }

  Finder input(String key) => find.descendant(
    of: find.byWidgetPredicate((w) => w is ShadInputFormField && w.id == key),
    matching: find.byType(EditableText),
  );

  Future<void> openSection(WidgetTester tester, String title) async {
    await tester.tap(find.byKey(const Key('service-section')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title).last);
    await tester.pumpAndSettle();
  }

  testWidgets('shows the containers and saves only what changed', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('web'), findsOneWidget);
    expect(find.text('db'), findsOneWidget);

    await tester.enterText(input('name'), 'shop');
    await tester.enterText(input('docker_compose_raw'), 'services: {a: {}}');
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await settle(tester);

    final body = coolify.lastBody('PATCH /services/s1');
    expect(body.keys, unorderedEquals(['name', 'docker_compose_raw']));
    expect(
      utf8.decode(base64Decode(body['docker_compose_raw'] as String)),
      'services: {a: {}}',
    );
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('removing a domain sends the rest for that container', (
    tester,
  ) async {
    await pump(tester);
    await openSection(tester, 'Domains');
    await tester.tap(find.byKey(const Key('domains-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove https://a.test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await settle(tester);

    expect(coolify.lastBody('PATCH /services/s1'), {
      'urls': [
        {'name': 'web', 'url': 'https://b.test'},
      ],
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('what was typed stays across sections and tabs', (tester) async {
    await pump(tester);
    await tester.enterText(input('name'), 'shop');
    await openSection(tester, 'Danger Zone');
    // Nothing of this form to save here.
    expect(find.text('Save changes'), findsNothing);
    await tester.tap(find.text('Logs'));
    await tester.pumpAndSettle();
    expect(find.text('Save changes'), findsNothing);
    expect(find.text('Open'), findsNWidgets(2));
    await tester.tap(find.text('Config'));
    await tester.pumpAndSettle();
    await openSection(tester, 'Domains');
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    expect(coolify.lastBody('PATCH /services/s1'), {'name': 'shop'});
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('says why the compose file is missing', (tester) async {
    await pump(tester, sensitive: false);
    expect(input('docker_compose_raw'), findsNothing);
    expect(find.textContaining('read:sensitive'), findsOneWidget);
  });

  testWidgets('stopping asks first', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Open actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(coolify.writes, isEmpty);
    await tester.tap(find.widgetWithText(ShadButton, 'Stop'));
    await tester.pumpAndSettle();
    await settle(tester);

    expect(coolify.writes.single.url.path, endsWith('/services/s1/stop'));
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('an action counts as done when only the status fails to load', (
    tester,
  ) async {
    await pump(tester);
    coolify.on('GET /services/s1', (_) => http.Response('down', 500));
    await tester.tap(find.byTooltip('Open actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restart'));
    await tester.pumpAndSettle();
    await settle(tester);

    expect(coolify.writes, hasLength(1));
    expect(find.text('queued'), findsOneWidget);
    expect(find.text('Action failed'), findsNothing);
    expect(find.text('stack'), findsWidgets);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a domain in use is sent again once confirmed', (tester) async {
    await pump(tester);
    coolify.on(
      'PATCH /services/s1',
      (request) => request.body.contains('force_domain_override')
          ? FakeCoolify.json({'uuid': 's1'})
          : FakeCoolify.json({
              'message': 'Domain conflicts detected.',
              'conflicts': [
                {
                  'domain': 'https://b.test',
                  'resource_name': 'shop',
                  'resource_type': 'application',
                },
              ],
            }, 409),
    );
    await openSection(tester, 'Domains');
    await tester.tap(find.byKey(const Key('domains-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove https://a.test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Used by shop (application)'), findsOneWidget);
    await tester.tap(find.text('Proceed anyway'));
    await tester.pump();
    await settle(tester);

    expect(coolify.lastBody('PATCH /services/s1'), {
      'urls': [
        {'name': 'web', 'url': 'https://b.test'},
      ],
      'force_domain_override': true,
    });
    await tester.pump(const Duration(seconds: 10));
  });
}
