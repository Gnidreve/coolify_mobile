import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import '../../design/cool_toc.dart';
import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/coolify_primary_button.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/private_key_picker.dart';
import '../../core/services/app_toast.dart';
import '../../core/services/coolify_client_service.dart';
import '../../components/state_views.dart';

class ServersPage extends StatefulWidget {
  const ServersPage({super.key});

  @override
  State<ServersPage> createState() => ServersPageState();
}

class ServersPageState extends State<ServersPage> {
  bool _loading = true;
  String? _error;
  List<Server> _servers = const [];
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Server> get _filtered {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _servers;
    return _servers.where((server) {
      final haystack = [
        server.name,
        server.description,
        server.ip,
      ].whereType<String>().join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyClientService.createClient();
      final servers = await api.servers.listServers() ?? const <Server>[];
      if (!mounted) return;
      setState(() => _servers = servers);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not load servers',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openServer(String uuid) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ServerEditorPage(uuid: uuid)),
    );
    if (changed == true) {
      _load();
    }
  }

  Future<void> _openCreate() async {
    final changed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const ServerEditorPage()));
    if (changed == true) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingStateView();
    if (_error != null) {
      return ErrorStateView(message: _error!, onRetry: _load);
    }

    final servers = _filtered;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CoolPageTitle(
          title: 'Servers',
          trailing: CoolifyPrimaryButton(
            label: 'New Server',
            onPressed: _openCreate,
          ),
        ),
        const SizedBox(height: 20),
        ShadInput(
          controller: _searchController,
          placeholder: const Text('Search servers'),
          leading: const Icon(LucideIcons.search, size: 18),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 16),
        if (servers.isEmpty)
          SizedBox(
            height: 200,
            child: EmptyStateView(
              label: _servers.isEmpty
                  ? 'No servers found.'
                  : 'No servers match your search.',
            ),
          )
        else
          ...servers.map(
            (server) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ServerCard(
                server: server,
                onTap: () => _openServer(server.uuid ?? ''),
              ),
            ),
          ),
      ],
    );
  }
}

class _ServerCard extends StatelessWidget {
  const _ServerCard({required this.server, required this.onTap});

  final Server server;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final description = server.description ?? '';

    return CoolBox(
      onTap: onTap,
      child: Row(
        children: [
          const CoolNavTile(icon: LucideIcons.server, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: CoolTitleBlock(
              title: server.displayName,
              subtitle: description,
            ),
          ),
          Icon(
            LucideIcons.chevronRight,
            size: 16,
            color: CoolifyTokens.of(context).fgFaint,
          ),
        ],
      ),
    );
  }
}

/// One server: its settings, opened from the list or from a push message.
class ServerEditorPage extends StatefulWidget {
  const ServerEditorPage({super.key, this.uuid});

  final String? uuid;

  bool get isEditing => uuid != null;

  @override
  State<ServerEditorPage> createState() => _ServerEditorPageState();
}

/// Choices the API takes for its enum fields, with labels.
const _proxyTypes = [
  ('traefik', 'Traefik'),
  ('caddy', 'Caddy'),
  ('none', 'None'),
];
const _serverRoles = [
  ('both', 'Deployments and builds'),
  ('deployment', 'Deployments only'),
  ('build', 'Builds only'),
];
const _compressionLevels = [
  ('25', '25 %'),
  ('50', '50 %'),
  ('75', '75 %'),
  ('100', '100 %'),
];

class _ServerEditorPageState extends State<ServerEditorPage> {
  /// Text fields by their key in `PATCH /servers/{uuid}`.
  static const _textKeys = [
    'name',
    'description',
    'ip',
    'port',
    'user',
    'connection_timeout',
    'wildcard_domain',
    'public_ipv4',
    'public_ipv6',
    'concurrent_builds',
    'dynamic_timeout',
    'deployment_queue_limit',
    'server_disk_usage_notification_threshold',
    'server_disk_usage_check_frequency',
    'server_disk_usage_notification_interval_hours',
    'server_timezone',
  ];

