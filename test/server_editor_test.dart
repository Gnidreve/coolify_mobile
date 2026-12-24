import 'dart:async';
import 'dart:convert';

import 'package:coolify_mobile/components/private_key_picker.dart';
import 'package:coolify_mobile/design/cool_toc.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/pages/servers/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

void main() {
  late FakeCoolify coolify;
  late Completer<void> pickerGate;
  late int keyListCalls;

  // As v4.7.12 answers: the key by numeric id, the proxy under `proxy`.
  FakeCoolify newCoolify() => FakeCoolify({
    'POST /servers': (_) => FakeCoolify.json({'uuid': 's2'}),
    'PATCH /servers/s1': (_) => FakeCoolify.json({'uuid': 's1'}),
    'DELETE /servers/s1': (_) =>
        FakeCoolify.json({'message': 'Server deleted.'}),
    '* /servers/s1/validate': (_) =>
        FakeCoolify.json({'message': 'Validation started.'}),
    'GET /servers/s1': (_) => FakeCoolify.json({
      'uuid': 's1',
      'name': 'localhost',
      'description': 'the box under the desk',
      'ip': 'host.docker.internal',
      'port': 22,
      'user': 'root',
      'private_key_id': 1,
      'proxy': {'type': 'TRAEFIK'},
      'settings': {
        'concurrent_builds': 2,
        'dynamic_timeout': 3600,
        'deployment_queue_limit': 25,
        'connection_timeout': 10,
        'server_disk_usage_notification_threshold': 80,
        'server_disk_usage_check_frequency': '0 23 * * *',
        'server_disk_usage_notification_interval_hours': 24,
        'server_timezone': 'UTC',
        'server_role': 'both',
        'is_terminal_enabled': true,
        'backup_compression_cpu_percentage': 100,
      },
    }),
    'GET /security/keys': (_) async {
      keyListCalls++;
      // The page resolves its key at once; the picker's call is held.
      if (keyListCalls > 1) await pickerGate.future;
      return FakeCoolify.json([
        {
          'id': 1,
          'uuid': 'k1',
          'name': 'localhost key',
          'fingerprint': 'SHA256:aaa',
        },
        {
          'id': 2,
          'uuid': 'k2',
          'name': 'hetzner deploy',
          'fingerprint': 'SHA256:bbb',
        },
      ]);
    },
  });

  /// What the page last sent to create or change a server, if anything.
  Map<String, dynamic>? patched() {
    final sent = [
      ...coolify.sent('PATCH /servers/s1'),
      ...coolify.sent('POST /servers'),
    ];
    return sent.isEmpty
        ? null
        : jsonDecode(sent.last.body) as Map<String, dynamic>;
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpPage(WidgetTester tester) async {
    coolify = newCoolify();
    pickerGate = Completer<void>();
    keyListCalls = 0;
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      coolify.scope(
        ShadApp(
          theme: buildDarkTheme(),
          home: const ServerEditorPage(uuid: 's1'),
        ),
      ),
    );
    await settle(tester);
  }

  Finder inToc(String text) => find.descendant(
    of: find.byType(CoolTocScrollView),
    matching: find.text(text),
  );

  testWidgets('the key in use by id, a picker that loads the keys', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('localhost key'), findsOneWidget);
    // Nothing changed yet.
    expect(find.text('Save changes'), findsNothing);

    await tester.ensureVisible(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.descendant(
        of: find.byType(PrivateKeyPicker),
        matching: find.byType(CoolSkeleton),
      ),
      findsNWidgets(9),
    );

    pickerGate.complete();
    await settle(tester);
    await tester.tap(find.text('hetzner deploy'));
    await tester.pumpAndSettle();
    expect(find.byType(PrivateKeyPicker), findsNothing);

    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    // Only the change, plus a fresh validation for the new key.
    expect(patched(), {'private_key_uuid': 'k2', 'instant_validate': true});
  });

  testWidgets('a changed setting is sent alone and typed', (tester) async {
    await pumpPage(tester);
    final field = find.byWidgetPredicate(
      (widget) =>
          widget is ShadInputFormField && widget.id == 'connection_timeout',
    );
    await tester.ensureVisible(field);
    await tester.enterText(
      find.descendant(of: field, matching: find.byType(EditableText)),
      '30',
    );
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    expect(patched(), {'connection_timeout': 30});
  });

  Future<void> typeInto(WidgetTester tester, String id, String text) async {
    final field = find.byWidgetPredicate(
      (widget) => widget is ShadInputFormField && widget.id == id,
    );
    await tester.ensureVisible(field);
    await tester.enterText(
      find.descendant(of: field, matching: find.byType(EditableText)),
      text,
    );
    await tester.pump();
  }

  testWidgets('emptying a field clears it with null, as the API takes it', (
    tester,
  ) async {
    await pumpPage(tester);
    await typeInto(tester, 'description', '');
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    expect(patched(), {'description': null});
  });

  testWidgets('a number that is none or an empty name stays on the page', (
    tester,
  ) async {
    await pumpPage(tester);
    await typeInto(tester, 'connection_timeout', 'soon');
    await typeInto(tester, 'name', '');
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    expect(patched(), isNull);
    expect(
      find.textContaining('Connection timeout must be a whole'),
      findsOneWidget,
    );
    expect(find.textContaining('Name must not be empty.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('the bar names the section and jumps through the contents', (
    tester,
  ) async {
    await pumpPage(tester);
    Text barTitle() => tester.widget<Text>(
      find
          .descendant(
            of: find.byKey(CoolTocScrollView.barKey),
            matching: find.byType(Text),
          )
          .first,
    );
    // The bar shows the first section.
    expect(barTitle().data, 'Connection');

    await tester.tap(find.byKey(CoolTocScrollView.barKey));
    await tester.pumpAndSettle();
    expect(inToc('Disk usage'), findsWidgets);
    await tester.tap(inToc('Actions').last);
    await tester.pumpAndSettle();

    // Closed again, scrolled to the actions, and the bar says so.
    expect(
      find.descendant(
        of: find.byKey(CoolTocScrollView.barKey),
        matching: find.byIcon(LucideIcons.chevronUp),
      ),
      findsNothing,
    );
    expect(find.text('Validate and configure'), findsOneWidget);
    expect(barTitle().data, 'Actions');

    // Picking a section that the end of the page stops short of the
    // top still names it.
    await tester.tap(find.byKey(CoolTocScrollView.barKey));
    await tester.pumpAndSettle();
    await tester.tap(inToc('Terminal access').last);
    await tester.pumpAndSettle();
    expect(barTitle().data, 'Terminal access');
    // Scrolling by hand lets the position decide again.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(barTitle().data, 'Actions');

    await tester.tap(find.text('Validate and configure'));
    await settle(tester);
    expect(coolify.sent('* /servers/s1/validate'), hasLength(1));

    await dropToasts(tester);
    await tester.ensureVisible(find.text('Delete server'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete server'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ShadButton, 'Delete'));
    await settle(tester);
    expect(coolify.sent('DELETE /servers/s1'), hasLength(1));
  });

  testWidgets('a new server sends only what creating accepts', (tester) async {
    coolify = newCoolify();
    pickerGate = Completer<void>()..complete();
    keyListCalls = 0;
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      coolify.scope(
        ShadApp(theme: buildDarkTheme(), home: const ServerEditorPage()),
      ),
    );
    await settle(tester);
    expect(inToc('Actions'), findsNothing);

    Future<void> type(String id, String text) async {
      final field = find.byWidgetPredicate(
        (widget) => widget is ShadInputFormField && widget.id == id,
      );
      await tester.ensureVisible(field);
      await tester.enterText(
        find.descendant(of: field, matching: find.byType(EditableText)),
        text,
      );
      await tester.pump();
    }

    await type('name', 'hetzner-1');
    await type('ip', '203.0.113.7');
    await tester.ensureVisible(find.text('Select').first);
    await tester.tap(find.widgetWithText(ShadButton, 'Select'));
    await settle(tester);
    await tester.tap(find.text('hetzner deploy'));
    await tester.pumpAndSettle();
    await tester.pump();
    await tester.tap(find.text('Create server'));
    await settle(tester);
    expect(patched(), {
      'name': 'hetzner-1',
      'ip': '203.0.113.7',
      'port': 22,
      'user': 'root',
      'proxy_type': 'traefik',
      'server_role': 'both',
      'private_key_uuid': 'k2',
      'instant_validate': true,
    });
  });

  /// The page in full, and a place for toasts.
  Future<void> pumpTall(WidgetTester tester) async {
    coolify = newCoolify();
    pickerGate = Completer<void>()..complete();
    keyListCalls = 0;
    await pumpRecord(tester, coolify, const ServerEditorPage(uuid: 's1'));
    tester.view.physicalSize = const Size(1236, 12000);
    await tester.pumpAndSettle();
    await settleRequests(tester);
  }

  testWidgets('runs what the page offers for the server', (tester) async {
    await pumpTall(tester);
    for (final label in ['Run Docker Cleanup', 'Restart Proxy']) {
      final before = coolify.writes.length;
      await tester.tap(find.text(label));
      await settleRequests(tester);
      expect(coolify.writes, hasLength(before + 1));
      expect(find.text('$label failed'), findsOneWidget);
      await dropToasts(tester);
    }
  });

  testWidgets('explains a field, takes choices and switches', (tester) async {
    await pumpTall(tester);
    await tester.tap(find.byIcon(LucideIcons.info).first);
    await tester.pumpAndSettle();
    expect(find.byType(ShadPopover), findsWidgets);
    await tester.tapAt(const Offset(2, 300));
    await tester.pumpAndSettle();
    for (final (from, to) in [
      ('Traefik', 'Caddy'),
      ('Deployments and builds', 'Deployments only'),
      ('Maximum (100%)', 'Low (25%)'),
    ]) {
      await tester.tap(find.text(from));
      await tester.pumpAndSettle();
      await tester.tap(find.text(to).last);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byType(ShadSwitch).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('draft-save')));
    await settleRequests(tester);
    await settleRequests(tester);
    expect(patched(), {
      'proxy_type': 'caddy',
      'server_role': 'deployment',
      'backup_compression_cpu_percentage': 25,
      'is_terminal_enabled': false,
    });
    await dropToasts(tester);
  });

  testWidgets('deleting asks first and stays when it is refused', (
    tester,
  ) async {
    await pumpTall(tester);
    coolify.on(
      'DELETE /servers/s1',
      (_) => FakeCoolify.json({'message': 'Has resources.'}, 400),
    );
    for (final (answer, sent) in [('Cancel', 0), ('Delete', 1)]) {
      await tester.tap(find.text('Delete server'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ShadButton, answer));
      await settleRequests(tester);
      expect(coolify.writes, hasLength(sent));
    }
    expect(find.text('Delete failed'), findsOneWidget);
    expect(find.byType(ServerEditorPage), findsOneWidget);
    await dropToasts(tester);
  });

  testWidgets('a new server needs a key', (tester) async {
    coolify = newCoolify();
    await pumpRecord(tester, coolify, const ServerEditorPage());
    await tester.enterText(inputOf('name'), 'box');
    await tester.enterText(inputOf('ip'), '203.0.113.7');
    await tester.pump();
    await tester.tap(find.byKey(const Key('draft-save')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Select a private key.'), findsOneWidget);
    expect(coolify.writes, isEmpty);
    await dropToasts(tester);
  });

  testWidgets('finds its key by UUID, a server without settings opens', (
    tester,
  ) async {
    await pumpRecord(
      tester,
      FakeCoolify({
        'GET /servers/s1': (_) => FakeCoolify.json({
          'uuid': 's1',
          'name': 'old',
          'private_key_uuid': 'k9',
        }),
        'GET /security/keys': (_) => FakeCoolify.json([
          {'id': 9, 'uuid': 'k9', 'name': 'nine'},
        ]),
      }),
      const ServerEditorPage(uuid: 's1'),
    );
    await settleRequests(tester);
    expect(find.text('nine'), findsOneWidget);
  });

  testWidgets('shows a skeleton until the name of the key is there', (
    tester,
  ) async {
    final keys = Completer<void>();
    await pumpRecord(
      tester,
      FakeCoolify({
        'GET /servers/s1': (_) => FakeCoolify.json({
          'uuid': 's1',
          'name': 'old',
          'private_key_uuid': 'k9',
        }),
        'GET /security/keys': (_) async {
          await keys.future;
          return FakeCoolify.json([
            {'id': 9, 'uuid': 'k9', 'name': 'nine'},
          ]);
        },
      }),
      const ServerEditorPage(uuid: 's1'),
    );
    expect(find.byType(CoolSkeleton), findsWidgets);
    keys.complete();
    await settleRequests(tester);
    expect(find.byType(CoolSkeleton), findsNothing);
    expect(find.text('nine'), findsOneWidget);
  });
}
