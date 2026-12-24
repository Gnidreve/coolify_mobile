import 'package:coolify_mobile/pages/servers/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  final coolify = FakeCoolify({
    'GET /servers': (_) => FakeCoolify.json([
      {
        'uuid': 's1',
        'name': 'localhost',
        'ip': 'host.docker.internal',
        'description': 'This is the server where Coolify is running',
      },
      {'uuid': 's2', 'name': 'build-box', 'ip': '10.0.0.5'},
    ]),
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      coolify.scope(
        ShadApp(
          theme: buildLightTheme(),
          home: const Scaffold(body: ServersPage()),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows title, New Server button, search and one card per server',
    (tester) async {
      await pumpPage(tester);

      expect(find.text('Servers'), findsOneWidget);
      expect(find.text('New server'), findsOneWidget);
      expect(find.text('Search servers'), findsOneWidget);
      expect(find.text('localhost'), findsOneWidget);
      expect(find.text('build-box'), findsOneWidget);
      expect(
        find.text('This is the server where Coolify is running'),
        findsOneWidget,
      );

      // New Server sits on the right, level with the title.
      final title = tester.getCenter(find.text('Servers'));
      final button = tester.getCenter(find.text('New server'));
      expect(button.dx, greaterThan(title.dx));
      expect((button.dy - title.dy).abs(), lessThan(20));
    },
  );

  testWidgets('search filters by name, description and ip', (tester) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(EditableText), 'build');
    await tester.pumpAndSettle();
    expect(find.text('build-box'), findsOneWidget);
    expect(find.text('localhost'), findsNothing);

    await tester.enterText(find.byType(EditableText), 'coolify is');
    await tester.pumpAndSettle();
    expect(find.text('localhost'), findsOneWidget);
    expect(find.text('build-box'), findsNothing);

    await tester.enterText(find.byType(EditableText), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No servers match your search.'), findsOneWidget);
  });

  testWidgets('a card and "New server" open the editor, back reloads', (
    tester,
  ) async {
    await pumpPage(tester);
    for (final label in ['build-box', 'New server']) {
      final before = coolify.sent('GET /servers').length;
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.byType(ServerEditorPage), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
      expect(coolify.sent('GET /servers').length, before + 1);
    }
  });
}