  /// Sent as numbers.
  static const _intKeys = {
    'port',
    'connection_timeout',
    'concurrent_builds',
    'dynamic_timeout',
    'deployment_queue_limit',
    'server_disk_usage_notification_threshold',
    'server_disk_usage_notification_interval_hours',
    'backup_compression_cpu_percentage',
  };

  /// Cleared with null rather than an empty string.
  static const _nullableKeys = {
    'description',
    'wildcard_domain',
    'public_ipv4',
    'public_ipv6',
  };

  /// What creating a server accepts; the rest is set once it exists.
  static const _createKeys = {
    'name',
    'description',
    'ip',
    'port',
    'user',
    'proxy_type',
    'server_role',
  };

  /// A change to these validates the connection again.
  static const _connectionKeys = {'ip', 'port', 'user'};

  final _controllers = {
    for (final key in _textKeys) key: TextEditingController(),
  };
  String _proxyType = 'traefik';
  String _serverRole = 'both';
  String _compression = '';
  bool _terminalEnabled = true;

  bool _loading = true;
  bool _saving = false;
  String? _error;
  Map<String, String> _initial = const {};

  /// The server names its key by numeric id; the key list maps it to a name.
  int? _initialKeyId;
  String? _initialKeyUuid;
  PrivateKey? _selectedKey;
  bool _loadingSelectedKey = false;
  String? _busyAction;

  Map<String, String> get _current => {
    for (final entry in _controllers.entries)
      entry.key: entry.value.text.trim(),
    'proxy_type': _proxyType,
    'server_role': _serverRole,
    'backup_compression_cpu_percentage': _compression,
    'is_terminal_enabled': '$_terminalEnabled',
  };

  bool get _keyChanged {
    final key = _selectedKey;
    if (key == null) return false;
    if (_initialKeyId != null) return key.id != _initialKeyId;
    return key.uuid != _initialKeyUuid;
  }

  Iterable<String> get _changedKeys {
    final current = _current;
    return current.keys.where((key) => current[key] != (_initial[key] ?? ''));
  }

  bool get _isDirty => _keyChanged || _changedKeys.isNotEmpty;

