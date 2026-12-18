import 'dart:async';
import 'dart:convert';

import 'package:coolify_mobile/core/services/fcm_client_config.dart';
import 'package:coolify_mobile/core/services/fcm_client_service.dart';
import 'package:coolify_mobile/pages/notifications/fcm_device_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _package = FcmClientService.packageName;

String _googleServices({String package = _package}) => jsonEncode({
  'project_info': {'project_number': '123456789', 'project_id': 'my-project'},
  'client': [
    {
      'client_info': {
        'mobilesdk_app_id': '1:123456789:android:other',
        'android_client_info': {'package_name': 'com.other.app'},
      },
      'api_key': [
        {'current_key': 'AIzaOther'},
      ],
    },
    {
      'client_info': {
        'mobilesdk_app_id': '1:123456789:android:abc123',
        'android_client_info': {'package_name': package},
      },
      'api_key': [
        {'current_key': 'AIzaMine'},
      ],
    },
  ],
});

const _config = FcmClientConfig(
  projectId: 'my-project',
  appId: '1:123456789:android:abc123',
  apiKey: 'AIzaMine',
  senderId: '123456789',
);

class _FakePlatform implements FcmPlatform {
  final calls = <String>[];
  bool allowed = true;
  String? token = 'token-1';
  final refresh = StreamController<String>.broadcast();
  final messages = StreamController<FcmMessage>.broadcast();
  final opened = StreamController<FcmMessage>.broadcast();
  FcmMessage? initial;

  @override
  Future<void> initialize(FcmClientConfig config) async =>
      calls.add('init ${config.projectId}');
  @override
  Future<bool> requestPermission() async {
    calls.add('permission');
    return allowed;
  }

  @override
  Future<void> setAutoInit(bool enabled) async => calls.add('auto $enabled');
  @override
  Future<String?> getToken() async => token;
  @override
  Future<void> deleteToken() async => calls.add('delete');
  @override
  Stream<String> get onTokenRefresh => refresh.stream;
  @override
  Stream<FcmMessage> get onMessage => messages.stream;
  @override
  Stream<FcmMessage> get onMessageOpened => opened.stream;
  @override
  Future<FcmMessage?> getInitialMessage() async => initial;
}

