import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/token_permissions.dart';
import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import '../../components/state_views.dart';
import '../../core/services/app_shell_service.dart';
import '../../components/coolify_scope.dart';
import 'notification_channel_ui.dart';
import '../../components/choice_field.dart';
import '../../components/draft_save.dart';
import '../../components/unsaved_changes.dart';
import '../../core/utils/draft.dart';
import '../../core/utils/draft_editor.dart';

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

/// Firebase has two halves: this device receives the messages, which is set
/// up in the settings of the app, and the Coolify server sends them, set up
/// here.
class _FcmChannelBody extends StatelessWidget {
  const _FcmChannelBody();

  Future<void> _openAppSettings(BuildContext context) async {
    if (!await UnsavedChanges.confirmLeave(context) || !context.mounted) return;
    AppShellService.instance.setActiveItem(AppSidebarItem.appSettings);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return NotificationChannelEditor(
      channel: NotificationChannel.fcm,
      above: [
        CoolPageTitle(
          title: NotificationChannel.fcm.label,
          summary:
              'What Coolify sends and where. Needs a Coolify version with '
              'Firebase support.',
        ),
        const SizedBox(height: 20),
        CoolCard(
          flush: true,
          child: CoolListRow(
            leading: const CoolNavTile(icon: LucideIcons.smartphone),
            title: 'This device',
            subtitle: 'Get the device token in the app settings.',
            trailing: Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: CoolifyTokens.of(context).fgFaint,
            ),
            showDivider: false,
            onTap: () => _openAppSettings(context),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// Edit form for one channel. Only fields that changed are sent, and a secret
/// the API never returns is sent only when something was typed.
class NotificationChannelEditor extends StatefulWidget {
  const NotificationChannelEditor({
    super.key,
    required this.channel,
    this.above = const [],
  });

  final NotificationChannel channel;

  /// What scrolls along above the form and is there before it has loaded.
  /// Without it the name of the channel is.
  final List<Widget> above;

  @override
  State<NotificationChannelEditor> createState() =>
      _NotificationChannelEditorState();
}

class _NotificationChannelEditorState extends State<NotificationChannelEditor> {
  bool _loading = true;
  String? _error;
  JsonMap _original = const {};
  final _draft = DraftEditor(const []);
  final Set<String> _revealed = {};

  ChannelForm get _form => channelForm(widget.channel);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyScope.of(context).client();
      await _fetch(api);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _fetch(CoolifyApi api) async {
    final settings = await api.getNotificationSettings(widget.channel);
    if (!mounted) return;
    setState(() => _original = settings);
    _draft.report(
      fields: [
        for (final toggle in [
          ..._masterToggles,
          ...eventToggles(widget.channel, settings),
        ])
          DraftField(toggle.key, DraftType.boolean, label: toggle.label),
        for (final field in _form.fields)
          DraftField(
            field.key,
            field.kind == NotificationFieldKind.number
                ? DraftType.integer
                : DraftType.text,
            // A value the API does not return can only be set: empty keeps it.
            blank: _isHidden(field) ? Blank.omit : Blank.toNull,
            label: field.label,
          ),
      ],
      {
        ...settings,
        for (final field in _form.fields)
          if (field.kind == NotificationFieldKind.secret)
            field.key: null
          else if (field.kind == NotificationFieldKind.choice)
            field.key: settings[field.key] ?? field.options.keys.first,
      },
    );
  }

  bool _isHidden(NotificationField field) =>
      field.kind == NotificationFieldKind.secret ||
      !_original.containsKey(field.key);

  List<NotificationToggle> get _masterToggles => [
    if (_original.containsKey(widget.channel.enabledKey))
      NotificationToggle(widget.channel.enabledKey, 'Enabled'),
    ..._form.toggles.where((toggle) => _original.containsKey(toggle.key)),
  ];

  Future<void> _save() => saveDraft(
    context,
    _draft,
    done: '${widget.channel.label} settings saved.',
    failed: 'Could not save ${widget.channel.label} settings',
    send: (api, body) async {
      await api.updateNotificationSettings(widget.channel, body);
      return true;
    },
    reload: _fetch,
  );

  @override
  Widget build(BuildContext context) =>
      DraftForm(draft: _draft, builder: _editor);

  Widget _editor(BuildContext context) {
    final above = widget.above;
    final alone = above.isEmpty;
    final Widget content;
    if (_loading) {
      if (alone) return LoadingStateView(title: widget.channel.label);
      content = const SizedBox(height: 160, child: LoadingStateView());
    } else if (_error case final error?) {
      final view = ErrorStateView(
        title: alone ? widget.channel.label : null,
        message: error,
        onRetry: _load,
      );
      if (alone) return view;
      content = SizedBox(height: 220, child: view);
    } else {
      content = _cards();
    }
    return Column(
      children: [
        Expanded(
          // Not a lazy list: what is above must not lose its state.
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (alone) ...[
                  CoolPageTitle(title: widget.channel.label),
                  const SizedBox(height: 20),
                ],
                ...above,
                const ReadOnlyNotice(),
                ReadOnlyFields(child: content),
              ],
            ),
          ),
        ),
        DraftSaveBar(draft: _draft, onSave: _save),
      ],
    );
  }

  Widget _cards() {
    final toggles = _masterToggles;
    final events = eventToggles(widget.channel, _original);
    Widget toggleCard(String title, List<NotificationToggle> toggles) =>
        CoolCard(
          title: title,
          wellPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(children: [for (final t in toggles) _toggleRow(t)]),
        );
    final cards = [
      if (toggles.isNotEmpty) toggleCard('General', toggles),
      if (_form.fields.isNotEmpty)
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
      if (events.isNotEmpty) toggleCard('Notification events', events),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, card) in cards.indexed) ...[
          if (i > 0) const SizedBox(height: 16),
          card,
        ],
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
            value: _draft.flag(toggle.key),
            onChanged: (value) => _draft[toggle.key] = value,
          ),
        ],
      ),
    );
  }

  Widget _fieldRow(NotificationField field) {
    if (field.kind == NotificationFieldKind.choice) {
      final value = _draft.text(field.key);
      return ChoiceField<String>(
        label: field.label,
        value: field.options.containsKey(value)
            ? value
            : field.options.keys.first,
        options: [
          for (final option in field.options.entries)
            (option.key, option.value),
        ],
        onChanged: (value) => _draft[field.key] = value,
      );
    }

    final secret = field.kind == NotificationFieldKind.secret;
    return ShadInputFormField(
      id: field.key,
      controller: _draft.controller(field.key),
      label: Text(field.label),
      placeholder: Text(
        _isHidden(field) ? 'Not shown by Coolify' : field.label,
      ),
      obscureText: secret && !_revealed.contains(field.key),
      keyboardType: field.kind == NotificationFieldKind.number
          ? TextInputType.number
          : TextInputType.text,
      autocorrect: false,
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
