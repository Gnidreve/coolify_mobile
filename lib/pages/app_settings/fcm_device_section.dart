import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import '../../core/services/app_toast.dart';
import '../../core/services/fcm_client_config.dart';
import '../../core/services/fcm_client_service.dart';
import '../../components/unsaved_changes.dart';

/// Reads the file the user picks, null when nothing was picked.
typedef FcmFilePicker = Future<String?> Function();

/// The client half of Firebase in two steps: the Firebase project, imported
/// from its `google-services.json`, then the switch that registers this
/// device and shows the token to enter in Coolify.
class FcmDeviceSection extends StatefulWidget {
  const FcmDeviceSection({
    super.key,
    required this.service,
    this.onRestart = _exitApp,
    this.pickFile = _pickJsonFile,
  });

  final FcmClientService service;

  /// Ends the process, so the new Firebase project is picked up on the next
  /// start. Replaceable for tests.
  final VoidCallback onRestart;

  /// Replaceable for tests.
  final FcmFilePicker pickFile;

  // Would end the tests as well.
  static void _exitApp() => exit(0); // coverage:ignore-line

  static Future<String?> _pickJsonFile() async {
    // Any type: Android's picker greys out .json files for some file managers.
    final result = await FilePicker.pickFiles(withData: true);
    final bytes = result?.files.singleOrNull?.bytes;
    if (bytes == null) return null;
    return utf8.decode(bytes, allowMalformed: true);
  }

  @override
  State<FcmDeviceSection> createState() => _FcmDeviceSectionState();
}

class _FcmDeviceSectionState extends State<FcmDeviceSection> {
  final _projectId = TextEditingController();
  final _appId = TextEditingController();
  final _apiKey = TextEditingController();
  final _senderId = TextEditingController();
  String? _formError;
  bool _editing = false;
  bool _askedRestart = false;

  FcmClientService get _service => widget.service;

  @override
  void initState() {
    super.initState();
    _service.state.addListener(_onState);
  }

