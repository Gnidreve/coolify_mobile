import 'package:coolify_mobile/pages/projects/application_details_page.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  for (final (buildPack, hidden) in [
    ('railpack', <String>{}),
    ('dockerimage', {'Git Source', 'Webhooks'}),
    ('dockercompose', {'Resource Limits', 'Healthcheck'}),
  ]) {
    testWidgets('$buildPack offers the sections it has', (tester) async {
      final coolify = FakeCoolify({
        'GET /applications/a1': (_) => FakeCoolify.json({
          'uuid': 'a1',
          'name': 'web',
          'build_pack': buildPack,
        }),
      });
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        coolify.scope(
          ShadApp(
            theme: buildLightTheme(),
            home: const ApplicationDetailsPage(
              applicationUuid: 'a1',
              fallbackTitle: 'web',
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('General').first);
      await tester.pumpAndSettle();

      for (final section in [
        'Domains',
        'Environment Variables',
        'Persistent Storage',
        'Advanced',
        'Healthcheck',
        'Git Source',
        'Scheduled Tasks',
        'Webhooks',
        'Resource Limits',
        'Tags',
        'Danger Zone',
      ]) {
        expect(
          find.widgetWithText(ShadOption<String>, section),
          hidden.contains(section) ? findsNothing : findsOneWidget,
          reason: section,
        );
      }
    });
  }
}
