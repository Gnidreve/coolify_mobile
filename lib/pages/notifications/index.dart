import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import '../../components/state_views.dart';
import '../../core/services/app_shell_service.dart';
import '../../core/services/app_toast.dart';
import '../../components/coolify_scope.dart';
import '../../core/services/fcm_client_service.dart';
import 'fcm_device_section.dart';
import 'notification_channel_ui.dart';
import '../../components/unsaved_changes.dart';

/// The notification channels of the team. Each opens its own page; nothing is
/// created or deleted, the channels always exist.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final channels = NotificationChannel.values;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CoolPageTitle(
          title: 'Notifications',
          summary: 'Choose where Coolify sends its messages.',
        ),
        const SizedBox(height: 20),
        CoolCard(
          title: 'Channels',
          flush: true,
          child: Column(
            children: [
              for (final (index, channel) in channels.indexed)
                CoolListRow(
                  leading: CoolNavTile(icon: channel.icon),
                  title: channel.label,
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    size: 16,
                    color: CoolifyTokens.of(context).fgFaint,
                  ),
                  showDivider: index < channels.length - 1,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => NotificationChannelPage(channel: channel),
                    ),
                  ),
                ),
            ],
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
      appBar: const AppPageHeader(),
      body: SafeArea(
        top: false,
        child: channel == NotificationChannel.fcm
            ? const _FcmChannelBody()
            : NotificationChannelEditor(channel: channel),
      ),
    );
  }
}

/// Firebase has two halves: this device receives the messages, the Coolify
/// server sends them. They are configured separately, the device first, since
/// its token goes into the server settings.
class _FcmChannelBody extends StatelessWidget {
  const _FcmChannelBody();

  @override
  Widget build(BuildContext context) {
    // A plain column, so the server form below loads at once and keeps its
    // state, a lazy list would only build it once scrolled to.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CoolPageTitle(title: NotificationChannel.fcm.label),
          const SizedBox(height: 24),
          const CoolPageTitle.section(
            title: 'This device',
            summary:
                'Receive Coolify\'s messages here. Set this up first, the '
                'token below goes into the server settings.',
          ),
          const SizedBox(height: 16),
          FcmDeviceSection(service: FcmClientService.instance),
          const SizedBox(height: 28),
          const CoolPageTitle.section(
            title: 'Coolify server',
            summary:
                'What the server sends and where. Needs a Coolify version '
                'with Firebase support.',
          ),
          const NotificationChannelEditor(
            channel: NotificationChannel.fcm,
            embedded: true,
          ),
        ],
      ),
    );
  }
}

/// Edit form for one channel. Only fields that changed are sent, and a secret
/// the API never returns is sent only when something was typed.
class NotificationChannelEditor extends StatefulWidget {
  const NotificationChannelEditor({
    super.key,
    required this.channel,
    this.embedded = false,
  });

  final NotificationChannel channel;

  /// Inside another scroll view: no scrolling of its own.
  final bool embedded;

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
      final api = await CoolifyScope.of(context).client();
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
      final api = await CoolifyScope.of(context).client();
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
  Widget build(BuildContext context) => UnsavedChanges(
    isDirty: () => _changes.isNotEmpty,
    child: _editor(context),
  );

  Widget _editor(BuildContext context) {
    if (_loading) {
      return widget.embedded
          ? const SizedBox(height: 160, child: LoadingStateView())
          : LoadingStateView(title: widget.channel.label);
    }
    if (_error != null) {
      final view = ErrorStateView(
        title: widget.embedded ? null : widget.channel.label,
        message: _error!,
        onRetry: _load,
      );
      return widget.embedded ? SizedBox(height: 220, child: view) : view;
    }

    final channel = widget.channel;
    final events = eventToggles(channel, _original);
    final masterToggles = <NotificationToggle>[
      if (_original.containsKey(channel.enabledKey))
        NotificationToggle(channel.enabledKey, 'Enabled'),
      ..._form.toggles.where((toggle) => _original.containsKey(toggle.key)),
    ];

    final save = ShadButton(
      enabled: !(_changes.isEmpty || _saving),
      onPressed: _changes.isEmpty || _saving ? null : _save,
      child: Text(_saving ? 'Saving...' : 'Save'),
    );

    final list = ListView(
      shrinkWrap: widget.embedded,
      physics: widget.embedded ? const NeverScrollableScrollPhysics() : null,
      padding: widget.embedded
          ? const EdgeInsets.only(top: 8)
          : const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        if (!widget.embedded) ...[
          CoolPageTitle(title: channel.label),
          const SizedBox(height: 20),
        ],
        if (masterToggles.isNotEmpty) ...[
          CoolCard(
            title: 'General',
            wellPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            child: Column(
              children: [for (final t in masterToggles) _toggleRow(t)],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (_form.fields.isNotEmpty) ...[
          CoolCard(
            title: 'Connection',
            description:
                'Coolify does not send secrets back. Leave a field empty to '
                'keep its current value.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, field) in _form.fields.indexed) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _fieldRow(field),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (events.isNotEmpty) ...[
          CoolCard(
            title: 'Notification events',
            wellPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            child: Column(
              children: [for (final event in events) _toggleRow(event)],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (widget.embedded)
          Align(alignment: Alignment.centerRight, child: save),
      ],
    );
    if (widget.embedded) return list;

    // On its own page the button stays in reach at the bottom.
    final t = CoolifyTokens.of(context);
    return Column(
      children: [
        Expanded(child: list),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: t.canvas,
            border: Border(top: BorderSide(color: t.chromeBorder)),
          ),
          child: Align(alignment: Alignment.centerRight, child: save),
        ),
      ],
    );
  }

  Widget _toggleRow(NotificationToggle toggle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: CoolFieldLabel(toggle.label)),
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

    if (field.kind == NotificationFieldKind.choice) {
      final first = field.options.keys.first;
      final current = _changes.containsKey(field.key)
          ? _changes[field.key]
          : _original[field.key];
      final value = field.options.containsKey('$current') ? '$current' : first;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CoolFieldLabel(field.label),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ShadSelect<String>(
              initialValue: value,
              onChanged: _saving
                  ? null
                  : (selected) {
                      if (selected == null) return;
                      setState(() {
                        final original = _original[field.key];
                        final unchanged = original == null
                            ? selected == first
                            : original == selected;
                        if (unchanged) {
                          _changes.remove(field.key);
                        } else {
                          _changes[field.key] = selected;
                        }
                      });
                    },
              options: [
                for (final option in field.options.entries)
                  ShadOption(value: option.key, child: Text(option.value)),
              ],
              selectedOptionBuilder: (context, selected) =>
                  Text(field.options[selected] ?? selected),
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