  @override
  void initState() {
    super.initState();
    for (final controller in _controllers.values) {
      controller.addListener(_onChanged);
    }
    _initial = {
      ..._current,
      // A new server starts empty but for these defaults.
      for (final key in _textKeys) key: '',
    };
    _controllers['port']!.text = '22';
    _controllers['user']!.text = 'root';
    _load();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    if (!widget.isEditing) {
      setState(() => _loading = false);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyClientService.createClient();
      final json = await api.getServerJson(widget.uuid!);
      final settings = json['settings'] is Map
          ? JsonMap.from(json['settings'] as Map)
          : <String, dynamic>{};

      String text(Object? value) => value == null ? '' : '$value';

      final values = <String, String>{
        for (final key in ['name', 'description', 'ip', 'port', 'user'])
          key: text(json[key]),
        for (final key in _textKeys.skip(5)) key: text(settings[key]),
      };
      // The API answers the proxy as `proxy.type` (e.g. TRAEFIK) and takes
      // it back as lowercase `proxy_type`.
      final proxy = json['proxy'];
      final proxyType = text(
        (proxy is Map ? proxy['type'] : null) ?? json['proxy_type'],
      ).toLowerCase();
      // `server_role` is new; older servers only say whether they build.
      final role = text(settings['server_role']).isNotEmpty
          ? text(settings['server_role'])
          : settings['is_build_server'] == true
          ? 'build'
          : 'both';

      for (final entry in values.entries) {
        _controllers[entry.key]!.text = entry.value;
      }
      _proxyType = proxyType;
      _serverRole = role;
      _compression = text(settings['backup_compression_cpu_percentage']);
      _terminalEnabled = settings['is_terminal_enabled'] != false;
      _initial = _current;

      _initialKeyId = json['private_key_id'] is int
          ? json['private_key_id'] as int
          : null;
      _initialKeyUuid = json['private_key_uuid'] as String?;
      if (_initialKeyId != null || _initialKeyUuid != null) {
        _loadSelectedKey();
      }
    } catch (error) {
      _error = apiErrorMessage(error);
      if (mounted) {
        AppToast.error(
          context,
          apiErrorMessage(error),
          title: 'Could not load server',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Finds the key in use in the key list, by id (or UUID if given).
  Future<void> _loadSelectedKey() async {
    setState(() => _loadingSelectedKey = true);
    try {
      final api = await CoolifyClientService.createClient();
      final keys = await api.privateKeys.listPrivateKeys() ?? const [];
      final key = keys
          .where(
            (key) => _initialKeyId != null
                ? key.id == _initialKeyId
                : key.uuid == _initialKeyUuid,
          )
          .firstOrNull;
      if (mounted && _selectedKey == null) {
        setState(() {
          _selectedKey = key;
          // The current key is the baseline, not a change.
          _initialKeyUuid = key?.uuid;
        });
      }
    } catch (_) {
      // The card says the key could not be found.
    } finally {
      if (mounted) setState(() => _loadingSelectedKey = false);
    }
  }

  Future<void> _pickKey() async {
    final key = await showPrivateKeyPicker(
      context,
      selectedUuid: _selectedKey?.uuid ?? _initialKeyUuid,
    );
    if (key == null || !mounted) return;
    setState(() {
      _selectedKey = key;
      _loadingSelectedKey = false;
    });
  }

  /// The body for the API: only what changed, typed as the API wants it.
  /// Returns null and shows a toast when a number does not parse.
  Map<String, Object?>? _body() {
    final current = _current;
    final keys = widget.isEditing
        ? _changedKeys.toList()
        : current.keys
              .where((key) => _createKeys.contains(key))
              .where((key) => current[key]!.isNotEmpty)
              .toList();
    final body = <String, Object?>{};
    for (final key in keys) {
      final value = current[key]!;
      if (_intKeys.contains(key)) {
        final number = int.tryParse(value);
        if (number == null) {
          AppToast.error(
            context,
            '${_label(key)} must be a whole number.',
            title: 'Validation failed',
          );
          return null;
        }
        body[key] = number;
      } else if (key == 'is_terminal_enabled') {
        body[key] = value == 'true';
      } else if (value.isEmpty && _nullableKeys.contains(key)) {
        body[key] = null;
      } else if (value.isEmpty) {
        // An empty name, timezone or cron expression is rejected.
        AppToast.error(
          context,
          '${_label(key)} must not be empty.',
          title: 'Validation failed',
        );
        return null;
      } else {
        body[key] = value;
      }
    }
    final key = _selectedKey;
    if (_keyChanged || (!widget.isEditing && key != null)) {
      body['private_key_uuid'] = key!.uuid;
    }
    if (!widget.isEditing ||
        body.keys.any(
          (key) => _connectionKeys.contains(key) || key == 'private_key_uuid',
        )) {
      body['instant_validate'] = true;
    }
    return body;
  }

  Future<void> _save() async {
    if (_saving || !_isDirty) return;
    if (!widget.isEditing && _selectedKey == null) {
      AppToast.error(
        context,
        'Select a private key.',
        title: 'Validation failed',
      );
      return;
    }
    final body = _body();
    if (body == null) return;

    setState(() => _saving = true);
    try {
      final api = await CoolifyClientService.createClient();
      if (widget.isEditing) {
        await api.servers.updateServerByUuid(
          widget.uuid!,
          requestFromMap(
            body,
            UpdateServerByUuidRequest.fromJson,
            (request) => request.toJson(),
          ),
        );
      } else {
        await api.servers.createServer(
          requestFromMap(
            body,
            CreateServerRequest.fromJson,
            (request) => request.toJson(),
          ),
        );
      }
      if (!mounted) return;
      AppToast.success(
        context,
        widget.isEditing ? 'Server updated.' : 'Server created.',
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Save failed');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _runAction(
    String label,
    Future<String?> Function(CoolifyApi api) action,
  ) async {
    if (_busyAction != null) return;
    setState(() => _busyAction = label);
    try {
      final api = await CoolifyClientService.createClient();
      final message = await action(api);
      if (!mounted) return;
      AppToast.success(context, message ?? 'Request sent.', title: label);
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: '$label failed');
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> _delete() async {
    final name = _controllers['name']!.text.trim();
    final confirmed = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: Text('Delete ${name.isEmpty ? 'this server' : name}?'),
        description: const Text(
          'The server is removed from Coolify. A server that still has '
          'resources is not deleted; remove them first.',
        ),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busyAction = 'Delete server');
    try {
      final api = await CoolifyClientService.createClient();
      final response = await api.servers.deleteServerByUuid(widget.uuid!);
      if (!mounted) return;
      AppToast.success(context, response?.message ?? 'Server deleted.');
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Delete failed');
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  static String _label(String key) => switch (key) {
    'name' => 'Name',
    'description' => 'Description',
    'ip' => 'IP address / domain',
    'port' => 'Port',
    'user' => 'User',
    'connection_timeout' => 'Connection timeout (seconds)',
    'wildcard_domain' => 'Wildcard domain',
    'public_ipv4' => 'Public IPv4',
    'public_ipv6' => 'Public IPv6',
    'concurrent_builds' => 'Concurrent builds',
    'dynamic_timeout' => 'Deployment timeout (seconds)',
    'deployment_queue_limit' => 'Deployment queue limit',
    'server_disk_usage_notification_threshold' =>
      'Disk usage notification threshold (%)',
    'server_disk_usage_check_frequency' => 'Disk usage check frequency',
    'server_disk_usage_notification_interval_hours' =>
      'Disk usage notification interval (hours)',
    'server_timezone' => 'Timezone',
    'backup_compression_cpu_percentage' => 'Backup compression CPU limit',
    _ => key,
  };

  Widget _field(
    String key, {
    TextInputType? keyboardType,
    int minLines = 1,
    int maxLines = 1,
    String? info,
    String? placeholder,
  }) {
    final label = _label(key);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ShadInputFormField(
        id: key,
        controller: _controllers[key],
        label: Text(label),
        placeholder: placeholder == null ? null : Text(placeholder),
        keyboardType: keyboardType,
        minLines: minLines,
        maxLines: maxLines,
        trailing: info == null
            ? null
            : _FieldInfoPopover(title: label, description: info),
      ),
    );
  }

  Widget _select(
    String label,
    String value,
    List<(String, String)> options,
    ValueChanged<String> onChanged, {
    String? info,
    String placeholder = 'Select',
  }) {
    String labelOf(String value) =>
        options.where((option) => option.$1 == value).firstOrNull?.$2 ?? value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: CoolFieldLabel(label)),
              if (info != null)
                _FieldInfoPopover(title: label, description: info),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: ShadSelect<String>(
              initialValue: value.isEmpty ? null : value,
              placeholder: Text(placeholder),
              onChanged: (value) {
                if (value != null) setState(() => onChanged(value));
              },
              options: [
                for (final (value, label) in options)
                  ShadOption(value: value, child: Text(label)),
              ],
              selectedOptionBuilder: (context, value) => Text(labelOf(value)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _switch(
    String label,
    bool value,
    ValueChanged<bool> onChanged, {
    String? info,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: CoolFieldLabel(label)),
          if (info != null) ...[
            _FieldInfoPopover(title: label, description: info),
            const SizedBox(width: 8),
          ],
          ShadSwitch(
            value: value,
            onChanged: (value) => setState(() => onChanged(value)),
          ),
        ],
      ),
    );
  }

  static const _fieldsPadding = EdgeInsets.fromLTRB(16, 16, 16, 4);

  Widget _fieldsCard(String title, List<Widget> fields) => CoolCard(
    title: title,
    wellPadding: _fieldsPadding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: fields,
    ),
  );

  /// The key in use and a button that opens the picker.
  Widget _privateKeyRow() {
    final t = CoolifyTokens.of(context);
    final key = _selectedKey;
    final hasKey =
        key != null || _initialKeyId != null || _initialKeyUuid != null;
    final Widget details;
    if (!hasKey) {
      details = Text(
        'No key selected',
        style: TextStyle(fontSize: 14, color: t.fgFaint),
      );
    } else if (key == null && _loadingSelectedKey) {
      details = const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CoolSkeleton(width: 120, height: 13),
          SizedBox(height: 6),
          CoolSkeleton(width: 180, height: 10),
        ],
      );
    } else {
      final name = (key?.name ?? '').isNotEmpty ? key!.name! : 'Unnamed key';
      details = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            key == null ? 'Key not found' : name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: t.fg,
            ),
          ),
          if (key?.fingerprint case final fingerprint?) ...[
            const SizedBox(height: 2),
            Text(
              fingerprint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: CoolifyTokens.fontMono,
                fontSize: 11,
                color: t.fgFaint,
              ),
            ),
          ],
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Row(
        children: [
          CoolNavTile(icon: LucideIcons.keyRound, active: hasKey),
          const SizedBox(width: 12),
          Expanded(child: details),
          const SizedBox(width: 12),
          ShadButton.outline(
            size: ShadButtonSize.sm,
            onPressed: _pickKey,
            child: Text(hasKey ? 'Change' : 'Select'),
          ),
        ],
      ),
    );
  }

