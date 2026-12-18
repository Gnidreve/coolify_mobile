import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fcm_client_config.dart';

/// A push message as the app needs it.
class FcmMessage {
  const FcmMessage({this.title, this.body, this.url, this.level});

  final String? title;
  final String? body;

  /// `data.url` of Coolify's message, the page to open on tap.
  final String? url;

  /// `info`, `success`, `warning` or `error`.
  final String? level;
}

/// The Firebase calls, behind an interface so the service can be tested
/// without the plugins.
abstract class FcmPlatform {
  Future<void> initialize(FcmClientConfig config);
  Future<bool> requestPermission();
  Future<void> setAutoInit(bool enabled);
  Future<String?> getToken();
  Future<void> deleteToken();
  Stream<String> get onTokenRefresh;
  Stream<FcmMessage> get onMessage;
  Stream<FcmMessage> get onMessageOpened;
  Future<FcmMessage?> getInitialMessage();
}

class FirebaseFcmPlatform implements FcmPlatform {
  FcmMessage _map(RemoteMessage message) => FcmMessage(
    title: message.notification?.title,
    body: message.notification?.body,
    url: message.data['url']?.toString(),
    level: message.data['level']?.toString(),
  );

  @override
  Future<void> initialize(FcmClientConfig config) async {
    if (Firebase.apps.isNotEmpty) return;
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: config.apiKey,
        appId: config.appId,
        messagingSenderId: config.senderId,
        projectId: config.projectId,
      ),
    );
  }

  @override
  Future<bool> requestPermission() async {
    final settings = await FirebaseMessaging.instance.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<void> setAutoInit(bool enabled) =>
      FirebaseMessaging.instance.setAutoInitEnabled(enabled);

  @override
  Future<String?> getToken() => FirebaseMessaging.instance.getToken();

  @override
  Future<void> deleteToken() => FirebaseMessaging.instance.deleteToken();

  @override
  Stream<String> get onTokenRefresh =>
      FirebaseMessaging.instance.onTokenRefresh;

  @override
  Stream<FcmMessage> get onMessage => FirebaseMessaging.onMessage.map(_map);

  @override
  Stream<FcmMessage> get onMessageOpened =>
      FirebaseMessaging.onMessageOpenedApp.map(_map);

  @override
  Future<FcmMessage?> getInitialMessage() async {
    final message = await FirebaseMessaging.instance.getInitialMessage();
    return message == null ? null : _map(message);
  }
}

/// What the screen shows.
@immutable
class FcmClientState {
  const FcmClientState({
    this.config,
    this.enabled = false,
    this.token,
    this.tokenChangedAt,
    this.busy = false,
    this.error,
    this.restartRequired = false,
  });

  final FcmClientConfig? config;
  final bool enabled;
  final String? token;
  final DateTime? tokenChangedAt;
  final bool busy;
  final String? error;

  /// The default Firebase app of a running process cannot switch projects.
  final bool restartRequired;

  FcmClientState copyWith({
    FcmClientConfig? config,
    bool? enabled,
    Object? token = _keep,
    Object? tokenChangedAt = _keep,
    bool? busy,
    Object? error = _keep,
    bool? restartRequired,
  }) => FcmClientState(
    config: config ?? this.config,
    enabled: enabled ?? this.enabled,
    token: identical(token, _keep) ? this.token : token as String?,
    tokenChangedAt: identical(tokenChangedAt, _keep)
        ? this.tokenChangedAt
        : tokenChangedAt as DateTime?,
    busy: busy ?? this.busy,
    error: identical(error, _keep) ? this.error : error as String?,
    restartRequired: restartRequired ?? this.restartRequired,
  );
}

const Object _keep = Object();

/// Receiving Coolify's push messages on this device. The Firebase project is
/// configured at runtime, so it works with any project and needs no build with
/// a baked-in `google-services.json`.
class FcmClientService {
  FcmClientService({FcmPlatform? platform})
    : _platform = platform ?? FirebaseFcmPlatform();

  static final FcmClientService instance = FcmClientService();

  /// The Android application id the Firebase app has to be registered for.
  static const packageName = 'com.everding.coolify_mobile';

  static const _kConfig = 'fcm.config';
  static const _kEnabled = 'fcm.enabled';
  static const _kToken = 'fcm.lastToken';
  static const _kTokenChangedAt = 'fcm.tokenChangedAt';

  final FcmPlatform _platform;
  final ValueNotifier<FcmClientState> state = ValueNotifier(
    const FcmClientState(),
  );
  final StreamController<FcmMessage> _foreground = StreamController.broadcast();
  final StreamController<String> _opened = StreamController.broadcast();

  bool _initialized = false;
  bool _listening = false;

  /// Messages that arrive while the app is open: the system shows nothing then.
  Stream<FcmMessage> get foregroundMessages => _foreground.stream;

  /// Pages to open after a tap on a notification.
  Stream<String> get openedUrls => _opened.stream;

