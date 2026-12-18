import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/resource_card.dart';
import '../../components/state_views.dart';
import '../../core/services/app_shell_service.dart';
import '../../core/services/app_toast.dart';
import '../../core/services/coolify_client_service.dart';
import 'notification_channel_ui.dart';

/// The notification channels of the team. Each opens its own page; nothing is
/// created or deleted, the channels always exist.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Notifications',
          style: theme.textTheme.h1Large.copyWith(
            fontSize: 30,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Choose where Coolify sends its messages.',
          style: theme.textTheme.muted,
        ),
        const SizedBox(height: 20),
        for (final channel in NotificationChannel.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ResourceCard(
              title: channel.label,
              leading: Icon(channel.icon, size: 24),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => NotificationChannelPage(channel: channel),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// One channel on its own page, with the save button of its form.
class NotificationChannelPage extends StatelessWidget {
  const NotificationChannelPage({super.key, required this.channel});

  final NotificationChannel channel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The sidebar opens on the notification channels.
      endDrawer: const AppSidebarDrawer(
        initialSection: AppSidebarItem.notifications,
      ),
      appBar: AppPageHeader(crumbs: ['Notifications', channel.label]),
      body: SafeArea(
        top: false,
        child: NotificationChannelEditor(channel: channel),
      ),
    );
  }
}

/// Edit form for one channel. Only fields that changed are sent, and a secret
/// the API never returns is sent only when something was typed.
class NotificationChannelEditor extends StatefulWidget {
  const NotificationChannelEditor({super.key, required this.channel});

  final NotificationChannel channel;

  @override
  State<NotificationChannelEditor> createState() =>
      _NotificationChannelEditorState();
}

class _NotificationChannelEditorState extends State<NotificationChannelEditor> {
  bool _loading = true;
  bool _saving = false;
  String? _error;
  JsonMap _original = const {};
  final JsonMap _changes = {};
  final Map<String, TextEditingController> _controllers = {};
  final Set<String> _revealed = {};

  ChannelForm get _form => channelForm(widget.channel);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyClientService.createClient();
      final settings = await api.getNotificationSettings(widget.channel);
      if (!mounted) return;
      for (final controller in _controllers.values) {
        controller.dispose();
      }
      _controllers.clear();
      _changes.clear();
      for (final field in _form.fields) {
        // Present keys are prefilled, hidden ones (secrets) start empty.
        final value = settings[field.key];
        _controllers[field.key] = TextEditingController(
          text: field.kind == NotificationFieldKind.secret || value == null
              ? ''
              : '$value',
        );
      }
      setState(() => _original = settings);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _flag(String key) {
    final value = _changes.containsKey(key) ? _changes[key] : _original[key];
    return value == true;
  }

  void _setFlag(String key, bool value) {
    setState(() {
      if (_original[key] == value) {
        _changes.remove(key);
      } else {
        _changes[key] = value;
      }
    });
  }

  /// Records what a text field now says compared to what the API returned.
  void _textChanged(NotificationField field, String text) {
    final trimmed = text.trim();
    final isNumber = field.kind == NotificationFieldKind.number;
    // A value the API does not return can only be set, an empty field keeps it.
    final writeOnly =
        field.kind == NotificationFieldKind.secret ||
        !_original.containsKey(field.key);

    Object? value;
    bool changed;
    if (writeOnly) {
      value = isNumber ? int.tryParse(trimmed) : trimmed;
      changed = trimmed.isNotEmpty && value != null;
    } else {
      value = trimmed.isEmpty
          ? null
          : isNumber
          ? int.tryParse(trimmed)
          : trimmed;
      // A number that does not parse is not sent.
      final invalid = isNumber && trimmed.isNotEmpty && value == null;
      changed = !invalid && value != _original[field.key];
    }

    setState(() {
      if (changed) {
        _changes[field.key] = value;
      } else {
        _changes.remove(field.key);
      }
    });
  }