void main() {
  group('google-services.json', () {
    test('takes the app with the own package name', () {
      final config = FcmClientConfig.fromGoogleServicesJson(
        _googleServices(),
        packageName: _package,
      );
      expect(config, _config);
    });

    test('a project without the app says which package is missing', () {
      expect(
        () => FcmClientConfig.fromGoogleServicesJson(
          _googleServices(package: 'com.else'),
          packageName: _package,
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains(_package),
          ),
        ),
      );
    });

    test('junk is a clear error, not a crash', () {
      for (final junk in ['', 'nope', '[]', '{"a":1}']) {
        expect(
          () => FcmClientConfig.fromGoogleServicesJson(
            junk,
            packageName: _package,
          ),
          throwsFormatException,
        );
      }
    });
  });

  test('validation names the first wrong field', () {
    expect(_config.validate(), isNull);
    expect(
      const FcmClientConfig(
        projectId: 'p',
        appId: 'web:1',
        apiKey: 'k',
        senderId: '1',
      ).validate(),
      contains('App ID'),
    );
    expect(
      const FcmClientConfig(
        projectId: 'p',
        appId: '1:1:android:a',
        apiKey: 'k',
        senderId: 'abc',
      ).validate(),
      contains('Sender ID'),
    );
  });

  group('service', () {
    late _FakePlatform platform;
    late FcmClientService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      platform = _FakePlatform();
      service = FcmClientService(platform: platform);
      await service.startup();
    });

    test('nothing is started without a saved configuration', () {
      expect(platform.calls, isEmpty);
      expect(service.state.value.config, isNull);
    });

    test('enabling asks for permission and shows the token', () async {
      await service.saveConfig(_config);
      await service.enable();

      expect(service.state.value.enabled, isTrue);
      expect(service.state.value.token, 'token-1');
      expect(
        platform.calls,
        containsAllInOrder(['init my-project', 'permission', 'auto true']),
      );
    });

    test('a refused permission keeps it off with a hint', () async {
      platform.allowed = false;
      await service.saveConfig(_config);
      await service.enable();

      expect(service.state.value.enabled, isFalse);
      expect(service.state.value.error, contains('not allowed'));
    });

    test('no token (e.g. no Play services) is an error', () async {
      platform.token = null;
      await service.saveConfig(_config);
      await service.enable();

      expect(service.state.value.enabled, isFalse);
      expect(service.state.value.error, contains('No token'));
    });

    test('everything is kept across a restart', () async {
      await service.saveConfig(_config);
      await service.enable();

      final again = FcmClientService(platform: _FakePlatform());
      await again.startup();
      expect(again.state.value.config, _config);
      expect(again.state.value.enabled, isTrue);
      expect(again.state.value.token, 'token-1');
    });

    test('a new token is shown as changed', () async {
      await service.saveConfig(_config);
      await service.enable();
      platform.refresh.add('token-2');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(service.state.value.token, 'token-2');
      expect(service.state.value.tokenChangedAt, isNotNull);
    });

    test('disabling deletes the token', () async {
      await service.saveConfig(_config);
      await service.enable();
      await service.disable();

      expect(platform.calls, contains('delete'));
      expect(service.state.value.enabled, isFalse);
      expect(service.state.value.token, isNull);
    });

    test('another project drops the token and asks for a restart', () async {
      await service.saveConfig(_config);
      await service.enable();
      await service.saveConfig(
        const FcmClientConfig(
          projectId: 'other',
          appId: '1:5:android:z',
          apiKey: 'k',
          senderId: '5',
        ),
      );

      expect(platform.calls, contains('delete'));
      expect(service.state.value.restartRequired, isTrue);
      expect(service.state.value.enabled, isFalse);
      await service.enable();
      expect(service.state.value.error, contains('Restart'));
    });

    test('only web links are opened from a tap', () async {
      final urls = <String>[];
      service.openedUrls.listen(urls.add);
      await service.saveConfig(_config);
      await service.enable();

      platform.opened
        ..add(const FcmMessage(url: 'https://coolify.test/p/1'))
        ..add(const FcmMessage(url: 'intent://evil'))
        ..add(const FcmMessage(url: 'javascript:alert(1)'))
        ..add(const FcmMessage());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(urls, ['https://coolify.test/p/1']);
    });

    test('messages in the foreground are passed on', () async {
      final seen = <FcmMessage>[];
      service.foregroundMessages.listen(seen.add);
      await service.saveConfig(_config);
      await service.enable();
      platform.messages.add(const FcmMessage(title: 'Failed', level: 'error'));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(seen.single.level, 'error');
    });
  });

  group('device section', () {
    testWidgets('fill from file, save, switch on and show the token', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final platform = _FakePlatform();
      final service = FcmClientService(platform: platform);
      await tester.runAsync(service.startup);

      await tester.pumpWidget(
        ShadApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FcmDeviceSection(service: service, onRestart: () {}),
            ),
          ),
        ),
      );

      // the switch is locked until a configuration is saved
      expect(find.text('Save the configuration first.'), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('fcm-json')),
          matching: find.byType(EditableText),
        ),
        _googleServices(),
      );
      await tester.pump();
      await tester.tap(find.text('Fill from file'));
      await tester.pump();
      expect(find.text('my-project'), findsWidgets);

      await tester.tap(find.text('Save configuration'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      expect(service.state.value.config, _config);

      await tester.ensureVisible(find.byKey(const Key('fcm-enabled')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('fcm-enabled')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();

      expect(find.byKey(const Key('fcm-token')), findsOneWidget);
      expect(find.text('token-1'), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
    });

    testWidgets('a wrong App ID is reported and not saved', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final service = FcmClientService(platform: _FakePlatform());
      await tester.runAsync(service.startup);

      await tester.pumpWidget(
        ShadApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FcmDeviceSection(service: service, onRestart: () {}),
            ),
          ),
        ),
      );
      final inputs = find.byType(EditableText);
      await tester.enterText(inputs.at(1), 'p');
      await tester.enterText(inputs.at(2), 'web:1');
      await tester.enterText(inputs.at(3), 'k');
      await tester.enterText(inputs.at(4), '1');
      await tester.pump();
      await tester.tap(find.text('Save configuration'));
      await tester.pump();

      expect(find.textContaining('App ID must look like'), findsOneWidget);
      expect(service.state.value.config, isNull);
    });
  });
}
