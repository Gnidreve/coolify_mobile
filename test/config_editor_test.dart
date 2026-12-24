import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/application_config_section_editor.dart';
import 'package:coolify_mobile/components/choice_field.dart';
import 'package:coolify_mobile/components/domain_conflict_dialog.dart';
import 'package:coolify_mobile/pages/projects/application_config_schema.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  final coolify = FakeCoolify({
    '* /applications/a1': (request) => FakeCoolify.json({
      'uuid': 'a1',
      'name': 'web',
      'description': request.method == 'PATCH' ? 'changed' : 'old',
    }),
  });

  List<http.Request> patches() => coolify.sent('PATCH /applications/a1');

  Future<void> pumpEditor(
    WidgetTester tester, {
    List<ApplicationConfigFieldDefinition>? fields,
    Map<String, dynamic> raw = const {},
  }) async {
    tester.view.physicalSize = const Size(1080, 40000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    coolify.requests.clear();

    await tester.pumpWidget(
      coolify.scope(
        ShadApp(
          theme: buildLightTheme(),
          builder: (context, child) => ShadSonner(child: child!),
          home: Scaffold(
            body: ApplicationConfigSectionEditor(
              application: ApplicationDetails({
                'uuid': 'a1',
                'name': 'web',
                'description': 'old',
                ...raw,
              }),
              groups: fields == null
                  ? [
                      ...ApplicationConfigSchema.generalGroups,
                      ...ApplicationConfigSchema.domainsGroups,
                    ]
                  : const [],
              fields: fields ?? const [],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
  }

  test('server and destination are not editable after creation', () {
    // Picked once in the create wizard; no section may offer to change them.
    for (final key in ['server_uuid', 'destination_uuid']) {
      final field = ApplicationConfigSchema.allDefinitions.firstWhere(
        (field) => field.key == key,
      );
      expect(field.hidden, isTrue, reason: key);
    }
    final shown = [
      for (final group in [
        ...ApplicationConfigSchema.generalGroups,
        ...ApplicationConfigSchema.domainsGroups,
        ...ApplicationConfigSchema.advancedGroups,
        ...ApplicationConfigSchema.healthCheckGroups,
        ...ApplicationConfigSchema.gitGroups,
        ...ApplicationConfigSchema.webhookGroups,
        ...ApplicationConfigSchema.limitsGroups,
      ])
        ...group.fields,
    ].map((field) => field.key);
    expect(shown, isNot(contains('destination_uuid')));
    expect(shown, isNot(contains('server_uuid')));
  });

  testWidgets('there is nothing to save without changes', (tester) async {
    await pumpEditor(tester);
    expect(find.text('Save changes'), findsNothing);
  });

  testWidgets('saving sends only the fields that changed', (tester) async {
    await pumpEditor(tester);

    await tester.enterText(
      find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is ShadInputFormField && w.id == 'description',
        ),
        matching: find.byType(EditableText),
      ),
      'changed',
    );
    await tapSave(tester);

    expect(patches(), hasLength(1));
    expect(patches().single.url.path, '/api/v1/applications/a1');
    expect(jsonDecode(patches().single.body), {'description': 'changed'});
    await tester.pump(const Duration(seconds: 10));
  });

  Finder input(String key) => find.descendant(
    of: find.byWidgetPredicate((w) => w is ShadInputFormField && w.id == key),
    matching: find.byType(EditableText),
  );

  testWidgets('emptying a text field clears it', (tester) async {
    await pumpEditor(tester);
    await tester.enterText(input('description'), '');
    await tapSave(tester);

    expect(jsonDecode(patches().single.body), {'description': null});
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a number Coolify needs cannot be emptied', (tester) async {
    await pumpEditor(
      tester,
      fields: ApplicationConfigSchema.healthCheckGroups
          .expand((g) => g.fields)
          .toList(),
      raw: {'health_check_interval': 30},
    );
    await tester.enterText(input('health_check_interval'), '');
    await tapSave(tester);

    expect(patches(), isEmpty);
    expect(find.text('Interval (seconds) must not be empty.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a number that is none sends nothing and says why', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      fields: ApplicationConfigSchema.healthCheckGroups
          .expand((g) => g.fields)
          .toList(),
      raw: {'health_check_interval': 30},
    );
    await tester.enterText(input('health_check_interval'), 'soon');
    await tapSave(tester);

    expect(patches(), isEmpty);
    expect(
      find.text('Interval (seconds) must be a whole number.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('switches show the settings of the application', (tester) async {
    await pumpEditor(
      tester,
      fields: [
        ...ApplicationConfigSchema.advancedGroups.expand((g) => g.fields),
        ...ApplicationConfigSchema.domainsGroups.expand((g) => g.fields),
        ...ApplicationConfigSchema.generalGroups.expand((g) => g.fields),
      ],
      raw: {
        'build_pack': 'railpack',
        'settings': {
          'is_force_https_enabled': true,
          'is_auto_deploy_enabled': true,
          'is_static': false,
          'is_build_server_enabled': true,
        },
      },
    );
    expect(find.text('Deploy on push (webhooks)'), findsOneWidget);
    expect(find.text('Available build server (auto-select)'), findsOneWidget);
    expect(find.text('Dynamic'), findsOneWidget);

    await tester.tap(find.text('Enabled'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Disabled').last);
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(jsonDecode(patches().single.body), {
      'is_force_https_enabled': false,
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('labels and Dockerfile are plain here, encoded in the request', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      fields: [
        ...ApplicationConfigSchema.advancedGroups.expand((g) => g.fields),
        ...ApplicationConfigSchema.domainsGroups.expand((g) => g.fields),
        ...ApplicationConfigSchema.generalGroups.expand((g) => g.fields),
      ],
      raw: {
        'build_pack': 'dockerfile',
        'custom_labels': base64Encode(utf8.encode('a=1')),
        'dockerfile': 'FROM nginx',
      },
    );
    expect(find.text('a=1'), findsOneWidget);
    await tester.enterText(input('custom_labels'), 'a=2');
    await tester.enterText(input('dockerfile'), 'FROM caddy');
    await tapSave(tester);
    expect(jsonDecode(patches().single.body), {
      'custom_labels': base64Encode(utf8.encode('a=2')),
      'dockerfile': base64Encode(utf8.encode('FROM caddy')),
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('Railpack can be picked, Nixpacks is marked deprecated', (
    tester,
  ) async {
    await pumpEditor(tester, raw: {'build_pack': 'nixpacks'});
    expect(find.text('Nixpacks is deprecated'), findsOneWidget);

    await tester.tap(find.text('Nixpacks (deprecated)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Railpack').last);
    await tester.pumpAndSettle();
    expect(find.text('Nixpacks is deprecated'), findsNothing);
    await tapSave(tester);
    expect(jsonDecode(patches().single.body), {'build_pack': 'railpack'});
    await tester.pump(const Duration(seconds: 10));
  });

  /// Every editable field the sections offer for [raw].
  Set<String> shown(Map<String, dynamic> raw) {
    final build = ApplicationBuild.of(raw);
    return {
      for (final field in [
        ...ApplicationConfigSchema.generalGroups.expand((g) => g.fields),
        ...ApplicationConfigSchema.advancedGroups.expand((g) => g.fields),
        ...ApplicationConfigSchema.domainsGroups.expand((g) => g.fields),
      ])
        if (field.editable && !field.hidden && build.shows(field.key))
          field.key,
    };
  }

  test('each kind of application has its own fields', () {
    const commands = ['install_command', 'build_command', 'start_command'];

    final railpack = shown({'build_pack': 'railpack'});
    expect(railpack, containsAll([...commands, 'publish_directory']));
    expect(railpack, isNot(contains('dockerfile')));
    expect(railpack, isNot(contains('dockerfile_location')));
    expect(railpack, isNot(contains('docker_compose_location')));

    final static = shown({'build_pack': 'static'});
    expect(static, containsAll(['base_directory', 'ports_exposes']));
    expect(static.intersection(commands.toSet()), isEmpty);

    final dockerfile = shown({'build_pack': 'dockerfile'});
    expect(
      dockerfile,
      containsAll(['build_pack', 'dockerfile_location', 'watch_paths']),
    );
    expect(dockerfile, isNot(contains('dockerfile')));

    final inline = shown({'build_pack': 'dockerfile', 'dockerfile': 'FROM a'});
    expect(inline, containsAll(['dockerfile', 'dockerfile_target_build']));
    for (final key in ['build_pack', 'dockerfile_location', 'watch_paths']) {
      expect(inline, isNot(contains(key)));
    }

    final image = shown({'build_pack': 'dockerimage'});
    expect(image, containsAll(['docker_registry_image_name', 'domains']));
    for (final key in ['build_pack', 'base_directory', 'use_build_server']) {
      expect(image, isNot(contains(key)));
    }

    final compose = shown({'build_pack': 'dockercompose'});
    expect(
      compose,
      containsAll(['docker_compose_location', 'docker_compose_domains']),
    );
    for (final key in ['ports_exposes', 'custom_labels', 'redirect']) {
      expect(compose, isNot(contains(key)));
    }
  });

  test('an inline Dockerfile is recognised without read:sensitive', () {
    final build = ApplicationBuild.of({
      'build_pack': 'dockerfile',
      'git_repository': 'coollabsio/coolify',
    });
    expect(build.isGit, isFalse);
  });

  test('watch paths are for private repositories', () {
    expect(
      shown({
        'build_pack': 'railpack',
        'source_id': 0,
        'source_type': r'App\Models\GithubApp',
      }),
      isNot(contains('watch_paths')),
    );
  });

  Future<void> pick(WidgetTester tester, String from, String to) async {
    await tester.tap(find.text(from));
    await tester.pumpAndSettle();
    await tester.tap(find.text(to).last);
    await tester.pumpAndSettle();
  }

  testWidgets('switching the build pack drops what the old one used', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      raw: {
        'build_pack': 'railpack',
        'ports_exposes': '3000',
        'settings': {'is_static': true, 'is_spa': false},
      },
    );
    await tester.enterText(input('install_command'), 'npm ci');
    await pick(tester, 'Railpack', 'Dockerfile');
    expect(input('install_command'), findsNothing);
    expect(input('dockerfile_location'), findsOneWidget);
    await tapSave(tester);

    expect(jsonDecode(patches().single.body), {
      'build_pack': 'dockerfile',
      'is_static': false,
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a static site takes port 80 and gives the old one back', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      raw: {'build_pack': 'railpack', 'ports_exposes': '4000'},
    );
    String port() =>
        tester.widget<EditableText>(input('ports_exposes')).controller.text;

    await pick(tester, 'Dynamic', 'Static');
    expect(port(), '80');
    await pick(tester, 'Static', 'Dynamic');
    expect(port(), '4000');
    await pick(tester, 'Dynamic', 'SPA (single-page application)');
    await tapSave(tester);

    expect(jsonDecode(patches().single.body), {
      'is_static': true,
      'is_spa': true,
      'ports_exposes': '80',
    });
    await tester.pump(const Duration(seconds: 10));
  });

  group('Nginx configuration', () {
    const nginx = 'custom_nginx_configuration';
    const spa = {
      'build_pack': 'railpack',
      'settings': {'is_static': true, 'is_spa': true},
      nginx: 'server { listen 80; }',
    };
    String text(WidgetTester tester) =>
        tester.widget<EditableText>(input(nginx)).controller.text;

    testWidgets('is sent encoded', (tester) async {
      await pumpEditor(tester, raw: spa);
      await tester.enterText(input(nginx), 'server {}');
      await tapSave(tester);
      expect(jsonDecode(patches().single.body), {
        nginx: base64Encode(utf8.encode('server {}')),
      });
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('can be emptied to get the default', (tester) async {
      await pumpEditor(tester, raw: spa);
      await tester.enterText(input(nginx), '');
      await tapSave(tester);
      expect(jsonDecode(patches().single.body), {nginx: null});
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('goes with the site type it was made for', (tester) async {
      await pumpEditor(tester, raw: spa);
      const spaLabel = 'SPA (single-page application)';
      await pick(tester, spaLabel, 'Static');
      expect(text(tester), isEmpty);
      await pick(tester, 'Static', spaLabel);
      expect(text(tester), 'server { listen 80; }');

      // Also when the field is gone with the new site type.
      await pick(tester, spaLabel, 'Dynamic');
      expect(input(nginx), findsNothing);
      await tapSave(tester);
      final body = jsonDecode(patches().single.body) as Map;
      expect(body.containsKey(nginx), isTrue);
      expect(body[nginx], isNull);
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('says when the token may not read it', (tester) async {
      await pumpEditor(tester, raw: {...spa}..remove(nginx));
      expect(find.textContaining('no read:sensitive'), findsOneWidget);
    });

    testWidgets('is only for static sites', (tester) async {
      await pumpEditor(tester, raw: {'build_pack': 'railpack', nginx: 'x'});
      expect(input(nginx), findsNothing);
      await pumpEditor(tester, raw: {'build_pack': 'static', nginx: 'x'});
      expect(input(nginx), findsOneWidget);
    });
  });

  Future<void> setDomain(
    WidgetTester tester,
    String service, {
    String? remove,
    String? add,
  }) async {
    await tester.tap(find.byKey(Key('domains-$service-field')));
    await tester.pumpAndSettle();
    expect(find.text('Domains for $service'), findsOneWidget);
    if (remove != null) await tester.tap(find.byTooltip('Remove $remove'));
    if (add != null) {
      await tester.enterText(find.byKey(const Key('domain-input')), add);
    }
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('domains-apply')));
    await tester.pumpAndSettle();
  }

  const compose = {
    'build_pack': 'dockercompose',
    'docker_compose_raw':
        'services:\n'
        '  web-app:\n    build: .\n'
        '  api:\n    image: ghcr.io/acme/api:1\n'
        '  db:\n    image: docker.io/library/postgres:17\n',
    'docker_compose_domains':
        '{"web_app":{"domain":"https://a.test","redirect":"www"}}',
  };

  testWidgets('each service has its domains, and a save keeps the others', (
    tester,
  ) async {
    await pumpEditor(tester, raw: compose);
    expect(find.byKey(const Key('domains-field')), findsNothing);
    expect(find.byKey(const Key('domains-db-field')), findsNothing);

    await setDomain(tester, 'api', add: 'api.test');
    expect(find.text('Not saved'), findsOneWidget);
    await tapSave(tester);

    // Everything is replaced by what is sent, under the name in the file.
    expect(jsonDecode(patches().single.body), {
      'docker_compose_domains': [
        {'name': 'web-app', 'domain': 'https://a.test', 'redirect': 'www'},
        {'name': 'api', 'domain': 'https://api.test'},
      ],
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('removing the last domain still names the service', (
    tester,
  ) async {
    await pumpEditor(tester, raw: compose);
    await setDomain(tester, 'web-app', remove: 'https://a.test');
    await tapSave(tester);
    expect(jsonDecode(patches().single.body), {
      'docker_compose_domains': [
        {'name': 'web-app', 'domain': '', 'redirect': 'www'},
      ],
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('says why services are missing', (tester) async {
    await pumpEditor(tester, raw: {...compose}..remove('docker_compose_raw'));
    expect(find.byKey(const Key('domains-web_app-field')), findsOneWidget);
    expect(find.textContaining('read:sensitive'), findsOneWidget);

    await pumpEditor(tester, raw: {'build_pack': 'dockercompose'});
    await tester.pumpWidget(const SizedBox());
    await pumpEditor(
      tester,
      raw: {'build_pack': 'dockercompose', 'docker_compose_raw': null},
    );
    expect(find.textContaining('not loaded the compose file'), findsOneWidget);
  });

  testWidgets('leaving Compose asks first', (tester) async {
    await pumpEditor(tester, raw: compose);
    await pick(tester, 'Docker Compose', 'Railpack');
    await tapSave(tester);
    await tester.pumpAndSettle();
    expect(find.text('Switch to Railpack?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(patches(), isEmpty);

    await tapSave(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch and delete'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    expect(jsonDecode(patches().single.body), {'build_pack': 'railpack'});
    await tester.pump(const Duration(seconds: 10));
  });

  test('leaving a Dockerfile only warns when something is lost', () {
    String? lost(Map<String, dynamic> raw) => ApplicationBuild.of({
      'build_pack': 'dockerfile',
      ...raw,
    }, buildPack: 'railpack').lostOnSwitch(raw);
    expect(lost({'dockerfile_location': '/Dockerfile'}), isNull);
    expect(
      lost({'dockerfile_location': '/a/Dockerfile'}),
      contains('/a/Dockerfile'),
    );
    expect(lost({'dockerfile_target_build': 'prod'}), contains('prod'));
  });

  group('a domain that is in use', () {
    setUp(
      () => coolify.on(
        '* /applications/a1',
        (request) =>
            request.method == 'GET' ||
                request.body.contains('force_domain_override')
            ? FakeCoolify.json({'uuid': 'a1'})
            : FakeCoolify.json({
                'message': 'Domain conflicts detected.',
                'conflicts': [
                  {
                    'domain': 'https://b.test',
                    'resource_name': 'shop',
                    'resource_type': 'application',
                    'service_name': 'web',
                  },
                ],
              }, 409),
      ),
    );
    tearDown(
      () => coolify.on(
        '* /applications/a1',
        (_) => FakeCoolify.json({'uuid': 'a1'}),
      ),
    );

    Future<void> saveConflict(WidgetTester tester) async {
      await pumpEditor(tester, raw: compose);
      await setDomain(tester, 'api', add: 'b.test');
      await tapSave(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Domain already in use'), findsOneWidget);
      expect(find.text('Used by shop (application: web)'), findsOneWidget);
    }

    testWidgets('is sent again once confirmed', (tester) async {
      await saveConflict(tester);
      await tester.tap(find.text('Proceed anyway'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();

      final first = jsonDecode(patches().first.body) as Map;
      expect(patches(), hasLength(2));
      expect(jsonDecode(patches().last.body), {
        ...first,
        'force_domain_override': true,
      });
      expect(find.text('Application updated.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('stays unsaved when cancelled', (tester) async {
      await saveConflict(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(patches(), hasLength(1));
      expect(find.text('Not saved'), findsOneWidget);
      expect(find.text('Save changes'), findsOneWidget);
    });
  });

  test('other refusals are no domain conflict', () {
    expect(domainConflictsOf(ApiException(409, '{"message":"x"}')), isEmpty);
    expect(domainConflictsOf(ApiException(409, 'x')), isEmpty);
    expect(domainConflictsOf(ApiException(422, '{"conflicts":[{}]}')), isEmpty);
  });

  testWidgets('Compose gets its default file, a reset undoes everything', (
    tester,
  ) async {
    await pumpEditor(tester, raw: {'build_pack': 'railpack'});
    await pick(tester, 'Railpack', 'Docker Compose');
    await tapSave(tester);
    expect(jsonDecode(patches().single.body), {
      'build_pack': 'dockercompose',
      'docker_compose_location': '/docker-compose.yaml',
    });
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpWidget(const SizedBox());

    await pumpEditor(tester, raw: {'build_pack': 'railpack'});
    await pick(tester, 'No redirect', 'Redirect to www');
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('No redirect'), findsOneWidget);
  });

  testWidgets('choices and switches of the other sections are sent', (
    tester,
  ) async {
    final fields = [
      for (final group in [
        ...ApplicationConfigSchema.advancedGroups,
        ...ApplicationConfigSchema.healthCheckGroups,
      ])
        ...group.fields,
    ];
    await pumpEditor(
      tester,
      fields: fields,
      raw: {'build_pack': 'railpack', 'health_check_scheme': 'http'},
    );
    await pick(tester, 'HTTP', 'HTTPS');
    final choices = find.byType(ChoiceField<bool>);
    if (choices.evaluate().isNotEmpty) {
      await tester.tap(
        find.descendant(
          of: choices.first,
          matching: find.byType(ShadSelect<bool>),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ShadOption<bool>).last);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byType(ShadSwitch).first);
    await tester.pumpAndSettle();
    await tapSave(tester);
    final body = jsonDecode(patches().single.body) as Map;
    expect(body['health_check_scheme'], 'https');
    expect(body.values.whereType<bool>(), isNotEmpty);
    await tester.pump(const Duration(seconds: 10));
  });
}
