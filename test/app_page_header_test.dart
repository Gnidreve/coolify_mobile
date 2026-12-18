import 'package:coolify_mobile/components/app_page_header.dart';
import 'package:coolify_mobile/components/app_sidebar_drawer.dart';
import 'package:coolify_mobile/core/services/preferences_service.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferencesService.instance.init();
  });

  testWidgets('sidebar toggle sits on the right and opens the drawer from the right', (
    tester,
  ) async {
    await tester.pumpWidget(
      ShadApp(
        theme: buildLightTheme(),
        home: Scaffold(
          appBar: const AppPageHeader(crumbs: ['Servers']),
          endDrawer: const AppSidebarDrawer(),
          body: const SizedBox.expand(),
        ),
      ),
    );

    final screen = tester.getSize(find.byType(Scaffold));
    final toggle = find.widgetWithIcon(IconButton, LucideIcons.panelRight);
    expect(toggle, findsOneWidget);
    expect(find.widgetWithIcon(IconButton, LucideIcons.panelLeft), findsNothing);
    expect(tester.getCenter(toggle).dx, greaterThan(screen.width * 0.8));
    // Breadcrumbs start on the left now that the toggle moved away.
    expect(tester.getTopLeft(find.text('Servers')).dx, lessThan(40));

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    final drawer = tester.getRect(find.byType(Drawer));
    expect(drawer.right, closeTo(screen.width, 1));
    expect(drawer.left, greaterThan(0));
  });
}
