import 'package:coolify_mobile/components/live_log.dart';
import 'package:coolify_mobile/design/cool_log_view.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  List<String> many(int count) => [for (var i = 1; i <= count; i++) 'Line $i'];

  /// Opens a log in its sheet; the answer changes its lines.
  Future<ValueNotifier<List<String>>> open(
    WidgetTester tester, {
    required List<String> lines,
    bool startAtEnd = false,
  }) async {
    final shown = ValueNotifier(lines);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      ShadApp(
        theme: buildDarkTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showLogSheet(
                context,
                (_) => ValueListenableBuilder(
                  valueListenable: shown,
                  builder: (_, lines, _) => CoolLogView(
                    title: 'Logs',
                    startAtEnd: startAtEnd,
                    follow: startAtEnd ? true : null,
                    lines: [for (final text in lines) CoolLogLine(text)],
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return shown;
  }

  bool onScreen(WidgetTester tester, String text) {
    if (find.text(text).evaluate().isEmpty) return false;
    final y = tester.getCenter(find.text(text)).dy;
    return y > 60 && y < 600;
  }

  final sheet = find.byType(CoolLogView);
  double top(WidgetTester tester) => tester.getTopLeft(sheet).dy;

  testWidgets('a running log opens at the newest line and follows it', (
    tester,
  ) async {
    final lines = await open(tester, lines: many(60), startAtEnd: true);
    expect(onScreen(tester, 'Line 60'), isTrue);
    expect(onScreen(tester, 'Line 1'), isFalse);

    lines.value = many(62);
    await tester.pumpAndSettle();
    expect(onScreen(tester, 'Line 62'), isTrue);
  });

  testWidgets('a finished log opens at the top', (tester) async {
    await open(tester, lines: many(60));
    expect(onScreen(tester, 'Line 1'), isTrue);
  });

  group('a log of thousands of lines', () {
    // Of different heights, so that the end cannot be guessed.
    List<String> long(int count) => [
      for (var i = 1; i <= count; i++) 'Line $i${' and more' * (i % 40)}',
    ];
    Finder line(int number) => find.textContaining(RegExp('^Line $number\\b'));
    int built(WidgetTester tester) =>
        tester.widgetList(find.textContaining(RegExp('^Line '))).length;

    bool endsWith(WidgetTester tester, int number) {
      final bottom = tester.getBottomLeft(line(number)).dy;
      return bottom > 540 && bottom < 600;
    }

    testWidgets('only builds what is in view', (tester) async {
      await open(tester, lines: long(3000));
      expect(built(tester), lessThan(100));
      await tester.drag(sheet, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(built(tester), lessThan(100));
    });

    testWidgets('opens at its end, follows it and scrolls back up', (
      tester,
    ) async {
      final lines = await open(tester, lines: long(3000), startAtEnd: true);
      expect(endsWith(tester, 3000), isTrue);
      expect(built(tester), lessThan(100));

      lines.value = long(3002);
      await tester.pumpAndSettle();
      expect(endsWith(tester, 3002), isTrue);
      // So many at once that it is anchored anew.
      lines.value = long(5000);
      await tester.pumpAndSettle();
      expect(endsWith(tester, 5000), isTrue);
      // The debug lines are turned off.
      lines.value = long(250);
      await tester.pumpAndSettle();
      expect(endsWith(tester, 250), isTrue);

      for (var i = 0; i < 60 && line(1).evaluate().isEmpty; i++) {
        await tester.drag(sheet, const Offset(0, 500));
        await tester.pumpAndSettle();
      }
      await tester.drag(sheet, const Offset(0, 20));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(line(1)).dy, inExclusiveRange(40, 80));
      // From there the sheet can be pulled as from any top.
      await tester.drag(sheet, const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
    });
  });

  group('the button to the end', () {
    final button = find.byTooltip('Go to the end');

    testWidgets('is there until the end is in view', (tester) async {
      await open(tester, lines: many(3000));
      expect(button, findsOneWidget);
      final center = tester.getCenter(button);
      expect(center.dx, tester.getCenter(sheet).dx);
      expect(center.dy, greaterThan(540));

      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(onScreen(tester, 'Line 3000'), isTrue);
      expect(button, findsNothing);

      await tester.drag(sheet, const Offset(0, 200));
      await tester.pumpAndSettle();
      expect(button, findsOneWidget);
      await tester.drag(sheet, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(button, findsNothing);
    });

    testWidgets('makes a running log follow its end again', (tester) async {
      final follow = ValueNotifier(true);
      addTearDown(follow.dispose);
      await tester.pumpWidget(
        ShadApp(
          theme: buildDarkTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showLogSheet(
                  context,
                  (_) => ValueListenableBuilder(
                    valueListenable: follow,
                    builder: (_, value, _) => CoolLogView(
                      title: 'Logs',
                      startAtEnd: true,
                      follow: value,
                      onFollowChanged: (value) => follow.value = value,
                      lines: [for (final t in many(3000)) CoolLogLine(t)],
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(button, findsNothing);

      await tester.drag(sheet, const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(follow.value, isFalse);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(follow.value, isTrue);
      expect(onScreen(tester, 'Line 3000'), isTrue);
      expect(button, findsNothing);
    });

    testWidgets('is not there when all lines are in view', (tester) async {
      await open(tester, lines: many(3));
      expect(button, findsNothing);
    });

    testWidgets('comes when lines arrive below', (tester) async {
      final lines = await open(tester, lines: many(60));
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.drag(sheet, const Offset(0, 300));
      await tester.pumpAndSettle();
      lines.value = many(90);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(onScreen(tester, 'Line 90'), isTrue);
      expect(button, findsNothing);
    });
  });

  test('the output of a command, line by line', () {
    expect(CoolLogView.plain(null), isEmpty);
    expect(CoolLogView.plain(' \n'), isEmpty);
    expect(CoolLogView.plain('  a\n\nb\n').map((line) => line.text), [
      '  a',
      '',
      'b',
    ]);
  });

  group('the sheet, pulled down from the top of the log,', () {
    testWidgets('follows the finger both ways and springs back', (
      tester,
    ) async {
      await open(tester, lines: many(60));
      final finger = await tester.startGesture(const Offset(400, 200));
      await finger.moveBy(const Offset(0, 30));
      final start = top(tester);
      await finger.moveBy(const Offset(0, 80));
      await tester.pump();
      expect(top(tester), moreOrLessEquals(start + 80, epsilon: 0.5));
      await finger.moveBy(const Offset(0, -40));
      await tester.pump();
      expect(top(tester), moreOrLessEquals(start + 40, epsilon: 0.5));

      // Held still first, so it is not thrown.
      await tester.pump(const Duration(seconds: 1));
      await finger.up();
      await tester.pumpAndSettle();
      expect(top(tester), 0);
    });

    testWidgets('slides out when it is let go far down', (tester) async {
      await open(tester, lines: many(60));
      final finger = await tester.startGesture(const Offset(400, 100));
      await finger.moveBy(const Offset(0, 30));
      await finger.moveBy(const Offset(0, 200));
      await tester.pump(const Duration(seconds: 1));
      final before = top(tester);
      await finger.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      // On its way from where the finger left it, not gone at once.
      expect(top(tester), inExclusiveRange(before, 600));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
    });

    testWidgets('closes when it is thrown', (tester) async {
      await open(tester, lines: many(3));
      await tester.fling(find.text('Line 1'), const Offset(0, 100), 1500);
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
    });

    testWidgets('is not taken out of the hand by new lines', (tester) async {
      final lines = await open(tester, lines: many(2), startAtEnd: true);
      final finger = await tester.startGesture(const Offset(400, 200));
      await finger.moveBy(const Offset(0, 30));
      await finger.moveBy(const Offset(0, 50));
      lines.value = many(60);
      await tester.pump();
      await tester.pump();
      final at = top(tester);
      await finger.moveBy(const Offset(0, 20));
      await tester.pump();
      expect(top(tester), moreOrLessEquals(at + 20, epsilon: 0.5));
      await finger.up();
    });
  });

  testWidgets('scrolling up to the top does not close the sheet', (
    tester,
  ) async {
    await open(tester, lines: many(60));
    await tester.drag(sheet, const Offset(0, -100));
    await tester.pumpAndSettle();
    await tester.fling(sheet, const Offset(0, 400), 3000);
    await tester.pumpAndSettle();
    expect(top(tester), 0);
    expect(onScreen(tester, 'Line 1'), isTrue);
  });

  testWidgets('the header pulls the sheet as well', (tester) async {
    await open(tester, lines: many(60), startAtEnd: true);
    await tester.drag(find.text('Logs'), const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(top(tester), 0);

    // Taken away by the system, it goes back too.
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Logs')),
    );
    await finger.moveBy(const Offset(0, 100));
    await finger.cancel();
    await tester.pumpAndSettle();
    expect(top(tester), 0);

    await tester.drag(find.text('Logs'), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
  });

  testWidgets('a touch while it opens does not close it', (tester) async {
    await open(tester, lines: many(60));
    await tester.fling(sheet, const Offset(0, 100), 1500);
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(top(tester), greaterThan(150));
    await tester.tapAt(const Offset(400, 590));
    await tester.pumpAndSettle();
    expect(top(tester), 0);
  });
}
