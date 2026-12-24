import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/pages/app_settings/fcm_device_section.dart';
import 'package:coolify_mobile/pages/notifications/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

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
        'Deployment success',
        'Deployment failure',
        'Server unreachable',
        'Brand new event',
      ]);
      expect(toggles.first.key, 'deployment_success_pushover_notifications');
    });
  });

  group('editor', () {
    late FakeCoolify coolify;

    FakeCoolify newCoolify({int patchStatus = 200}) => FakeCoolify({
      'PATCH /notifications/*': (_) => patchStatus == 200
          ? FakeCoolify.json({'message': 'ok'})
          : FakeCoolify.json({
              'message': 'Validation failed.',
              'errors': {
                'pushover_user_key': ['The key is invalid.'],
              },
            }, patchStatus),
      'GET /notifications/pushover': (_) => FakeCoolify.json({
        'id': 1,
        'pushover_enabled': false,
        'deployment_failure_pushover_notifications': true,
        'deployment_success_pushover_notifications': false,
        'server_unreachable_pushover_notifications': true,
      }),
      'GET /notifications/email': (_) => FakeCoolify.json({
        'id': 1,
        'smtp_enabled': false,
        'resend_enabled': false,
        'use_instance_email_settings': false,
        'smtp_port': 587,
        'smtp_encryption': 'starttls',
        'smtp_ehlo_domain': null,
        'deployment_failure_email_notifications': true,
      }),
    });

    Future<void> pumpPage(
      WidgetTester tester, {
      NotificationChannel channel = NotificationChannel.pushover,
      int patchStatus = 200,
    }) async {
      coolify = newCoolify(patchStatus: patchStatus);
      await tester.pumpWidget(
        coolify.scope(
          ShadApp(
            theme: buildLightTheme(),
            home: Scaffold(body: NotificationChannelEditor(channel: channel)),
          ),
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
      await pumpPage(tester);

      expect(find.text('Enabled'), findsOneWidget);
      expect(find.text('Deployment failure'), findsOneWidget);
      expect(find.text('Server unreachable'), findsOneWidget);
      expect(find.text('User key'), findsOneWidget);
      expect(find.text('API token'), findsOneWidget);
      expect(find.text('Save changes'), findsNothing);
      // never anything destructive here
      expect(find.textContaining('Delete'), findsNothing);
    });

    testWidgets('sends only the changed switch, and nothing when untouched', (
      tester,
    ) async {
      await pumpPage(tester);

      expect(find.text('Save changes'), findsNothing);

      // The first switch is "Enabled".
      await tester.tap(find.byType(ShadSwitch).first);
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.tap(find.text('Save changes'));
      await settle(tester);

      final patch = coolify.writes.single;
      expect(patch.method, 'PATCH');
      expect(patch.url.path, endsWith('/notifications/pushover'));
      expect(jsonDecode(patch.body), {'pushover_enabled': true});
    });

    testWidgets('a secret is sent only when something was typed', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.enterText(find.byType(EditableText).first, 'u-1234567890');
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.tap(find.text('Save changes'));
      await settle(tester);

      expect(jsonDecode(coolify.writes.single.body), {
        'pushover_user_key': 'u-1234567890',
      });
    });

    testWidgets('a secret can be shown, a choice is sent', (tester) async {
      await pumpPage(tester);
      bool hidden() => tester
          .widget<EditableText>(find.byType(EditableText).first)
          .obscureText;
      expect(hidden(), isTrue);
      await tester.tap(find.byIcon(LucideIcons.eye).first);
      await tester.pumpAndSettle();
      expect(hidden(), isFalse);
      await tester.tap(find.byIcon(LucideIcons.eyeOff).first);
      await tester.pumpAndSettle();
      expect(hidden(), isTrue);

      await tester.pumpWidget(const SizedBox());
      tester.view.physicalSize = const Size(1200, 9000);
      addTearDown(tester.view.reset);
      await pumpPage(tester, channel: NotificationChannel.email);
      await tester.tap(find.byType(ShadSelect<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ShadOption<String>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await settle(tester);
      expect(
        jsonDecode(coolify.writes.single.body),
        contains('smtp_encryption'),
      );
    });

    testWidgets('a rejected save shows the server message', (tester) async {
      await pumpPage(tester, patchStatus: 422);
      await tester.enterText(find.byType(EditableText).first, 'bad');
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.tap(find.text('Save changes'));
      await settle(tester);

      expect(find.textContaining('The key is invalid.'), findsWidgets);
    });

    testWidgets('email prefills the returned settings', (tester) async {
      await pumpPage(tester, channel: NotificationChannel.email);

      expect(find.text('Use system-wide settings'), findsOneWidget);
      expect(find.text('SMTP'), findsOneWidget);
      expect(find.text('Resend'), findsOneWidget);
      expect(find.text('StartTLS'), findsOneWidget);
      expect(find.text('587'), findsOneWidget);
    });
  });

  group('landing page and dedicated pages', () {
    Future<void> pumpPage(
      WidgetTester tester,
      FakeCoolify coolify,
      Widget page,
    ) async {
      await tester.pumpWidget(
        coolify.scope(ShadApp(theme: buildLightTheme(), home: page)),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('the landing page lists the channels and loads nothing', (
      tester,
    ) async {
      final coolify = FakeCoolify({
        'GET /notifications/*': (_) =>
            FakeCoolify.json({'id': 1, 'discord_enabled': false}),
      });
      await pumpPage(
        tester,
        coolify,
        const Scaffold(body: NotificationsPage()),
      );

      for (final channel in NotificationChannel.values) {
        expect(find.text(channel.label), findsOneWidget);
      }
      expect(coolify.requests, isEmpty);
      // no tabs any more
      expect(find.byType(ShadTabs), findsNothing);
    });

    testWidgets('a channel opens its own page', (tester) async {
      final coolify = FakeCoolify({
        'GET /notifications/*': (_) => FakeCoolify.json({
          'id': 1,
          'discord_enabled': false,
          'deployment_failure_discord_notifications': true,
        }),
      });
      await tester.pumpWidget(
        coolify.scope(
          ShadApp(
            theme: buildLightTheme(),
            home: const Scaffold(body: NotificationsPage()),
          ),
        ),
      );
      await tester.tap(find.text('Discord'));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();

      expect(coolify.requests.map((r) => r.url.path), [
        '/api/v1/notifications/discord',
      ]);
      expect(find.text('Deployment failure'), findsOneWidget);
      expect(find.text('Save changes'), findsNothing);
    });

    testWidgets('Firebase shows the server half and leads to the device half', (
      tester,
    ) async {
      final coolify = FakeCoolify({
        'GET /notifications/*': (_) => FakeCoolify.json({
          'id': 1,
          'fcm_enabled': false,
          'fcm_target_type': 'token',
          'fcm_target': '',
          'deployment_failure_fcm_notifications': true,
        }),
      });
      await tester.pumpWidget(
        coolify.scope(
          ShadApp(
            theme: buildLightTheme(),
            home: const Scaffold(body: NotificationsPage()),
          ),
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

      expect(coolify.requests.map((r) => '${r.method} ${r.url.path}'), [
        'GET /api/v1/notifications/fcm',
      ]);
      expect(find.text('This device'), findsOneWidget);
      expect(find.byType(FcmDeviceSection), findsNothing);
      expect(find.text('Device token'), findsWidgets);
      expect(find.textContaining('Delete'), findsNothing);
    });
  });
}
