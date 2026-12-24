import 'package:coolify_mobile/core/services/fcm_client_config.dart';
import 'package:coolify_mobile/core/services/fcm_client_service.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:firebase_messaging_platform_interface/firebase_messaging_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _Core with MockPlatformInterfaceMixin implements FirebasePlatform {
  @override
  final List<FirebaseAppPlatform> apps = [];

  @override
  FirebaseAppPlatform app([String name = defaultFirebaseAppName]) =>
      apps.single;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName != #initializeApp) {
      return super.noSuchMethod(invocation);
    }
    final app = FirebaseAppPlatform(
      defaultFirebaseAppName,
      invocation.namedArguments[#options] as FirebaseOptions,
    );
    apps.add(app);
    return Future.value(app);
  }
}

class _Messaging
    with MockPlatformInterfaceMixin
    implements FirebaseMessagingPlatform {
  final calls = <String>[];
  AuthorizationStatus status = AuthorizationStatus.authorized;
  RemoteMessage? initial;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    switch (invocation.memberName) {
      case #delegateFor || #setInitialValues:
        return this;
      case #requestPermission:
        return Future.value(
          NotificationSettings(
            alert: AppleNotificationSetting.enabled,
            announcement: AppleNotificationSetting.disabled,
            authorizationStatus: status,
            badge: AppleNotificationSetting.enabled,
            carPlay: AppleNotificationSetting.disabled,
            lockScreen: AppleNotificationSetting.enabled,
            notificationCenter: AppleNotificationSetting.enabled,
            showPreviews: AppleShowPreviewSetting.always,
            timeSensitive: AppleNotificationSetting.disabled,
            criticalAlert: AppleNotificationSetting.disabled,
            sound: AppleNotificationSetting.enabled,
            providesAppNotificationSettings: AppleNotificationSetting.disabled,
          ),
        );
      case #setAutoInitEnabled:
        calls.add('auto ${invocation.positionalArguments.single}');
        return Future<void>.value();
      case #getToken:
        return Future<String?>.value('token-1');
      case #deleteToken:
        calls.add('delete');
        return Future<void>.value();
      case #onTokenRefresh:
        return Stream.value('token-2');
      case #getInitialMessage:
        return Future.value(initial);
    }
    return super.noSuchMethod(invocation);
  }
}

const _message = RemoteMessage(
  notification: RemoteNotification(title: 'Deployed', body: 'shop is live'),
  data: {'url': 'https://coolify.test/x'},
);

void main() {
  final core = _Core();
  final messaging = _Messaging();
  final platform = FirebaseFcmPlatform();

  setUpAll(() {
    FirebasePlatform.instance = core;
    FirebaseMessagingPlatform.instance = messaging;
  });

  const config = FcmClientConfig(
    projectId: 'demo',
    appId: '1:1:android:1',
    apiKey: 'key',
    senderId: '1',
  );

  test('starts Firebase once, with the project entered in the app', () async {
    await platform.initialize(config);
    await platform.initialize(config);
    final options = core.apps.single.options;
    expect(options.projectId, 'demo');
    expect(options.appId, '1:1:android:1');
    expect(options.apiKey, 'key');
    expect(options.messagingSenderId, '1');
  });

  test('a provisional permission counts, a denied one does not', () async {
    expect(await platform.requestPermission(), isTrue);
    messaging.status = AuthorizationStatus.provisional;
    expect(await platform.requestPermission(), isTrue);
    messaging.status = AuthorizationStatus.denied;
    expect(await platform.requestPermission(), isFalse);
  });

  test('passes token calls on', () async {
    await platform.setAutoInit(true);
    expect(await platform.getToken(), 'token-1');
    expect(await platform.onTokenRefresh.first, 'token-2');
    await platform.deleteToken();
    expect(messaging.calls, ['auto true', 'delete']);
  });

  test('turns messages into those of the app', () async {
    final shown = platform.onMessage.first;
    FirebaseMessagingPlatform.onMessage.add(_message);
    expect((await shown).title, 'Deployed');
    expect((await shown).body, 'shop is live');
    final tapped = platform.onMessageOpened.first;
    FirebaseMessagingPlatform.onMessageOpenedApp.add(_message);
    expect((await tapped).url, 'https://coolify.test/x');

    expect(await platform.getInitialMessage(), isNull);
    messaging.initial = _message;
    expect((await platform.getInitialMessage())?.title, 'Deployed');
  });
}
