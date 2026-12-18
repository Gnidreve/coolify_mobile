import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/pages/notifications/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  group('event toggles', () {
    test('are read from the response in a fixed order with labels', () {
      final toggles = eventToggles(NotificationChannel.pushover, {
        'pushover_enabled': false,
        'server_unreachable_pushover_notifications': true,
        'deployment_failure_pushover_notifications': true,
        'deployment_success_pushover_notifications': false,
        'brand_new_event_pushover_notifications': false,
        'failure_count': 0,
        'deployment_failure_email_notifications': true,
      });

      expect(toggles.map((t) => t.label), [
        'Deployment succeeded',
        'Deployment failed',
        'Server unreachable',
        'Brand new event',
      ]);
      expect(toggles.first.key, 'deployment_success_pushover_notifications');
    });
  });

  group('editor', () {
    final requests = <http.Request>[];

    http.Response json(Object body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    );

    http.Client fakeApi({int patchStatus = 200}) => MockClient((request) async {
      requests.add(request);
      final path = request.url.path;
      if (request.method == 'PATCH') {
        return patchStatus == 200
            ? json({'message': 'ok'})
            : json({
                'message': 'Validation failed.',
                'errors': {
                  'pushover_user_key': ['The key is invalid.'],
                },
              }, patchStatus);
      }
      if (path.endsWith('/notifications/pushover')) {
        return json({
          'id': 1,
          'pushover_enabled': false,
          'deployment_failure_pushover_notifications': true,
          'deployment_success_pushover_notifications': false,
          'server_unreachable_pushover_notifications': true,
        });
      }
      if (path.endsWith('/notifications/email')) {
        return json({
          'id': 1,
          'smtp_enabled': false,
          'resend_enabled': false,
          'use_instance_email_settings': false,
          'smtp_port': 587,
          'smtp_encryption': 'starttls',
          'smtp_ehlo_domain': null,
          'deployment_failure_email_notifications': true,
        });
      }
      return http.Response('not found', 404);
    });

    Future<void> pumpPage(
      WidgetTester tester, {
      NotificationChannel channel = NotificationChannel.pushover,
    }) async {
      requests.clear();
      FlutterSecureStorage.setMockInitialValues({
        'coolify_base_url': 'https://coolify.test',
        'coolify_api_token': 'token',
      });
      await tester.pumpWidget(
        ShadApp(
          theme: buildLightTheme(),
          home: Scaffold(body: NotificationChannelEditor(channel: channel)),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
    }

    Future<void> settle(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the switches and write-only secret fields', (
      tester,
    ) async {
      await http.runWithClient(() => pumpPage(tester), fakeApi);

      expect(find.text('Enabled'), findsOneWidget);
      expect(find.text('Deployment failed'), findsOneWidget);
      expect(find.text('Server unreachable'), findsOneWidget);
      expect(find.text('User key'), findsOneWidget);
      expect(find.text('API token'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      // never anything destructive here
      expect(find.textContaining('Delete'), findsNothing);
    });

    testWidgets('sends only the changed switch, and nothing when untouched', (
      tester,
    ) async {
      await http.runWithClient(() async {
        await pumpPage(tester);

        // Save is disabled while nothing changed.
        await tester.tap(find.text('Save'));
        await tester.pump();
        expect(requests.where((r) => r.method == 'PATCH'), isEmpty);

        // The first switch is "Enabled".
        await tester.tap(find.byType(ShadSwitch).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save'));
        await settle(tester);
      }, fakeApi);

      final patch = requests.singleWhere((r) => r.method == 'PATCH');
      expect(patch.url.path, endsWith('/notifications/pushover'));
      expect(jsonDecode(patch.body), {'pushover_enabled': true});
    });

    testWidgets('a secret is sent only when something was typed', (
      tester,
    ) async {
      await http.runWithClient(() async {
        await pumpPage(tester);

        await tester.enterText(find.byType(EditableText).first, 'u-1234567890');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save'));
        await settle(tester);
      }, fakeApi);

      final patch = requests.singleWhere((r) => r.method == 'PATCH');
      expect(jsonDecode(patch.body), {'pushover_user_key': 'u-1234567890'});
    });

    testWidgets('a rejected save shows the server message', (tester) async {
      await http.runWithClient(() async {
        await pumpPage(tester);
        await tester.enterText(find.byType(EditableText).first, 'bad');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save'));
        await settle(tester);
      }, () => fakeApi(patchStatus: 422));

      expect(find.textContaining('The key is invalid.'), findsWidgets);
    });

    testWidgets('email prefills the returned settings', (tester) async {
      await http.runWithClient(
        () => pumpPage(tester, channel: NotificationChannel.email),
        fakeApi,
      );

      expect(find.text('Use instance settings'), findsOneWidget);
      expect(find.text('SMTP'), findsOneWidget);
      expect(find.text('Resend'), findsOneWidget);
      expect(find.text('STARTTLS'), findsOneWidget);
      expect(find.text('587'), findsOneWidget);
    });
  });

  group('landing page and dedicated pages', () {
    Future<void> pumpPage(
      WidgetTester tester,
      List<String> paths,
      Widget page,
    ) async {
      final api = MockClient((request) async {
        paths.add(request.url.path);
        return http.Response(
          jsonEncode({'id': 1, 'discord_enabled': false}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      FlutterSecureStorage.setMockInitialValues({
        'coolify_base_url': 'https://coolify.test',
        'coolify_api_token': 'token',
      });
      await http.runWithClient(() async {
        await tester.pumpWidget(ShadApp(theme: buildLightTheme(), home: page));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pumpAndSettle();
      }, () => api);
    }

    testWidgets('the landing page lists the channels and loads nothing', (
      tester,
    ) async {
      final paths = <String>[];
      await pumpPage(tester, paths, const Scaffold(body: NotificationsPage()));

      for (final channel in NotificationChannel.values) {
        expect(find.text(channel.label), findsOneWidget);
      }
      expect(paths, isEmpty);
      // no tabs any more
      expect(find.byType(ShadTabs), findsNothing);
    });

    testWidgets('a channel opens its own page with a Save button', (
      tester,
    ) async {
      final paths = <String>[];
      FlutterSecureStorage.setMockInitialValues({
        'coolify_base_url': 'https://coolify.test',
        'coolify_api_token': 'token',
      });
      final api = MockClient((request) async {
        paths.add(request.url.path);
        return http.Response(
          jsonEncode({
            'id': 1,
            'discord_enabled': false,
            'deployment_failure_discord_notifications': true,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      await http.runWithClient(() async {
        await tester.pumpWidget(
          ShadApp(
            theme: buildLightTheme(),
            home: const Scaffold(body: NotificationsPage()),
          ),
        );
        await tester.tap(find.text('Discord'));
        await tester.pumpAndSettle();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pumpAndSettle();
      }, () => api);

      expect(paths, ['/api/v1/notifications/discord']);
      expect(find.text('Deployment failed'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('Firebase has a device half and a server half', (tester) async {
      final paths = <String>[];
      FlutterSecureStorage.setMockInitialValues({
        'coolify_base_url': 'https://coolify.test',
        'coolify_api_token': 'token',
      });
      final api = MockClient((request) async {
        paths.add('${request.method} ${request.url.path}');
        return http.Response(
          jsonEncode({
            'id': 1,
            'fcm_enabled': false,
            'fcm_target_type': 'token',
            'fcm_target': '',
            'deployment_failure_fcm_notifications': true,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      await http.runWithClient(() async {
        await tester.pumpWidget(
          ShadApp(
            theme: buildLightTheme(),
            home: const Scaffold(body: NotificationsPage()),
          ),
        );
        await tester.ensureVisible(find.text('Firebase'));
        await tester.pump();
        await tester.tap(find.text('Firebase'));
        await tester.pumpAndSettle();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pumpAndSettle();
      }, () => api);

      expect(paths, ['GET /api/v1/notifications/fcm']);
      expect(find.text('This device'), findsOneWidget);
      expect(find.text('Coolify server'), findsOneWidget);
      expect(find.text('Device token'), findsWidgets);
      expect(find.textContaining('Delete'), findsNothing);
    });
  });
}
