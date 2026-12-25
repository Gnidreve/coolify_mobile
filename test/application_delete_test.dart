import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/pages/projects/application_config_danger_zone_page.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  late FakeCoolify coolify;
  late int deleted;

  Future<void> openDialog(WidgetTester tester, {int status = 200}) async {
    deleted = 0;
    coolify = FakeCoolify({
      'DELETE /applications/a1': (_) =>
          FakeCoolify.json({'message': 'queued or refused'}, status),
    });
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      coolify.scope(
        ShadApp(
          theme: buildLightTheme(),
          builder: (context, child) => ShadSonner(child: child!),
          home: Scaffold(
            body: ApplicationConfigDangerZonePage(
              application: ApplicationDetails({'uuid': 'a1', 'name': 'web'}),
              onDeleted: () => deleted++,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ShadButton));
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.text('Delete permanently'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
  }

  testWidgets('needs the name before it deletes', (tester) async {
    await openDialog(tester);
    await confirm(tester);
    expect(coolify.writes, isEmpty);

    await tester.enterText(find.byType(EditableText), 'web');
    await tester.pumpAndSettle();
    final volumes = find.textContaining('Permanently delete all volumes');
    await tester.ensureVisible(volumes);
    await tester.pumpAndSettle();
    await tester.tap(volumes);
    await tester.pumpAndSettle();
    await confirm(tester);

    expect(coolify.writes.single.method, 'DELETE');
    expect(coolify.writes.single.url.queryParameters, {
      'delete_volumes': 'false',
      'delete_connected_networks': 'true',
      'delete_configurations': 'true',
      'docker_cleanup': 'true',
      'delete_backups': 'false',
    });
    expect(deleted, 1);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('stays on the page when Coolify refuses', (tester) async {
    await openDialog(tester, status: 403);
    await tester.enterText(find.byType(EditableText), 'web');
    await tester.pumpAndSettle();
    await confirm(tester);

    expect(coolify.writes, hasLength(1));
    expect(deleted, 0);
    expect(find.text('Delete failed'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });
}
