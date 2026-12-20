import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/pages/projects/application_create_page.dart';
import 'package:coolify_mobile/pages/projects/resource_create_selection.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  final sent = <http.Request>[];

  http.Client fakeApi() => MockClient((request) async {
    if (request.method != 'GET') sent.add(request);
    return http.Response(
      jsonEncode({'uuid': 'new1'}),
      200,
      headers: {'content-type': 'application/json'},
    );
  });

  final placement = const ResourcePlacement(
    serverUuid: 's1',
    serverName: 'main',
    destinationUuid: 'dest1',
    destinationName: 'default',
    network: 'coolify',
  );

  Future<void> pump(WidgetTester tester, ApplicationCreateType type) async {
    sent.clear();
    FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    });
    tester.view.physicalSize = const Size(1080, 12000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ShadApp(
        theme: buildLightTheme(),
        builder: (context, child) => ShadSonner(child: child!),
        home: ApplicationCreatePage(
          type: type,
          projectUuid: 'p1',
          projectName: 'shop',
          environment: Environment(uuid: 'e1', name: 'production'),
          placement: placement,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder input(String key) => find.descendant(
    of: find.byWidgetPredicate((w) => w is ShadInputFormField && w.id == key),
    matching: find.byType(EditableText),
  );

  Future<void> tapCreate(WidgetTester tester) async {
    await http.runWithClient(() async {
      await tester.ensureVisible(find.text('Create'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }, fakeApi);
  }

  const fixed = {
    'project_uuid': 'p1',
    'environment_uuid': 'e1',
    'environment_name': 'production',
    'server_uuid': 's1',
    'destination_uuid': 'dest1',
  };

  const flags = {
    'instant_deploy': false,
    'use_build_server': false,
    'connect_to_docker_network': false,
    'force_domain_override': false,
    'is_container_label_escape_enabled': false,
    'is_static': false,
    'is_spa': false,
    'is_force_https_enabled': false,
  };

  testWidgets('a public repository sends what was filled in and the defaults', (
    tester,
  ) async {
    await pump(tester, ApplicationCreateType.publicGit);
    await tester.enterText(input('name'), 'web');
    await tester.tap(find.text('Source'));
    await tester.pumpAndSettle();
    await tester.enterText(input('git_repository'), 'https://github.com/a/b');
    await tapCreate(tester);

    expect(sent, hasLength(1));
    expect(sent.single.url.path, '/api/v1/applications/public');
    expect(jsonDecode(sent.single.body), {
      ...fixed,
      ...flags,
      'name': 'web',
      'ports_exposes': '3000',
      'git_repository': 'https://github.com/a/b',
      'git_branch': 'main',
      'build_pack': 'nixpacks',
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a Docker image leaves out the flags its endpoint refuses', (
    tester,
  ) async {
    await pump(tester, ApplicationCreateType.dockerImage);
    await tester.enterText(input('name'), 'img');
    await tester.tap(find.text('Source'));
    await tester.pumpAndSettle();
    await tester.enterText(input('docker_registry_image_name'), 'nginx');
    await tapCreate(tester);

    expect(sent.single.url.path, '/api/v1/applications/dockerimage');
    expect(jsonDecode(sent.single.body), {
      ...fixed,
      ...{...flags}
        ..remove('is_static')
        ..remove('is_spa'),
      'name': 'img',
      'docker_registry_image_name': 'nginx',
      'docker_registry_image_tag': 'latest',
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a missing repository sends nothing and says so', (tester) async {
    await pump(tester, ApplicationCreateType.publicGit);
    await tester.enterText(input('name'), 'web');
    await tapCreate(tester);

    expect(sent, isEmpty);
    expect(find.textContaining('Git Repository'), findsWidgets);
    await tester.pump(const Duration(seconds: 10));
  });
}
