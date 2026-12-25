import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'dart:async';

import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../components/coolify_scope.dart';
import '../core/services/app_shell_service.dart';
import '../core/services/app_toast.dart';
import '../core/services/fcm_client_service.dart';
import '../core/services/push_target.dart';
import '../core/services/coolify_connection.dart';
import '../core/services/credentials_service.dart';
import '../core/services/preferences_service.dart';
import '../core/services/update_service.dart';
import '../pages/home/index.dart';
import '../pages/login/index.dart';
import '../pages/login/token_permissions_page.dart';
import '../pages/update/update_required_page.dart';
import '../theme.dart';
import 'push_navigation.dart';

class CoolifyApp extends StatefulWidget {
  const CoolifyApp({super.key, required this.connection, this.updates});

  /// The instance the app talks to.
  final CoolifyConnection connection;

  /// Where the app looks for its own updates. Replaceable for tests.
  final UpdateService? updates;

  @override
  State<CoolifyApp> createState() => _CoolifyAppState();
}

class _CoolifyAppState extends State<CoolifyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _themeMode = PreferencesService.instance.getThemeMode();
  }

  void _onThemeModeChanged(ThemeMode mode) {
    setState(() => _themeMode = mode);
    PreferencesService.instance.setThemeMode(mode);
  }

  @override
  Widget build(BuildContext context) {
    return CoolifyScope(
      connection: widget.connection,
      child: ShadApp(
        title: 'Coolify Mobile',
        debugShowCheckedModeBanner: false,
        themeMode: _themeMode,
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        home: _SonnerShell(
          child: Builder(
            builder: (context) {
              final isDark =
                  ShadTheme.of(context).brightness == Brightness.dark;
              final bgColor = ShadTheme.of(context).colorScheme.background;
              return Theme(
                data: Theme.of(context).copyWith(
                  scaffoldBackgroundColor: bgColor,
                  appBarTheme: AppBarTheme(
                    backgroundColor: bgColor,
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,
                  ),
                ),
                child: AnnotatedRegion<SystemUiOverlayStyle>(
                  value: SystemUiOverlayStyle(
                    systemNavigationBarColor: bgColor,
                    systemNavigationBarIconBrightness: isDark
                        ? Brightness.light
                        : Brightness.dark,
                    systemNavigationBarContrastEnforced: false,
                    systemNavigationBarDividerColor: Colors.transparent,
                  ),
                  child: _RootGate(
                    onThemeModeChanged: _onThemeModeChanged,
                    updates: widget.updates,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Wraps [child] in a [ShadSonner] with a bottom padding that always sits
/// above the native navigation bar. Reacts to metric changes (e.g. rotation,
/// keyboard) via [WidgetsBindingObserver] so the inset is never stale.
class _SonnerShell extends StatefulWidget {
  const _SonnerShell({required this.child});

  final Widget child;

  @override
  State<_SonnerShell> createState() => _SonnerShellState();
}

class _SonnerShellState extends State<_SonnerShell>
    with WidgetsBindingObserver {
  double _bottomInset = 0;
  static const double _horizontalPadding = 16;
  static const double _topPadding = 16;
  static const double _bottomSpacingAboveSafeArea = 20;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updateInset();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _updateInset();

  void _updateInset() {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final inset = view.viewPadding.bottom / view.devicePixelRatio;
    if (inset != _bottomInset) {
      setState(() => _bottomInset = inset);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ShadSonner(
      padding: EdgeInsets.fromLTRB(
        _horizontalPadding,
        _topPadding,
        _horizontalPadding,
        _topPadding + _bottomInset + _bottomSpacingAboveSafeArea,
      ),
      child: widget.child,
    );
  }
}

enum _GateState {
  updateRequired,
  loading,
  login,
  permissions,
  healthError,
  home,
}

/// Decides whether to show the login screen or the home screen.
/// On first open with stored credentials a health check is performed.
class _RootGate extends StatefulWidget {
  const _RootGate({required this.onThemeModeChanged, this.updates});

  final ValueChanged<ThemeMode> onThemeModeChanged;
  final UpdateService? updates;

  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> with WidgetsBindingObserver {
  /// How long the splash screen may stay. Android takes an app that shows
  /// nothing for 5 seconds for a hanging one.
  static const _longestSplash = Duration(seconds: 4);

  _GateState _state = _GateState.loading;
  Timer? _splash;
  late final _updateService = widget.updates ?? UpdateService();
  AppUpdate? _update;
  String _currentVersion = '';
  String _healthErrorTitle = 'Connection failed';
  String _healthErrorMessage =
      'The Coolify instance did not respond. Check your network or instance URL.';

  final List<StreamSubscription<Object?>> _pushSubscriptions = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Android keeps the splash screen until the first frame, so it covers the
    // checks and gives way to the first real page.
    WidgetsBinding.instance.deferFirstFrame();
    _splash = Timer(_longestSplash, _endSplash);
    _checkForUpdate();
    _listenForPush();
  }

  void _endSplash() {
    if (_splash == null) return;
    _splash!.cancel();
    _splash = null;
    WidgetsBinding.instance.allowFirstFrame();
  }

  /// The app can stay open for days, and the server be updated meanwhile.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final isConnected =
        _state == _GateState.home || _state == _GateState.permissions;
    if (state != AppLifecycleState.resumed || !isConnected) return;
    final connection = CoolifyScope.of(context);
    connection.refresh().then((_) {
      AppShellService.instance.showServer(connection.server);
    });
  }

  @override
  void dispose() {
    _endSplash();
    WidgetsBinding.instance.removeObserver(this);
    for (final subscription in _pushSubscriptions) {
      subscription.cancel();
    }
    FcmClientService.instance.openRequest.removeListener(_openTappedMessage);
    super.dispose();
  }

  /// The system shows push messages itself while the app is closed. Open, it
  /// has to show them; a tap on one opens the page it is about.
  void _listenForPush() {
    final push = FcmClientService.instance;
    _pushSubscriptions.add(
      push.foregroundMessages.listen((message) {
        if (!mounted) return;
        final title = message.title;
        final body = message.body;
        if (title == null && body == null) return;
        final text = (body ?? title)!;
        final target = PushTarget.fromMessage(message);
        final onOpen = target == null || _state != _GateState.home
            ? null
            : () => openPushTarget(context, target);
        if (message.level == 'error') {
          AppToast.error(context, text, title: title, onAction: onOpen);
        } else if (message.level == 'success') {
          AppToast.success(context, text, title: title, onAction: onOpen);
        } else {
          AppToast.info(context, text, title: title, onAction: onOpen);
        }
      }),
    );
    push.openRequest.addListener(_openTappedMessage);
  }

  /// Opens the page of a tapped notification once the app is past login and
  /// update check; a tap that started the app waits here until then.
  void _openTappedMessage() {
    if (!mounted || _state != _GateState.home) return;
    final push = FcmClientService.instance;
    if (push.openRequest.value == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _state != _GateState.home) return;
      final message = push.takeOpenRequest();
      final target = message == null ? null : PushTarget.fromMessage(message);
      if (target != null) openPushTarget(context, target);
    });
  }

  /// Runs once at app start. A newer release blocks the app until installed;
  /// if the check fails the app starts normally. The instance is checked at
  /// the same time instead of after it, both are network round trips.
  Future<void> _checkForUpdate() async {
    final instanceCheck = _probeInstance();
    final update = await _updateService.checkForUpdate();
    if (!mounted) return;

    if (update == null) {
      _applyProbe(await instanceCheck);
      return;
    }

    String currentVersion = '';
    try {
      final info = await PackageInfo.fromPlatform();
      currentVersion = 'v${info.version}';
    } catch (_) {}
    if (!mounted) return;

    setState(() {
      _update = update;
      _currentVersion = currentVersion;
      _state = _GateState.updateRequired;
    });
    _endSplash();
  }

  /// Shows what the token may do before the first page, where Coolify tells.
  void _afterLogin() {
    if (CoolifyScope.of(context).token.value == null) {
      _check();
    } else {
      setState(() => _state = _GateState.permissions);
    }
  }

  Future<void> _check() async {
    setState(() => _state = _GateState.loading);
    _applyProbe(await _probeInstance());
  }

  /// Where the gate goes next: login, the instance or its error. Never throws.
  Future<({_GateState state, Object? error})> _probeInstance() async {
    final connection = CoolifyScope.of(context);
    final creds = CredentialsService.instance;
    try {
      if (!await creds.hasCredentials()) {
        return (state: _GateState.login, error: null);
      }
    } catch (_) {
      // Corrupt or unreadable secure storage (e.g. after keystore invalidation).
      // Clear and fall back to login so the user can re-enter credentials.
      await creds.clear();
      return (state: _GateState.login, error: null);
    }

    try {
      // The shared client: the connection opened here serves the first page.
      await connection.client();
      return (state: _GateState.home, error: null);
    } catch (error) {
      return (state: _GateState.healthError, error: error);
    }
  }

  void _applyProbe(({_GateState state, Object? error}) result) {
    if (!mounted) return;
    setState(() {
      if (result.error case final error?) {
        _healthErrorMessage = apiErrorMessage(error);
        _healthErrorTitle = connectErrorTitle(error);
      }
      _state = result.state;
    });
    _endSplash();
    _openTappedMessage();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return switch (_state) {
      _GateState.updateRequired => UpdateRequiredPage(
        update: _update!,
        currentVersion: _currentVersion,
        service: _updateService,
      ),
      _GateState.loading => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      _GateState.login => LoginPage(onLoginSuccess: _afterLogin),
      _GateState.permissions => TokenPermissionsPage(onStart: _check),
      _GateState.healthError => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _healthErrorTitle,
                    style: theme.textTheme.h3,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _healthErrorMessage,
                    style: theme.textTheme.muted,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ShadButton(onPressed: _check, child: const Text('Retry')),
                  const SizedBox(height: 12),
                  ShadButton.outline(
                    onPressed: () async {
                      await CredentialsService.instance.clear();
                      _check();
                    },
                    child: const Text('Re-enter credentials'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      _GateState.home => HomePage(
        onThemeModeChanged: widget.onThemeModeChanged,
        onLogout: () async {
          await CredentialsService.instance.clear();
          AppShellService.instance.setActiveItem(AppSidebarItem.dashboard);
          await _check();
        },
      ),
    };
  }
}
