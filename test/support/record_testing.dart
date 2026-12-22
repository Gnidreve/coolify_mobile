import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'fake_coolify.dart';

/// Shows [child] on a tall phone, talking to [coolify], and waits for what it
/// loads.
Future<void> pumpRecord(
  WidgetTester tester,
  FakeCoolify coolify,
  Widget child,
) async {
  tester.view.physicalSize = const Size(1236, 6000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    coolify.scope(
      ShadApp(
        theme: buildLightTheme(),
        builder: (context, child) => ShadSonner(child: child!),
        home: child,
      ),
    ),
  );
  await settleRequests(tester);
}

/// Lets requests answer, then finishes animations.
Future<void> settleRequests(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Finder inputOf(String id) => find.descendant(
  of: find.byWidgetPredicate((w) => w is ShadInputFormField && w.id == id),
  matching: find.byType(EditableText),
);

/// Toasts hold a timer that must be gone when a test ends.
Future<void> dropToasts(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
}