  Future<void> _save() async {
    if (_changes.isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      final api = await CoolifyClientService.createClient();
      await api.updateNotificationSettings(widget.channel, Map.of(_changes));
      if (!mounted) return;
      AppToast.success(context, '${widget.channel.label} settings saved.');
      await _load();
    } catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not save ${widget.channel.label} settings',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingStateView();
    if (_error != null) {
      return ErrorStateView(message: _error!, onRetry: _load);
    }

    final theme = ShadTheme.of(context);
    final channel = widget.channel;
    final events = eventToggles(channel, _original);
    final masterToggles = <NotificationToggle>[
      if (_original.containsKey(channel.enabledKey))
        NotificationToggle(channel.enabledKey, 'Enabled'),
      ..._form.toggles.where((toggle) => _original.containsKey(toggle.key)),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        for (final toggle in masterToggles) _toggleRow(toggle),
        if (_form.fields.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Connection', style: theme.textTheme.h4),
          const SizedBox(height: 4),
          Text(
            'Coolify does not send secrets back. Leave a field empty to keep '
            'its current value.',
            style: theme.textTheme.muted,
          ),
          const SizedBox(height: 12),
          for (final field in _form.fields) ...[
            _fieldRow(field),
            const SizedBox(height: 12),
          ],
        ],
        if (events.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Notify me about', style: theme.textTheme.h4),
          const SizedBox(height: 8),
          for (final event in events) _toggleRow(event),
        ],
        const SizedBox(height: 20),
        ShadButton(
          onPressed: _changes.isEmpty || _saving ? null : _save,
          child: Text(_saving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }

  Widget _toggleRow(NotificationToggle toggle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(toggle.label)),
          ShadSwitch(
            value: _flag(toggle.key),
            onChanged: _saving ? null : (value) => _setFlag(toggle.key, value),
          ),
        ],
      ),
    );
  }

  Widget _fieldRow(NotificationField field) {
    final controller = _controllers[field.key]!;
    final hidden = !_original.containsKey(field.key);

    if (field.kind == NotificationFieldKind.encryption) {
      final current = _changes.containsKey(field.key)
          ? _changes[field.key]
          : _original[field.key];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(field.label),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ShadSelect<String>(
              initialValue: '$current' == 'null' ? 'none' : '$current',
              onChanged: _saving
                  ? null
                  : (value) {
                      if (value == null) return;
                      setState(() {
                        if (_original[field.key] == value) {
                          _changes.remove(field.key);
                        } else {
                          _changes[field.key] = value;
                        }
                      });
                    },
              options: const [
                ShadOption(value: 'none', child: Text('None')),
                ShadOption(value: 'starttls', child: Text('STARTTLS')),
                ShadOption(value: 'tls', child: Text('TLS')),
              ],
              selectedOptionBuilder: (context, value) => Text(switch (value) {
                'starttls' => 'STARTTLS',
                'tls' => 'TLS',
                _ => 'None',
              }),
            ),
          ),
        ],
      );
    }

    final secret = field.kind == NotificationFieldKind.secret;
    return ShadInputFormField(
      id: field.key,
      controller: controller,
      enabled: !_saving,
      label: Text(field.label),
      placeholder: Text(
        secret || hidden ? 'Not shown by Coolify' : field.label,
      ),
      obscureText: secret && !_revealed.contains(field.key),
      keyboardType: field.kind == NotificationFieldKind.number
          ? TextInputType.number
          : TextInputType.text,
      autocorrect: false,
      onChanged: (text) => _textChanged(field, text),
      trailing: secret
          ? ShadButton.ghost(
              size: ShadButtonSize.sm,
              onPressed: () => setState(() {
                if (!_revealed.remove(field.key)) _revealed.add(field.key);
              }),
              child: Icon(
                _revealed.contains(field.key)
                    ? LucideIcons.eyeOff
                    : LucideIcons.eye,
                size: 16,
              ),
            )
          : null,
    );
  }
}
