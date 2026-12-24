import 'dart:async';
import 'dart:convert';

import 'package:coolify_mobile/core/services/fcm_client_config.dart';
import 'package:coolify_mobile/app/push_navigation.dart';
import 'package:coolify_mobile/core/services/fcm_client_service.dart';
import 'package:coolify_mobile/core/services/push_target.dart';
import 'package:coolify_mobile/pages/notifications/fcm_device_section.dart';
import 'package:coolify_mobile/components/unsaved_changes.dart';
import 'package:file_picker/file_picker.dart';
// The package offers no other way to stand in for the system's picker.
// ignore: implementation_imports
import 'package:file_picker/src/platform/file_picker_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_device.dart';
import 'support/record_testing.dart';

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
  Future<void> initialize(FcmClientConfig config) async {
    calls.add('init ${config.projectId}');
    await starting;
  }

  /// Holds or fails the start of Firebase.
  Future<void>? starting;
  Object? tokenError;
  Object? deleteError;

  @override
  Future<bool> requestPermission() async {
    calls.add('permission');
    return allowed;
  }

  @override
  Future<void> setAutoInit(bool enabled) async => calls.add('auto $enabled');
  @override
  Future<String?> getToken() async {
    if (tokenError case final error?) throw error;
    return token;
  }

  @override
  Future<void> deleteToken() async {
    if (deleteError case final error?) throw error;
    calls.add('delete');
  }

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

    test(
      'a tap is kept until the app opens it, also one that started it',
      () async {
        SharedPreferences.setMockInitialValues({
          'fcm.config': jsonEncode(_config.toJson()),
          'fcm.enabled': true,
        });
        final cold = _FakePlatform()
          ..initial = const FcmMessage(event: 'deployment_failed');
        final started = FcmClientService(platform: cold);
        await started.startup();

        expect(started.openRequest.value?.event, 'deployment_failed');
        expect(started.takeOpenRequest()?.event, 'deployment_failed');
        expect(started.takeOpenRequest(), isNull);

        cold.opened.add(const FcmMessage(event: 'test'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(started.openRequest.value?.event, 'test');
      },
    );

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

  group('message data', () {
    test('reads event, buttons and payload from the JSON strings', () {
      final message = FcmMessage.fromData(
        title: 'Deployment failed',
        body: 'api in production',
        data: {
          'level': 'error',
          'event': 'deployment_failed',
          'url': 'https://coolify.test/d/1',
          'buttons': jsonEncode([
            {'text': 'Open deployment', 'url': 'https://coolify.test/d/1'},
            {'text': '', 'url': 'https://x'},
            'junk',
          ]),
          'payload': jsonEncode({
            'event': 'deployment_failed',
            'deployment_uuid': 'd1',
            'application_uuid': 'a1',
          }),
        },
      );

      expect(message.level, 'error');
      expect(message.event, 'deployment_failed');
      expect(message.buttons.single.text, 'Open deployment');
      expect(message.payload['deployment_uuid'], 'd1');
    });

    test('missing or broken JSON leaves them empty, not a crash', () {
      final message = FcmMessage.fromData(
        data: {'buttons': '[oops', 'payload': '"text"', 'event': ' '},
      );
      expect(message.buttons, isEmpty);
      expect(message.payload, isEmpty);
      expect(message.event, isNull);
    });
  });

  group('tap target', () {
    PushTarget? target(
      String event,
      Map<String, dynamic> payload, {
      String? url,
    }) => PushTarget.fromMessage(
      FcmMessage(event: event, payload: {'event': event, ...payload}, url: url),
    );

    test('a deployment opens the deployment, not the dashboard', () {
      final result = target('deployment_success', {
        'deployment_uuid': 'd1',
        'application_uuid': 'a1',
        'application_name': 'api',
      });
      expect(
        result,
        isA<DeploymentTarget>()
            .having((t) => t.deploymentUuid, 'uuid', 'd1')
            .having((t) => t.applicationName, 'name', 'api'),
      );
    });

    test('application events open the application', () {
      for (final event in ['status_changed', 'restart_limit_reached']) {
        expect(
          target(event, {'application_uuid': 'a1', 'resource_name': 'api'}),
          isA<ApplicationTarget>().having(
            (t) => t.applicationUuid,
            'uuid',
            'a1',
          ),
        );
      }
    });

    test('server events open the server', () {
      for (final event in [
        'server_unreachable',
        'high_disk_usage',
        'container_restarted',
      ]) {
        expect(
          target(event, {'server_uuid': 's1', 'server_name': 'main'}),
          isA<ServerTarget>().having((t) => t.serverUuid, 'uuid', 's1'),
        );
      }
    });

    test('a backup of a standalone database opens the database', () {
      expect(
        target('backup_failed', {
          'database_uuid': 'db1',
          'database_type': r'App\Models\StandalonePostgresql',
        }),
        isA<DatabaseTarget>()
            .having((t) => t.databaseUuid, 'uuid', 'db1')
            .having((t) => t.engine, 'engine', 'postgresql'),
      );
      // a service database has no page of its own: the web link
      expect(
        target('backup_failed', {
          'database_uuid': 'db1',
          'database_type': r'App\Models\ServiceDatabase',
        }, url: 'https://coolify.test/b'),
        isA<WebTarget>(),
      );
    });

    test('the test message opens the Firebase settings', () {
      expect(target('test', {}), isA<NotificationsTarget>());
    });

    test('anything else opens the web link, only http(s), or nothing', () {
      expect(
        target('ssl_certificate_renewal', {}, url: 'https://coolify.test/x'),
        isA<WebTarget>(),
      );
      expect(target('general', {}, url: 'intent://evil'), isNull);
      expect(target('general', {}), isNull);
    });

    test('every in-app target has a page', () {
      for (final t in const <PushTarget>[
        DeploymentTarget(deploymentUuid: 'd'),
        ApplicationTarget(applicationUuid: 'a'),
        DatabaseTarget(databaseUuid: 'db', engine: 'postgresql'),
        ServerTarget(serverUuid: 's'),
        NotificationsTarget(),
      ]) {
        expect(pushTargetPage(t), isNotNull, reason: '$t');
      }
      expect(pushTargetPage(const WebTarget('https://x.test')), isNull);
    });
  });

  group('device section', () {
    Future<FcmClientService> pump(
      WidgetTester tester, {
      FcmFilePicker? pick,
      _FakePlatform? platform,
      VoidCallback? onRestart,
    }) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(2400, 6000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final service = FcmClientService(platform: platform ?? _FakePlatform());
      await tester.runAsync(service.startup);
      await tester.pumpWidget(
        ShadApp(
          builder: (context, child) => ShadSonner(child: child!),
          home: Scaffold(
            body: SingleChildScrollView(
              child: FcmDeviceSection(
                service: service,
                onRestart: onRestart ?? () {},
                pickFile: pick ?? () async => null,
              ),
            ),
          ),
        ),
      );
      return service;
    }

    Future<void> settle(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      // the button's press animation still runs on a timer
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('import the file, switch on and show the token', (
      tester,
    ) async {
      final service = await pump(tester, pick: () async => _googleServices());

      // the switch is locked until a project is set
      expect(find.text('Set up the Firebase project first.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('fcm-import')));
      await settle(tester);
      expect(service.state.value.config, _config);
      expect(find.text('my-project'), findsOneWidget);
      expect(find.text('Replace file'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('fcm-enabled')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('fcm-enabled')));
      await settle(tester);

      expect(find.byKey(const Key('fcm-token')), findsOneWidget);
      expect(find.text('token-1'), findsOneWidget);
      expect(find.text('Copy token'), findsOneWidget);
    });

    testWidgets('a file of another app says so and saves nothing', (
      tester,
    ) async {
      final service = await pump(
        tester,
        pick: () async => _googleServices(package: 'com.else'),
      );
      await tester.tap(find.byKey(const Key('fcm-import')));
      await settle(tester);

      expect(find.byKey(const Key('fcm-form-error')), findsOneWidget);
      expect(find.textContaining(_package), findsWidgets);
      expect(service.state.value.config, isNull);
    });

    testWidgets('cancelling the picker changes nothing', (tester) async {
      final service = await pump(tester);
      await tester.tap(find.byKey(const Key('fcm-import')));
      await settle(tester);

      expect(find.byKey(const Key('fcm-form-error')), findsNothing);
      expect(service.state.value.config, isNull);
    });

    testWidgets('by hand: a wrong App ID is reported and not saved', (
      tester,
    ) async {
      final service = await pump(tester);
      await tester.tap(find.text('Enter the values by hand'));
      await tester.pump();

      final inputs = find.byType(EditableText);
      await tester.enterText(inputs.at(0), 'p');
      await tester.enterText(inputs.at(1), 'web:1');
      await tester.enterText(inputs.at(2), 'k');
      await tester.enterText(inputs.at(3), '1');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(find.textContaining('App ID must look like'), findsOneWidget);
      expect(service.state.value.config, isNull);
    });

    testWidgets('by hand: valid values are saved', (tester) async {
      final service = await pump(tester);
      await tester.tap(find.text('Enter the values by hand'));
      await tester.pump();

      final inputs = find.byType(EditableText);
      await tester.enterText(inputs.at(0), _config.projectId);
      await tester.enterText(inputs.at(1), _config.appId);
      await tester.enterText(inputs.at(2), _config.apiKey);
      await tester.enterText(inputs.at(3), _config.senderId);
      await tester.tap(find.text('Save'));
      await settle(tester);

      expect(service.state.value.config, _config);
      expect(find.text('Edit'), findsOneWidget);
    });

    testWidgets('typed values can be dropped again', (tester) async {
      final service = await pump(tester);
      await tester.tap(find.text('Enter the values by hand'));
      await tester.pump();
      await tester.enterText(find.byType(EditableText).first, 'p');
      await tester.pump();
      // Leaving the page would lose them.
      final guard = tester.widget<UnsavedChanges>(find.byType(UnsavedChanges));
      expect(guard.isDirty(), isTrue);
      await tester.enterText(find.byType(EditableText).first, '');
      expect(guard.isDirty(), isFalse);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(guard.isDirty(), isFalse);
      expect(find.byType(EditableText), findsNothing);
      expect(service.state.value.config, isNull);
    });

    testWidgets('a file that cannot be read says so', (tester) async {
      await pump(tester, pick: () async => throw Exception('no access'));
      await tester.tap(find.byKey(const Key('fcm-import')));
      await settle(tester);
      expect(find.textContaining('no access'), findsOneWidget);
    });

    testWidgets('the token is copied, another project needs a restart', (
      tester,
    ) async {
      final copied = fakeClipboard();
      var restarts = 0;
      final service = await pump(
        tester,
        pick: () async => _googleServices(),
        onRestart: () => restarts++,
      );
      await tester.tap(find.byKey(const Key('fcm-import')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('fcm-enabled')));
      await settle(tester);
      await tester.tap(find.text('Copy token'));
      await settle(tester);
      expect(copied(), 'token-1');
      await dropToasts(tester);

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'other');
      await tester.tap(find.text('Save'));
      await settle(tester);
      await settle(tester);
      expect(service.state.value.restartRequired, isTrue);
      await tester.tap(find.text('Close app'));
      await tester.pumpAndSettle();
      expect(restarts, 1);
      await dropToasts(tester);
    });

    testWidgets('shows what Firebase complains about', (tester) async {
      await pump(
        tester,
        pick: () async => _googleServices(),
        platform: _FakePlatform()..allowed = false,
      );
      await tester.tap(find.byKey(const Key('fcm-import')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('fcm-enabled')));
      await settle(tester);
      expect(find.textContaining('not allowed'), findsOneWidget);
      await dropToasts(tester);
    });

    testWidgets('elsewhere than on Android there is nothing to set up', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await pump(tester);
      expect(find.textContaining('only available on Android'), findsOneWidget);
      await tester.pumpAndSettle();
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('the file comes from the picker of the system', (tester) async {
      final before = FilePickerPlatform.instance;
      final picker = _FakePicker();
      FilePickerPlatform.instance = picker;
      addTearDown(() => FilePickerPlatform.instance = before);
      SharedPreferences.setMockInitialValues({});
      final service = FcmClientService(platform: _FakePlatform());
      await tester.pumpWidget(
        ShadApp(
          builder: (context, child) => ShadSonner(child: child!),
          home: Scaffold(
            body: SingleChildScrollView(
              child: FcmDeviceSection(service: service),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('fcm-import')));
      await settle(tester);
      expect(service.state.value.config, isNull);

      picker.content = _googleServices();
      await tester.tap(find.byKey(const Key('fcm-import')));
      await settle(tester);
      expect(service.state.value.config, _config);
      await dropToasts(tester);
    });
  });

  group('trouble with Firebase', () {
    Future<(FcmClientService, _FakePlatform)> start([
      Map<String, Object> saved = const {},
    ]) async {
      SharedPreferences.setMockInitialValues(saved);
      final platform = _FakePlatform();
      return (FcmClientService(platform: platform), platform);
    }

    final configured = {'fcm.config': jsonEncode(_config.toJson())};

    test('does not keep the app from starting', () async {
      final (service, platform) = await start({
        ...configured,
        'fcm.tokenChangedAt': 1000,
      });
      platform.starting = Future<void>.error('broken')..ignore();
      await service.startup();
      expect(service.state.value.error, 'Firebase: broken');
      expect(service.state.value.tokenChangedAt!.millisecondsSinceEpoch, 1000);
    });

    test('is shown when saving, as are wrong values', () async {
      final (service, platform) = await start();
      await service.saveConfig(
        const FcmClientConfig(
          projectId: '',
          appId: '',
          apiKey: '',
          senderId: '',
        ),
      );
      expect(service.state.value.error, isNotNull);
      expect(service.state.value.config, isNull);
      platform.starting = Future<void>.error('broken')..ignore();
      await service.saveConfig(_config);
      expect(service.state.value.error, 'Firebase: broken');
      expect(service.state.value.busy, isFalse);
    });

    testWidgets('a start without an end is given up', (tester) async {
      final (service, platform) = await start(configured);
      platform.starting = Completer<void>().future;
      unawaited(service.startup());
      await tester.pump(const Duration(seconds: 9));
      unawaited(service.enable());
      await tester.pump(const Duration(seconds: 9));
      expect(service.state.value.error, 'Firebase did not answer in time.');
    });

    test('any other error is shown as it is', () async {
      final (service, platform) = await start(configured);
      await service.startup();
      platform.tokenError = 'SERVICE_NOT_AVAILABLE';
      await service.enable();
      expect(service.state.value.error, 'SERVICE_NOT_AVAILABLE');
    });

    test('a token that could not be deleted leaves it on', () async {
      final (service, platform) = await start(configured);
      await service.startup();
      await service.enable();
      platform.deleteError = 'offline';
      await service.disable();
      expect(service.state.value.error, 'offline');
      expect(service.state.value.enabled, isTrue);
    });

    test('the first token that arrives is no change', () async {
      final (service, platform) = await start({
        ...configured,
        'fcm.enabled': true,
      });
      await service.startup();
      platform.refresh.add('first');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(service.state.value.token, 'first');
      expect(service.state.value.tokenChangedAt, isNull);
    });

    test('an incomplete file names what is missing', () {
      final file = jsonDecode(_googleServices()) as Map;
      (file['project_info'] as Map).remove('project_number');
      expect(
        () => FcmClientConfig.fromGoogleServicesJson(
          jsonEncode(file),
          packageName: _package,
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('incomplete'),
          ),
        ),
      );
    });

    test('equal configurations are one', () {
      expect({_config, _config.trimmed()}, hasLength(1));
    });
  });
}

class _FakePicker extends FilePickerPlatform {
  String? content;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
    bool cancelUploadOnWindowBlur = true,
  }) async {
    final text = content;
    if (text == null) return null;
    final bytes = Uint8List.fromList(utf8.encode(text));
    return FilePickerResult([
      PlatformFile(
        name: 'google-services.json',
        size: bytes.length,
        bytes: bytes,
      ),
    ]);
  }
}