  /// Server actions, as rows that run at once (delete asks first).
  Widget _actions() {
    Widget row(
      IconData icon,
      String label,
      String description,
      VoidCallback onTap, {
      bool destructive = false,
      bool last = false,
    }) {
      final busy = _busyAction == label;
      return CoolListRow(
        leading: Icon(
          icon,
          size: 16,
          color: destructive
              ? CoolifyTokens.of(context).error
              : CoolifyTokens.of(context).fgDim,
        ),
        title: label,
        subtitle: description,
        showDivider: !last,
        trailing: busy
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : null,
        onTap: _busyAction == null ? onTap : null,
      );
    }

    final uuid = widget.uuid!;
    return CoolCard(
      title: 'Actions',
      flush: true,
      child: Column(
        children: [
          row(
            LucideIcons.plugZap,
            'Validate connection',
            'Checks SSH access and Docker on the server.',
            () => _runAction(
              'Validate connection',
              (api) async =>
                  (await api.servers.validateServerByUuid(uuid))?.message,
            ),
          ),
          row(
            LucideIcons.brushCleaning,
            'Run Docker cleanup',
            'Removes unused images and build cache now.',
            () => _runAction(
              'Run Docker cleanup',
              (api) async =>
                  (await api.servers.runServerDockerCleanup(uuid))?.message,
            ),
          ),
          row(
            LucideIcons.rotateCcw,
            'Restart proxy',
            'Restarts the proxy container on the server.',
            () => _runAction(
              'Restart proxy',
              (api) async =>
                  (await api.servers.restartServerProxy(uuid))?.message,
            ),
          ),
          row(
            LucideIcons.trash2,
            'Delete server',
            'Removes the server from Coolify.',
            _delete,
            destructive: true,
            last: true,
          ),
        ],
      ),
    );
  }

