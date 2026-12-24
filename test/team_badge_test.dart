import 'package:coolify_mobile/components/team_badge.dart';
import 'package:coolify_mobile/core/services/app_shell_service.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    InstanceInfo info, {
    TeamLoader? loadTeams,
  }) async {
    await tester.pumpWidget(
      ShadApp(
        theme: buildLightTheme(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: TeamBadge(info: ValueNotifier(info), loadTeams: loadTeams),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists the teams, marks the current one, offers no new team', (
    tester,
  ) async {
    await pump(
      tester,
      const InstanceInfo(teamName: 'Everding IT'),
      loadTeams: () async => ['Everding IT', 'Dormed med. Systeme GmbH'],
    );

    expect(find.text('Everding IT'), findsOneWidget);
    expect(find.text('TEAMS'), findsNothing);

    await tester.tap(find.text('Everding IT'));
    await tester.pumpAndSettle();

    expect(find.text('TEAMS'), findsOneWidget);
    expect(find.text('Dormed med. Systeme GmbH'), findsOneWidget);
    expect(find.text('Everding IT'), findsNWidgets(2));
    expect(find.byIcon(LucideIcons.check), findsOneWidget);
    expect(find.text('New team'), findsNothing);
  });

  testWidgets('still shows the current team when the list cannot be loaded', (
    tester,
  ) async {
    await pump(
      tester,
      const InstanceInfo(teamName: 'Everding IT'),
      loadTeams: () async => throw Exception('403'),
    );

    await tester.tap(find.text('Everding IT'));
    await tester.pumpAndSettle();

    expect(find.text('TEAMS'), findsOneWidget);
    expect(find.text('Everding IT'), findsNWidgets(2));
  });

  testWidgets('keeps its place while the team loads', (tester) async {
    await pump(tester, const InstanceInfo(isLoadingTeam: true));
    expect(find.byType(CoolSkeleton), findsOneWidget);
  });

  testWidgets('renders nothing while the team is unknown', (tester) async {
    await pump(tester, const InstanceInfo());

    expect(find.byType(InkWell), findsNothing);
    expect(find.byType(Text), findsNothing);
  });
}
