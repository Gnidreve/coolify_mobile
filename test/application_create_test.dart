import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/pages/projects/application_create_page.dart';
import 'package:coolify_mobile/pages/projects/resource_create_selection.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

void main() {
  final coolify = FakeCoolify({
    'POST /applications/*': (_) => FakeCoolify.json({'uuid': 'new1'}),
    'POST /services': (_) => FakeCoolify.json({'uuid': 'new1'}),
  });

  final placement = const ResourcePlacement(
    serverUuid: 's1',
    serverName: 'main',
    destinationUuid: 'dest1',
    destinationName: 'default',
    network: 'coolify',
  );

  Future<void> pump(
    WidgetTester tester,
    ApplicationCreateType type, {
    ApplicationSource source = const ApplicationSource(),
  }) async {
    coolify.requests.clear();
    tester.view.physicalSize = const Size(1080, 12000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      coolify.scope(
        ShadApp(
          theme: buildLightTheme(),
          builder: (context, child) => ShadSonner(child: child!),
          home: ApplicationCreatePage(
            type: type,
            projectUuid: 'p1',
            projectName: 'shop',
            environment: Environment(uuid: 'e1', name: 'production'),
            placement: placement,
            source: source,
          ),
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
    await tester.ensureVisible(find.text('Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
  }

  const fixed = {
    'project_uuid': 'p1',
    'environment_uuid': 'e1',
    'environment_name': 'production',
    'server_uuid': 's1',
    'destination_uuid': 'dest1',
  };

  Map<String, dynamic> sentBody() =>
      jsonDecode(coolify.writes.single.body) as Map<String, dynamic>;

  /// Lets the toast run out, so no timer is left.
  Future<void> finish(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 10));

  testWidgets('a public repository sends only what was asked for', (
    tester,
  ) async {
    await pump(tester, ApplicationCreateType.publicGit);
    await tester.enterText(input('git_repository'), 'https://github.com/a/b');
    await tapCreate(tester);

    expect(coolify.writes.single.url.path, '/api/v1/applications/public');
    expect(sentBody(), {
      ...fixed,
      'git_repository': 'https://github.com/a/b',
      'git_branch': 'main',
      'build_pack': 'railpack',
      'ports_exposes': '3000',
      'base_directory': '/',
    });
    await finish(tester);
  });

  for (final (type, source, repository, expected) in const [
    (
      ApplicationCreateType.privateDeployKey,
      ApplicationSource(privateKeyUuid: 'k1'),
      'git@github.com:a/b.git',
      {'private_key_uuid': 'k1'},
    ),
    (
      ApplicationCreateType.privateGiteaApp,
      ApplicationSource(giteaAppUuid: 'g1'),
      'a/b',
      {'gitea_app_uuid': 'g1'},
    ),
  ]) {
    testWidgets('${type.name} sends its source', (tester) async {
      await pump(tester, type, source: source);
      await tester.enterText(input('git_repository'), repository);
      await tapCreate(tester);
      expect(sentBody(), containsPair('git_repository', repository));
      expect(
        sentBody(),
        containsPair(expected.keys.single, expected.values.single),
      );
      await finish(tester);
    });
  }

  testWidgets('a link to a folder fills in branch and base directory', (
    tester,
  ) async {
    await pump(tester, ApplicationCreateType.publicGit);
    await tester.enterText(
      input('git_repository'),
      'https://github.com/a/b/tree/dev/apps/web',
    );
    await tapCreate(tester);

    expect(
      sentBody(),
      containsPair('git_repository', 'https://github.com/a/b'),
    );
    expect(sentBody(), containsPair('git_branch', 'dev'));
    expect(sentBody(), containsPair('base_directory', '/apps/web'));
    await finish(tester);
  });

  testWidgets('a static site is served on port 80 from /dist', (tester) async {
    await pump(tester, ApplicationCreateType.publicGit);
    await tester.enterText(input('git_repository'), 'https://github.com/a/b');
    expect(input('publish_directory'), findsNothing);
    await tester.tap(find.text('Web application'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Static site').last);
    await tester.pumpAndSettle();
    expect(input('publish_directory'), findsOneWidget);
    await tapCreate(tester);

    expect(sentBody(), containsPair('is_static', true));
    expect(sentBody(), containsPair('ports_exposes', '80'));
    expect(sentBody(), containsPair('publish_directory', '/dist'));
    await finish(tester);
  });

  testWidgets('the Dockerfile build pack asks for its path, not a port', (
    tester,
  ) async {
    await pump(tester, ApplicationCreateType.publicGit);
    await tester.enterText(input('git_repository'), 'https://github.com/a/b');
    expect(input('dockerfile_location'), findsNothing);
    await tester.tap(find.text('Railpack'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dockerfile').last);
    await tester.pumpAndSettle();
    expect(input('ports_exposes'), findsNothing);
    await tester.enterText(input('dockerfile_location'), 'docker/Dockerfile');
    await tapCreate(tester);

    expect(sentBody(), containsPair('build_pack', 'dockerfile'));
    expect(
      sentBody(),
      containsPair('dockerfile_location', '/docker/Dockerfile'),
    );
    expect(sentBody().containsKey('docker_compose_location'), isFalse);
    await finish(tester);
  });

  testWidgets('a missing or unusable repository sends nothing', (tester) async {
    await pump(tester, ApplicationCreateType.publicGit);
    await tapCreate(tester);
    expect(find.text('Repository URL must not be empty.'), findsOneWidget);
    await finish(tester);

    await tester.enterText(input('git_repository'), 'git@github.com:a/b.git');
    await tapCreate(tester);
    expect(coolify.writes, isEmpty);
    expect(find.textContaining('Enter the HTTPS URL'), findsOneWidget);
    await finish(tester);
  });

  final digest = 'ab' * 32;
  for (final (typed, name, tag) in [
    ('nginx', 'nginx', 'latest'),
    ('nginx:1.27', 'nginx', '1.27'),
    ('reg.test:5000/app', 'reg.test:5000/app', 'latest'),
    ('ghcr.io/u/app:v1@sha256:$digest', 'ghcr.io/u/app', digest),
  ]) {
    testWidgets('the image $typed is split into name and tag', (tester) async {
      await pump(tester, ApplicationCreateType.dockerImage);
      await tester.enterText(input('docker_registry_image_name'), typed);
      await tapCreate(tester);

      expect(
        coolify.writes.single.url.path,
        '/api/v1/applications/dockerimage',
      );
      expect(sentBody(), {
        ...fixed,
        'docker_registry_image_name': name,
        'docker_registry_image_tag': tag,
        'ports_exposes': '80',
      });
      await finish(tester);
    });
  }

  testWidgets('a tag and a digest exclude each other', (tester) async {
    await pump(tester, ApplicationCreateType.dockerImage);
    await tester.enterText(input('docker_registry_image_name'), 'nginx');
    await tester.enterText(input('docker_registry_image_tag'), '1.27');
    await tester.enterText(input('digest'), 'sha256:$digest');
    await tapCreate(tester);

    expect(coolify.writes, isEmpty);
    expect(find.textContaining('either a tag or a SHA256'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a Dockerfile is all that is asked for, sent base64 encoded', (
    tester,
  ) async {
    await pump(tester, ApplicationCreateType.dockerfile);
    expect(find.byType(ShadInputFormField), findsOneWidget);
    await tester.enterText(input('dockerfile'), 'FROM nginx\n# Grüße');
    await tapCreate(tester);

    expect(coolify.writes.single.url.path, '/api/v1/applications/dockerfile');
    expect(sentBody().keys, unorderedEquals([...fixed.keys, 'dockerfile']));
    expect(
      utf8.decode(base64Decode(sentBody()['dockerfile'] as String)),
      'FROM nginx\n# Grüße',
    );
    await finish(tester);
  });

  testWidgets('a compose file becomes a service, encoded once', (tester) async {
    await pump(tester, ApplicationCreateType.dockerCompose);
    expect(find.byType(ShadInputFormField), findsOneWidget);
    await tester.enterText(input('docker_compose_raw'), 'services: {}');
    await tapCreate(tester);

    final body = coolify.lastBody('POST /services');
    expect(body.keys, unorderedEquals([...fixed.keys, 'docker_compose_raw']));
    expect(
      utf8.decode(base64Decode(body['docker_compose_raw'] as String)),
      'services: {}',
    );
    await finish(tester);
  });

  testWidgets('a digest has to be one', (tester) async {
    await pump(tester, ApplicationCreateType.dockerImage);
    await tester.enterText(input('docker_registry_image_name'), 'nginx');
    await tester.enterText(input('digest'), 'abc');
    await tapCreate(tester);
    expect(find.textContaining('64 hexadecimal'), findsOneWidget);
    expect(coolify.writes, isEmpty);
    await finish(tester);
  });

  testWidgets('the static build pack is served on port 80', (tester) async {
    await pump(tester, ApplicationCreateType.publicGit);
    await tester.enterText(input('git_repository'), 'https://github.com/a/b');
    await tester.tap(find.text('Railpack').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Static').last);
    await tester.pumpAndSettle();
    await tapCreate(tester);
    expect(sentBody()['build_pack'], 'static');
    expect(sentBody()['ports_exposes'], '80');
    await finish(tester);
  });

  testWidgets('takes a branch the repository has', (tester) async {
    coolify.on(
      'GET /github-apps/7/repositories/a/b/branches',
      (_) => FakeCoolify.json({
        'branches': [
          {'name': 'develop'},
          {'name': 'next'},
        ],
      }),
    );
    await pump(
      tester,
      ApplicationCreateType.privateGithubApp,
      source: const ApplicationSource(
        githubAppId: 7,
        githubAppUuid: 'g1',
        repository: 'a/b',
        defaultBranch: 'gone',
      ),
    );
    await settleRequests(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('develop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('next').last);
    await tester.pumpAndSettle();
    await tapCreate(tester);
    expect(sentBody()['git_branch'], 'next');
    await finish(tester);
  });
}