  List<CoolTocSection> _sections() {
    final editing = widget.isEditing;
    return [
      CoolTocSection(
        title: 'General',
        child: _fieldsCard('General', [
          _field('name'),
          _field(
            'description',
            keyboardType: TextInputType.multiline,
            minLines: 2,
            maxLines: 6,
          ),
        ]),
      ),
      CoolTocSection(
        title: 'Connection',
        child: _fieldsCard('Connection', [
          _field('ip'),
          _field('port', keyboardType: TextInputType.number),
          _field('user'),
          if (editing)
            _field(
              'connection_timeout',
              keyboardType: TextInputType.number,
              info: 'SSH connection timeout in seconds (1 to 300).',
            ),
        ]),
      ),
      CoolTocSection(
        title: 'Private key',
        child: CoolCard(
          title: 'Private key',
          description: 'Coolify connects to the server with this key.',
          flush: true,
          child: _privateKeyRow(),
        ),
      ),
      CoolTocSection(
        title: 'Proxy',
        child: _fieldsCard('Proxy', [
          _select(
            'Proxy type',
            _proxyType,
            _proxyTypes,
            (value) => _proxyType = value,
            info: editing
                ? 'Changing it starts the new proxy on the server and needs '
                      'a token with the deploy permission.'
                : null,
          ),
        ]),
      ),
      if (editing)
        CoolTocSection(
          title: 'Domains & IPs',
          child: _fieldsCard('Domains & IPs', [
            _field(
              'wildcard_domain',
              keyboardType: TextInputType.url,
              placeholder: 'https://example.com',
              info:
                  'New applications on this server get a generated domain '
                  'under it.',
            ),
            _field(
              'public_ipv4',
              info:
                  'Public IPv4 address that DNS records of resources on this '
                  'server point to. Empty uses the server IP.',
            ),
            _field(
              'public_ipv6',
              info:
                  'Public IPv6 address that DNS records of resources on this '
                  'server point to. Empty uses the server IP.',
            ),
          ]),
        ),
      CoolTocSection(
        title: 'Builds',
        child: _fieldsCard('Builds', [
          _select(
            'Server role',
            _serverRole,
            _serverRoles,
            (value) => _serverRole = value,
            info:
                'Whether the server runs deployments, builds for other '
                'servers, or both. A server with resources cannot be set '
                'to builds only.',
          ),
          if (editing) ...[
            _field('concurrent_builds', keyboardType: TextInputType.number),
            _field('dynamic_timeout', keyboardType: TextInputType.number),
            _field(
              'deployment_queue_limit',
              keyboardType: TextInputType.number,
            ),
          ],
        ]),
      ),
      if (editing) ...[
        CoolTocSection(
          title: 'Disk usage',
          child: _fieldsCard('Disk usage', [
            _field(
              'server_disk_usage_notification_threshold',
              keyboardType: TextInputType.number,
              info:
                  'If the server disk usage exceeds this threshold, Coolify '
                  'sends a notification to the team members.',
            ),
            _field(
              'server_disk_usage_check_frequency',
              info:
                  'Cron expression for the disk usage check. You can use '
                  'every_minute, hourly, daily, weekly, monthly, yearly.',
            ),
            _field(
              'server_disk_usage_notification_interval_hours',
              keyboardType: TextInputType.number,
              info: 'How often the notification repeats (1 to 720 hours).',
            ),
          ]),
        ),
        CoolTocSection(
          title: 'Other',
          child: _fieldsCard('Other', [
            _field(
              'server_timezone',
              placeholder: 'UTC',
              info: 'A timezone such as Europe/Berlin.',
            ),
            _select(
              'Backup compression CPU limit',
              _compression,
              _compressionLevels,
              (value) => _compression = value,
              info: 'Share of the CPU that backup compression may use.',
            ),
            _switch(
              'Terminal access',
              _terminalEnabled,
              (value) => _terminalEnabled = value,
              info: 'Allows the terminal for this server in Coolify.',
            ),
          ]),
        ),
        CoolTocSection(title: 'Actions', child: _actions()),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: const AppSidebarDrawer(),
      appBar: AppPageHeader(
        crumbs: ['Servers', widget.isEditing ? 'Edit Server' : 'Add Server'],
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const LoadingStateView()
            : _error != null
            ? ErrorStateView(message: _error!, onRetry: _load)
            : Column(
                children: [
                  Expanded(child: CoolTocScrollView(sections: _sections())),
                  CoolSaveBar(
                    child: ShadButton(
                      enabled: _isDirty && !_saving,
                      onPressed: _isDirty && !_saving ? _save : null,
                      child: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Save'),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _FieldInfoPopover extends StatefulWidget {
  const _FieldInfoPopover({required this.title, required this.description});

  final String title;
  final String description;

  @override
  State<_FieldInfoPopover> createState() => _FieldInfoPopoverState();
}

class _FieldInfoPopoverState extends State<_FieldInfoPopover> {
  late final ShadPopoverController _controller = ShadPopoverController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return ShadPopover(
      controller: _controller,
      popover: (context) => SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: theme.textTheme.p.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              widget.description,
              style: theme.textTheme.muted.copyWith(height: 1.4),
            ),
          ],
        ),
      ),
      child: SizedBox.square(
        dimension: 24,
        child: OverflowBox(
          maxWidth: 28,
          maxHeight: 28,
          child: ShadIconButton.ghost(
            iconSize: 16,
            padding: const EdgeInsets.all(2),
            icon: const Icon(LucideIcons.info),
            onPressed: _controller.toggle,
          ),
        ),
      ),
    );
  }
}
