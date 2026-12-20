import 'dart:async';
import 'dart:convert';

import 'package:coolify_mobile/components/private_key_picker.dart';
import 'package:coolify_mobile/design/cool_toc.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/pages/servers/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  late List<String> requests;
  late Completer<void> pickerGate;
  late int keyListCalls;
  Map<String, dynamic>? patched;

  // As v4.7.12 answers: the key by numeric id, the proxy under `proxy`.
  http.Client fakeApi() => MockClient((request) async {
    final path = request.url.path;
    requests.add('${request.method} $path');
    Object body;
    if (path.endsWith('/servers') && request.method == 'POST') {
      patched = jsonDecode(request.body) as Map<String, dynamic>;
      body = {'uuid': 's2'};
    } else if (path.endsWith('/servers/s1') && request.method == 'PATCH') {
      patched = jsonDecode(request.body) as Map<String, dynamic>;
      body = {'uuid': 's1'};
    } else if (path.endsWith('/servers/s1') && request.method == 'DELETE') {
      body = {'message': 'Server deleted.'};
    } else if (path.endsWith('/servers/s1/validate')) {
      body = {'message': 'Validation started.'};
    } else if (path.endsWith('/servers/s1')) {
      body = {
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
      };
    } else if (path.endsWith('/security/keys')) {
      keyListCalls++;
      // The page resolves its key at once; the picker's call is held.
      if (keyListCalls > 1) await pickerGate.future;
      body = [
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
      ];
    } else {
      return http.Response('{}', 404);
    }
    return http.Response(
      jsonEncode(body),
      200,
      headers: {'content-type': 'application/json'},
    );
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpPage(WidgetTester tester) async {
    requests = [];
    pickerGate = Completer<void>();
    keyListCalls = 0;
    patched = null;
    FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    });
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ShadApp(
        theme: buildDarkTheme(),
        home: const ServerEditorPage(uuid: 's1'),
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
    await http.runWithClient(() async {
      await pumpPage(tester);

      expect(find.text('localhost key'), findsOneWidget);
      // Nothing changed yet.
      final save = tester.widget<ShadButton>(
        find.ancestor(of: find.text('Save'), matching: find.byType(ShadButton)),
      );
      expect(save.enabled, isFalse);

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

      await tester.tap(find.text('Save'));
      await settle(tester);
      // Only the change, plus a fresh validation for the new key.
      expect(patched, {'private_key_uuid': 'k2', 'instant_validate': true});
    }, fakeApi);
  });

  testWidgets('a changed setting is sent alone and typed', (tester) async {
    await http.runWithClient(() async {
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
      await tester.tap(find.text('Save'));
      await settle(tester);
      expect(patched, {'connection_timeout': 30});
    }, fakeApi);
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
    await http.runWithClient(() async {
      await pumpPage(tester);
      await typeInto(tester, 'description', '');
      await tester.tap(find.text('Save'));
      await settle(tester);
      expect(patched, {'description': null});
    }, fakeApi);
  });

  testWidgets('a number that is none or an empty name stays on the page', (
    tester,
  ) async {
    await http.runWithClient(() async {
      await pumpPage(tester);
      await typeInto(tester, 'connection_timeout', 'soon');
      await typeInto(tester, 'name', '');
      await tester.tap(find.text('Save'));
      await settle(tester);
      expect(patched, isNull);
      expect(
        find.textContaining('Connection timeout (seconds) must be a whole'),
        findsOneWidget,
      );
      expect(find.textContaining('Name must not be empty.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
    }, fakeApi);
  });

  testWidgets('the bar names the section and jumps through the contents', (
    tester,
  ) async {
    await http.runWithClient(() async {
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
      expect(barTitle().data, 'General');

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
      expect(find.text('Validate connection'), findsOneWidget);
      expect(barTitle().data, 'Actions');

      // Picking a section that the end of the page stops short of the
      // top still names it.
      await tester.tap(find.byKey(CoolTocScrollView.barKey));
      await tester.pumpAndSettle();
      await tester.tap(inToc('Other').last);
      await tester.pumpAndSettle();
      expect(barTitle().data, 'Other');
      // Scrolling by hand lets the position decide again.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(barTitle().data, 'Actions');

      await tester.tap(find.text('Validate connection'));
      await settle(tester);
      expect(requests, contains('POST /api/v1/servers/s1/validate'));

      await tester.tap(find.text('Delete server'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ShadButton, 'Delete'));
      await settle(tester);
      expect(requests, contains('DELETE /api/v1/servers/s1'));
    }, fakeApi);
  });

  testWidgets('a new server sends only what creating accepts', (tester) async {
    await http.runWithClient(() async {
      requests = [];
      pickerGate = Completer<void>()..complete();
      keyListCalls = 0;
      patched = null;
      FlutterSecureStorage.setMockInitialValues({
        'coolify_base_url': 'https://coolify.test',
        'coolify_api_token': 'token',
      });
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ShadApp(theme: buildDarkTheme(), home: const ServerEditorPage()),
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
      await tester.tap(find.text('Save'));
      await settle(tester);
      expect(patched, {
        'name': 'hetzner-1',
        'ip': '203.0.113.7',
        'port': 22,
        'user': 'root',
        'proxy_type': 'traefik',
        'server_role': 'both',
        'private_key_uuid': 'k2',
        'instant_validate': true,
      });
    }, fakeApi);
  });
}