  /// Loads what was saved and, with a saved configuration, starts Firebase.
  /// Never throws: a broken Firebase must not keep the app from starting.
  Future<void> startup() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kConfig);
    FcmClientConfig? config;
    if (raw != null) {
      try {
        final json = jsonDecode(raw);
        if (json is Map) config = FcmClientConfig.fromJson(Map.from(json));
      } catch (_) {}
    }
    final changedAt = prefs.getInt(_kTokenChangedAt);
    state.value = FcmClientState(
      config: config,
      enabled: config != null && (prefs.getBool(_kEnabled) ?? false),
      token: prefs.getString(_kToken),
      tokenChangedAt: changedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(changedAt),
    );
    if (config == null) return;

    try {
      await _ensureInitialized(config).timeout(const Duration(seconds: 8));
      if (state.value.enabled) await _listen();
    } catch (error) {
      state.value = state.value.copyWith(error: 'Firebase: $error');
    }
  }

  Future<void> _ensureInitialized(FcmClientConfig config) async {
    if (_initialized) return;
    await _platform.initialize(config);
    // The system must not register a token before the user switched it on.
    await _platform.setAutoInit(state.value.enabled);
    _initialized = true;
  }

  Future<void> _listen() async {
    if (_listening) return;
    _listening = true;
    _platform.onTokenRefresh.listen(_onNewToken);
    _platform.onMessage.listen(_foreground.add);
    _platform.onMessageOpened.listen(_open);
    final initial = await _platform.getInitialMessage();
    if (initial != null) _open(initial);
  }

  void _open(FcmMessage message) {
    final url = message.url;
    if (url != null && isOpenableUrl(url)) _opened.add(url);
  }

  /// Only web pages are opened; whatever else a message carries is ignored.
  static bool isOpenableUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  Future<void> _onNewToken(String token) async {
    final previous = state.value.token;
    if (previous == token) return;
    final now = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, token);
    // A first token is not a change, there was nothing to enter before.
    final changed = previous != null;
    if (changed) {
      await prefs.setInt(_kTokenChangedAt, now.millisecondsSinceEpoch);
    }
    state.value = state.value.copyWith(
      token: token,
      tokenChangedAt: changed ? now : state.value.tokenChangedAt,
    );
  }

  /// Saves the Firebase project. Switching to a different one drops the old
  /// token first and asks for a restart, the first one needs none.
  Future<void> saveConfig(FcmClientConfig input) async {
    final config = input.trimmed();
    final problem = config.validate();
    if (problem != null) {
      state.value = state.value.copyWith(error: problem);
      return;
    }
    final current = state.value.config;
    if (current == config) return;

    state.value = state.value.copyWith(busy: true, error: null);
    try {
      var restart = false;
      if (current != null) {
        if (state.value.enabled) await disable();
        restart = _initialized;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kConfig, jsonEncode(config.toJson()));
      await prefs.remove(_kToken);
      await prefs.remove(_kTokenChangedAt);
      state.value = FcmClientState(
        config: config,
        restartRequired: restart || state.value.restartRequired,
      );
      if (!restart) {
        await _ensureInitialized(config).timeout(const Duration(seconds: 8));
      }
    } catch (error) {
      state.value = state.value.copyWith(error: 'Firebase: $error');
    } finally {
      state.value = state.value.copyWith(busy: false);
    }
  }

  /// Asks for the notification permission, registers and returns the token.
  Future<void> enable() async {
    final config = state.value.config;
    if (config == null || state.value.busy) return;
    state.value = state.value.copyWith(busy: true, error: null);
    try {
      if (state.value.restartRequired) {
        throw StateError('Restart the app to apply the new configuration.');
      }
      if (!await _platform.requestPermission()) {
        throw StateError(
          'Notifications are not allowed. Allow them for this app in the '
          'system settings.',
        );
      }
      await _ensureInitialized(config).timeout(const Duration(seconds: 8));
      await _platform.setAutoInit(true);
      final token = await _platform.getToken();
      if (token == null || token.isEmpty) {
        throw StateError(
          'No token received. Google Play services may be missing, or the '
          'configuration does not match the app.',
        );
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kEnabled, true);
      await prefs.setString(_kToken, token);
      state.value = state.value.copyWith(enabled: true, token: token);
      await _listen();
    } catch (error) {
      state.value = state.value.copyWith(error: _describe(error));
    } finally {
      state.value = state.value.copyWith(busy: false);
    }
  }

  /// Deletes the token, so nothing arrives any more.
  Future<void> disable() async {
    state.value = state.value.copyWith(busy: true, error: null);
    try {
      if (_initialized) {
        await _platform.deleteToken();
        await _platform.setAutoInit(false);
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kEnabled, false);
      await prefs.remove(_kToken);
      await prefs.remove(_kTokenChangedAt);
      state.value = FcmClientState(
        config: state.value.config,
        restartRequired: state.value.restartRequired,
      );
    } catch (error) {
      state.value = state.value.copyWith(error: _describe(error));
    } finally {
      state.value = state.value.copyWith(busy: false);
    }
  }

  static String _describe(Object error) {
    if (error is StateError) return error.message;
    if (error is TimeoutException) return 'Firebase did not answer in time.';
    return '$error';
  }
}
