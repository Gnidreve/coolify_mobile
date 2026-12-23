import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/pages/projects/application_create_page.dart';
import 'package:coolify_mobile/pages/projects/create_environment_resource_page.dart';
import 'package:coolify_mobile/pages/projects/resource_create_wizard.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  final opened = <String>[];

  Future<void> pumpPage(WidgetTester tester, {String? version}) async {
    FlutterSecureStorage.setMockInitialValues({});
    opened.clear();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      FakeCoolify(const {}, null, true, version).scope(
        ShadApp(
          theme: buildLightTheme(),
          home: CreateEnvironmentResourcePage(
            projectUuid: 'p1',
            projectName: 'Shop',
            environment: Environment(uuid: 'e1', name: 'production'),
            openDocs: (url) async {
              opened.add(url);
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('offers Gitea only where Coolify has it', (tester) async {
    await pumpPage(tester, version: '4.6.0');
    expect(find.text('Git Repository (with GitHub App)'), findsOneWidget);
    expect(find.textContaining('Gitea'), findsNothing);
  });

  testWidgets('lists the same applications and databases as the web UI', (
    tester,
  ) async {
    await pumpPage(tester);

    for (final title in [
      'Public Git Repository',
      'Private Git Repository (with Deploy Key)',
      'Git Repository (with GitHub App)',
      'Git Repository (with Gitea / Forgejo App)',
      'Dockerfile',
      'Docker Compose',
      'Docker Image',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    await tester.scrollUntilVisible(
      find.text('SQLite'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    for (final title in [
      'PostgreSQL',
      'MySQL',
      'MariaDB',
      'Redis / Valkey',
      'KeyDB',
      'Dragonfly',
      'MongoDB',
      'ClickHouse',
      'SQLite',
    ]) {
      expect(find.text(title, skipOffstage: false), findsOneWidget);
    }

    // No services, no per-row "Configure" button, no GitLab (no API for it).
    expect(find.text('Services'), findsNothing);
    expect(find.text('Configure'), findsNothing);
    expect(find.textContaining('GitLab'), findsNothing);
  });

  testWidgets('the whole row opens the create wizard', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Git source').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Server and destination come before the form, as in the web UI.
    expect(find.byType(ResourceCreateWizard), findsOneWidget);
    expect(find.byType(ApplicationCreatePage), findsNothing);
  });

  testWidgets('docs button opens the link and does not open the form', (
    tester,
  ) async {
    await pumpPage(tester);

    // Only the deploy key has a documentation link so far.
    final docs = find.byTooltip('Documentation');
    expect(docs, findsOneWidget);

    await tester.tap(docs);
    await tester.pumpAndSettle();

    expect(opened, [
      'https://coolify.io/docs/applications/sources/deploy-keys',
    ]);
    expect(find.byType(ResourceCreateWizard), findsNothing);
  });

  testWidgets('search filters on the client and hides empty groups', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(EditableText), 'postgres');
    await tester.pumpAndSettle();
    expect(find.text('PostgreSQL'), findsOneWidget);
    expect(find.text('Dockerfile'), findsNothing);
    expect(find.text('Applications'), findsNothing);
    expect(find.text('Databases'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'docker');
    await tester.pumpAndSettle();
    expect(find.text('Dockerfile'), findsOneWidget);
    expect(find.text('Docker Image'), findsOneWidget);
    expect(find.text('PostgreSQL'), findsNothing);
    expect(find.text('Databases'), findsNothing);

    await tester.enterText(find.byType(EditableText), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No resources match your search.'), findsOneWidget);
  });
}
