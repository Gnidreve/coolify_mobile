import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/services/app_toast.dart';
import '../../core/services/fcm_client_config.dart';
import '../../core/services/fcm_client_service.dart';

/// The client half of Firebase: project configuration, the switch and the
/// device token to copy into Coolify.
class FcmDeviceSection extends StatefulWidget {
  const FcmDeviceSection({
    super.key,
    required this.service,
    this.onRestart = _exitApp,
  });

  final FcmClientService service;

  /// Ends the process, so the new Firebase project is picked up on the next
  /// start. Replaceable for tests.
  final VoidCallback onRestart;

  static void _exitApp() => exit(0);

  @override
  State<FcmDeviceSection> createState() => _FcmDeviceSectionState();
}

class _FcmDeviceSectionState extends State<FcmDeviceSection> {
  final _projectId = TextEditingController();
  final _appId = TextEditingController();
  final _apiKey = TextEditingController();
  final _senderId = TextEditingController();
  final _json = TextEditingController();
  String? _formError;
  bool _askedRestart = false;

  FcmClientService get _service => widget.service;

  @override
  void initState() {
    super.initState();
    _fill(_service.state.value.config);
    _service.state.addListener(_onState);
  }

  @override
  void dispose() {
    _service.state.removeListener(_onState);
    for (final controller in [_projectId, _appId, _apiKey, _senderId, _json]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _fill(FcmClientConfig? config) {
    _projectId.text = config?.projectId ?? '';
    _appId.text = config?.appId ?? '';
    _apiKey.text = config?.apiKey ?? '';
    _senderId.text = config?.senderId ?? '';
  }

  void _onState() {
    if (!mounted) return;
    setState(() {});
    if (_service.state.value.restartRequired && !_askedRestart) {
      _askedRestart = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _askRestart());
    }
  }

  FcmClientConfig get _typed => FcmClientConfig(
    projectId: _projectId.text,
    appId: _appId.text,
    apiKey: _apiKey.text,
    senderId: _senderId.text,
  );

  void _fromJson() {
    try {
      final config = FcmClientConfig.fromGoogleServicesJson(
        _json.text,
        packageName: FcmClientService.packageName,
      );
      setState(() {
        _formError = null;
        _fill(config);
        _json.clear();
      });
    } on FormatException catch (error) {
      setState(() => _formError = error.message);
    }
  }

  Future<void> _save() async {
    final problem = _typed.trimmed().validate();
    if (problem != null) {
      setState(() => _formError = problem);
      return;
    }
    setState(() => _formError = null);
    await _service.saveConfig(_typed);
  }

  Future<void> _askRestart() async {
    if (!mounted) return;
    await showShadDialog<void>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: const Text('Restart required'),
        description: const Text(
          'The app has to restart to use the new Firebase project. Open it '
          'again afterwards, then switch notifications on to get a new token.',
        ),
        actions: [
          ShadButton(
            onPressed: widget.onRestart,
            child: const Text('Close app'),
          ),
        ],
      ),
    );
  }

  Future<void> _copy(String token) async {
    await Clipboard.setData(ClipboardData(text: token));
    if (mounted) AppToast.success(context, 'Token copied.');
  }

  bool get _dirty {
    final saved = _service.state.value.config;
    return saved == null || saved != _typed.trimmed();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final state = _service.state.value;

    if (defaultTargetPlatform != TargetPlatform.android) {
      return Text(
        'Push messages are only available on Android.',
        style: theme.textTheme.muted,
      );
    }

    final saved = state.config != null;
    final token = state.token;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShadInput(
          key: const Key('fcm-json'),
          controller: _json,
          placeholder: const Text('Paste google-services.json'),
          minLines: 1,
          maxLines: 3,
          enabled: !state.busy,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        ShadButton.outline(
          onPressed: state.busy || _json.text.trim().isEmpty ? null : _fromJson,
          child: const Text('Fill from file'),
        ),
        const SizedBox(height: 16),
        _field('Project ID', _projectId, 'my-project', state.busy),
        const SizedBox(height: 12),
        _field('App ID', _appId, '1:123456789:android:abc123', state.busy),
        const SizedBox(height: 12),
        _field('API key', _apiKey, 'AIza…', state.busy),
        const SizedBox(height: 12),
        _field('Sender ID', _senderId, '123456789', state.busy),
        const SizedBox(height: 8),
        Text(
          'Register an Android app named ${FcmClientService.packageName} in '
          'your Firebase project. If the API key is restricted to apps, allow '
          'this app\'s signing fingerprint (SHA-1).',
          style: theme.textTheme.muted,
        ),
        if (_formError != null) ...[
          const SizedBox(height: 8),
          Text(
            _formError!,
            style: TextStyle(color: theme.colorScheme.destructive),
          ),
        ],
        const SizedBox(height: 12),
        ShadButton(
          onPressed: state.busy || !_dirty ? null : _save,
          child: Text(saved ? 'Update configuration' : 'Save configuration'),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Expanded(child: Text('Notifications enabled')),
            ShadSwitch(
              key: const Key('fcm-enabled'),
              value: state.enabled,
              onChanged: !saved || state.busy
                  ? null
                  : (value) => value ? _service.enable() : _service.disable(),
            ),
          ],
        ),
        if (!saved) ...[
          const SizedBox(height: 4),
          Text('Save the configuration first.', style: theme.textTheme.muted),
        ],
        if (state.error != null) ...[
          const SizedBox(height: 8),
          Text(
            state.error!,
            style: TextStyle(color: theme.colorScheme.destructive),
          ),
        ],
        if (state.enabled && token != null) ...[
          const SizedBox(height: 16),
          if (state.tokenChangedAt != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'The token has changed. Enter the new one in Coolify.',
                style: TextStyle(color: theme.colorScheme.destructive),
              ),
            ),
          Text('Device token', style: theme.textTheme.h4),
          const SizedBox(height: 8),
          SelectableText(
            token,
            key: const Key('fcm-token'),
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
          const SizedBox(height: 8),
          ShadButton.outline(
            onPressed: () => _copy(token),
            leading: const Icon(LucideIcons.copy, size: 16),
            child: const Text('Copy'),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter this token in the server settings below as the device '
            'token, save, then send a test message from Coolify.',
            style: theme.textTheme.muted,
          ),
        ],
        const SizedBox(height: 8),
        Text(
          'Switching off deletes the token. Also switch the channel off in '
          'Coolify, or it turns itself off after 3 failed attempts.',
          style: theme.textTheme.muted,
        ),
      ],
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String placeholder,
    bool busy,
  ) {
    return ShadInputFormField(
      controller: controller,
      enabled: !busy,
      label: Text(label),
      placeholder: Text(placeholder),
      autocorrect: false,
      onChanged: (_) => setState(() {}),
    );
  }
}
