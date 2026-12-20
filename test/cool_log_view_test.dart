import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  Widget logView({required bool startAtEnd, required List<String> lines}) =>
      ShadApp(
        theme: buildDarkTheme(),
        home: Scaffold(
          body: SizedBox(
            height: 300,
            child: CoolLogView(
              title: 'Logs',
              expand: true,
              startAtEnd: startAtEnd,
              onRefresh: () async {},
              lines: [for (final text in lines) CoolLogLine(text)],
            ),
          ),
        ),
      );

  testWidgets('a running log with pull to refresh opens at the newest line', (
    tester,
  ) async {
    final lines = [for (var i = 1; i <= 60; i++) 'Line $i'];
    await tester.pumpWidget(logView(startAtEnd: true, lines: lines));
    await tester.pumpAndSettle();

    bool onScreen(String text) {
      final finder = find.text(text);
      if (finder.evaluate().isEmpty) return false;
      final y = tester.getCenter(finder).dy;
      return y > 0 && y < 300;
    }

    expect(onScreen('Line 60'), isTrue);
    expect(onScreen('Line 1'), isFalse);

    // New lines while at the end: it follows them.
    await tester.pumpWidget(
      logView(startAtEnd: true, lines: [...lines, 'Line 61', 'Line 62']),
    );
    await tester.pumpAndSettle();
    expect(onScreen('Line 62'), isTrue);
  });

  testWidgets('a finished log opens at the top', (tester) async {
    final lines = [for (var i = 1; i <= 60; i++) 'Line $i'];
    await tester.pumpWidget(logView(startAtEnd: false, lines: lines));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('Line 1')).dy, lessThan(300));
  });
}