  @override
  void dispose() {
    _service.state.removeListener(_onState);
    for (final controller in [_projectId, _appId, _apiKey, _senderId]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _isDirty {
    if (!_editing) return false;
    final config = _service.state.value.config;
    return _projectId.text.trim() != (config?.projectId ?? '') ||
        _appId.text.trim() != (config?.appId ?? '') ||
        _apiKey.text.trim() != (config?.apiKey ?? '') ||
        _senderId.text.trim() != (config?.senderId ?? '');
  }

  void _onState() {
    if (!mounted) return;
    setState(() {});
    if (_service.state.value.restartRequired && !_askedRestart) {
      _askedRestart = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _askRestart());
    }
  }

  void _startEditing() {
    final config = _service.state.value.config;
    _projectId.text = config?.projectId ?? '';
    _appId.text = config?.appId ?? '';
    _apiKey.text = config?.apiKey ?? '';
    _senderId.text = config?.senderId ?? '';
    setState(() {
      _formError = null;
      _editing = true;
    });
  }

  Future<void> _import() async {
    final String? source;
    try {
      source = await widget.pickFile();
    } catch (error) {
      setState(() => _formError = 'The file could not be read: $error');
      return;
    }
    if (source == null || !mounted) return;
    try {
      final config = FcmClientConfig.fromGoogleServicesJson(
        source,
        packageName: FcmClientService.packageName,
      );
      setState(() {
        _formError = null;
        _editing = false;
      });
      await _service.saveConfig(config);
      if (mounted && _service.state.value.error == null) {
        AppToast.success(context, 'Firebase project ${config.projectId} set.');
      }
    } on FormatException catch (error) {
      setState(() => _formError = error.message);
    }
  }

  Future<void> _saveTyped() async {
    final config = FcmClientConfig(
      projectId: _projectId.text,
      appId: _appId.text,
      apiKey: _apiKey.text,
      senderId: _senderId.text,
    ).trimmed();
    final problem = config.validate();
    if (problem != null) {
      setState(() => _formError = problem);
      return;
    }
    setState(() => _formError = null);
    await _service.saveConfig(config);
    if (mounted && _service.state.value.error == null) {
      setState(() => _editing = false);
    }
  }

  Future<void> _askRestart() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => CoolDialog(
        title: 'Restart required',
        actions: [
          ShadButton(
            onPressed: widget.onRestart,
            child: const Text('Close app'),
          ),
        ],
        children: const [
          Text(
            'The app has to restart to use the new Firebase project. Open it '
            'again afterwards, then switch notifications on to get a new token.',
          ),
        ],
      ),
    );
  }

  Future<void> _copy(String token) async {
    await Clipboard.setData(ClipboardData(text: token));
    if (mounted) AppToast.success(context, 'Token copied.');
  }

  @override
  Widget build(BuildContext context) =>
      UnsavedChanges(isDirty: () => _isDirty, child: _form(context));

  Widget _form(BuildContext context) {
    final theme = ShadTheme.of(context);

    if (defaultTargetPlatform != TargetPlatform.android) {
      return Text(
        'Push messages are only available on Android.',
        style: theme.textTheme.muted,
      );
    }

    final state = _service.state.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Step(
          number: 1,
          title: 'Firebase project',
          done: state.config != null,
          child: _editing ? _manualForm(state) : _projectStep(state),
        ),
        const SizedBox(height: 12),
        _Step(
          number: 2,
          title: 'Receive on this device',
          done: state.enabled && state.token != null,
          child: _deviceStep(state),
        ),
      ],
    );
  }

  Widget _projectStep(FcmClientState state) {
    final theme = ShadTheme.of(context);
    final config = state.config;

    if (config == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Import the google-services.json of your Firebase project. The '
            'app reads everything it needs from it.',
            style: theme.textTheme.muted,
          ),
          const SizedBox(height: 12),
          ShadButton(
            key: const Key('fcm-import'),
            enabled: !(state.busy),
            onPressed: state.busy ? null : _import,
            leading: const Icon(LucideIcons.fileUp, size: 16),
            child: const Text('Import google-services.json'),
          ),
          ShadButton.ghost(
            enabled: !(state.busy),
            onPressed: state.busy ? null : _startEditing,
            child: const Text('Enter the values by hand'),
          ),
          ..._formErrorAlert(),
          const SizedBox(height: 4),
          const _WhereIsTheFile(),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ValueRow(label: 'Project', value: config.projectId),
        _ValueRow(label: 'Sender ID', value: config.senderId),
        _ValueRow(label: 'App ID', value: config.appId),
        ..._formErrorAlert(),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ShadButton.outline(
                enabled: !(state.busy),
                onPressed: state.busy ? null : _import,
                leading: const Icon(LucideIcons.fileUp, size: 16),
                child: const Text('Replace file'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ShadButton.outline(
                enabled: !(state.busy),
                onPressed: state.busy ? null : _startEditing,
                leading: const Icon(LucideIcons.pencil, size: 16),
                child: const Text('Edit'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _manualForm(FcmClientState state) {
    final theme = ShadTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'From the Firebase console: Project settings → General, under the '
          'Android app ${FcmClientService.packageName}.',
          style: theme.textTheme.muted,
        ),
        const SizedBox(height: 12),
        _field('Project ID', _projectId, 'my-project', state.busy),
        const SizedBox(height: 12),
        _field('App ID', _appId, '1:123456789:android:abc123', state.busy),
        const SizedBox(height: 12),
        _field('API key', _apiKey, 'AIza…', state.busy),
        const SizedBox(height: 12),
        _field('Sender ID', _senderId, '123456789', state.busy),
        ..._formErrorAlert(),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ShadButton.outline(
                onPressed: state.busy
                    ? null
                    : () => setState(() {
                        _editing = false;
                        _formError = null;
                      }),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ShadButton(
                enabled: !(state.busy),
                onPressed: state.busy ? null : _saveTyped,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _deviceStep(FcmClientState state) {
    final theme = ShadTheme.of(context);
    final saved = state.config != null;
    final token = state.token;
    final status = !saved
        ? 'Set up the Firebase project first.'
        : state.busy
        ? 'One moment…'
        : state.enabled
        ? 'This device receives Coolify\'s messages.'
        : 'Off. Switching on asks for the notification permission.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Notifications', style: theme.textTheme.p),
                  const SizedBox(height: 2),
                  Text(status, style: theme.textTheme.muted),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ShadSwitch(
              key: const Key('fcm-enabled'),
              value: state.enabled,
              onChanged: !saved || state.busy
                  ? null
                  : (value) => value ? _service.enable() : _service.disable(),
            ),
          ],
        ),
        if (state.error != null) ...[
          const SizedBox(height: 12),
          ShadAlert.destructive(
            iconData: LucideIcons.circleAlert,
            title: const Text('Firebase'),
            description: Text(state.error!),
          ),
        ],
        if (state.enabled && token != null) ...[
          const SizedBox(height: 16),
          if (state.tokenChangedAt != null) ...[
            const ShadAlert.destructive(
              iconData: LucideIcons.refreshCw,
              title: Text('The token has changed'),
              description: Text(
                'Enter the new one in Coolify, the old one no longer works.',
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text('Device token', style: theme.textTheme.small),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.muted,
              borderRadius: theme.radius,
            ),
            child: SelectableText(
              token,
              key: const Key('fcm-token'),
              maxLines: 4,
              style: const TextStyle(
                fontFamily: CoolifyTokens.fontMono,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ShadButton(
            onPressed: () => _copy(token),
            leading: const Icon(LucideIcons.copy, size: 16),
            child: const Text('Copy token'),
          ),
          const SizedBox(height: 8),
          Text(
            'Paste it as the device token of the Firebase channel, save, then '
            'send a test message.',
            style: theme.textTheme.muted,
          ),
        ],
        if (state.enabled) ...[
          const SizedBox(height: 8),
          Text(
            'Switching off deletes the token. Switch the channel off in '
            'Coolify too, or it turns itself off after 3 failed attempts.',
            style: theme.textTheme.muted,
          ),
        ],
      ],
    );
  }

  List<Widget> _formErrorAlert() => [
    if (_formError != null) ...[
      const SizedBox(height: 12),
      ShadAlert.destructive(
        key: const Key('fcm-form-error'),
        iconData: LucideIcons.circleAlert,
        title: const Text('Not saved'),
        description: Text(_formError!),
      ),
    ],
  ];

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
    );
  }
}

/// A numbered card; the number turns into a check once the step is done.
class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.title,
    required this.done,
    required this.child,
  });

  final int number;
  final String title;
  final bool done;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final color = done
        ? const Color(0xFF22C55E)
        : theme.colorScheme.mutedForeground;
    return ShadCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: color),
                ),
                child: done
                    ? Icon(LucideIcons.check, size: 14, color: color)
                    : Text(
                        '$number',
                        style: theme.textTheme.small.copyWith(color: color),
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: theme.textTheme.large)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 84, child: Text(label, style: theme.textTheme.muted)),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.small.copyWith(
                fontFamily: CoolifyTokens.fontMono,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// How to get the file, folded away once it is known.
class _WhereIsTheFile extends StatelessWidget {
  const _WhereIsTheFile();

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    const steps = [
      'Open your project in the Firebase console.',
      'Add app → Android, package name ${FcmClientService.packageName}. '
          'No Flutter setup and no SDK steps are needed.',
      'Download google-services.json and import it here.',
      'If the API key is restricted to apps, allow this app\'s signing '
          'fingerprint (SHA-1).',
    ];
    return ShadAccordion<int>(
      children: [
        ShadAccordionItem(
          value: 0,
          title: const Text('Where do I get this file?'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, step) in steps.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '${index + 1}. $step',
                    style: theme.textTheme.muted,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
