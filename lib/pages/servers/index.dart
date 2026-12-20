import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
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

class _ServerEditorPageState extends State<ServerEditorPage> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _ipController = TextEditingController();
  final _portController = TextEditingController();
  final _userController = TextEditingController();
  final _privateKeyUuidController = TextEditingController();
  final _proxyTypeController = TextEditingController();
  final _concurrentBuildsController = TextEditingController();
  final _dynamicTimeoutController = TextEditingController();
  final _deploymentQueueLimitController = TextEditingController();
  final _diskThresholdController = TextEditingController();
  final _diskCheckFrequencyController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _isBuildServer = false;
  String? _error;
  Map<String, dynamic> _initial = const {};

  /// The key in use, for its name and fingerprint. The server only names
  /// its UUID, so it is fetched on its own.
  PrivateKey? _selectedKey;
  bool _loadingSelectedKey = false;

  bool get _isDirty =>
      _nameController.text.trim() != (_initial['name'] ?? '') ||
      _descriptionController.text.trim() != (_initial['description'] ?? '') ||
      _ipController.text.trim() != (_initial['ip'] ?? '') ||
      _portController.text.trim() != (_initial['port'] ?? '') ||
      _userController.text.trim() != (_initial['user'] ?? '') ||
      _privateKeyUuidController.text.trim() !=
          (_initial['private_key_uuid'] ?? '') ||
      _proxyTypeController.text.trim() != (_initial['proxy_type'] ?? '') ||
      _concurrentBuildsController.text.trim() !=
          (_initial['concurrent_builds'] ?? '') ||
      _dynamicTimeoutController.text.trim() !=
          (_initial['dynamic_timeout'] ?? '') ||
      _deploymentQueueLimitController.text.trim() !=
          (_initial['deployment_queue_limit'] ?? '') ||
      _diskThresholdController.text.trim() !=
          (_initial['server_disk_usage_notification_threshold'] ?? '') ||
      _diskCheckFrequencyController.text.trim() !=
          (_initial['server_disk_usage_check_frequency'] ?? '') ||
      _isBuildServer != (_initial['is_build_server'] ?? false);

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _nameController,
      _descriptionController,
      _ipController,
      _portController,
      _userController,
      _privateKeyUuidController,
      _proxyTypeController,
      _concurrentBuildsController,
      _dynamicTimeoutController,
      _deploymentQueueLimitController,
      _diskThresholdController,
      _diskCheckFrequencyController,
    ]) {
      controller.addListener(_onChanged);
    }
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _ipController.dispose();
    _portController.dispose();
    _userController.dispose();
    _privateKeyUuidController.dispose();
    _proxyTypeController.dispose();
    _concurrentBuildsController.dispose();
    _dynamicTimeoutController.dispose();
    _deploymentQueueLimitController.dispose();
    _diskThresholdController.dispose();
    _diskCheckFrequencyController.dispose();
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

      String text(Object? value, [String fallback = '']) =>
          value == null ? fallback : '$value';

      final name = text(json['name']);
      final description = text(json['description']);
      final ip = text(json['ip']);
      final port = text(json['port'], '22');
      final user = text(json['user']);
      final privateKeyUuid = text(json['private_key_uuid']);
      // The API answers the proxy as `proxy.type` (e.g. TRAEFIK) and takes
      // it back as lowercase `proxy_type`.
      final proxy = json['proxy'];
      final proxyType = text(
        (proxy is Map ? proxy['type'] : null) ?? json['proxy_type'],
      ).toLowerCase();
      final concurrentBuilds = text(settings['concurrent_builds'], '1');
      final dynamicTimeout = text(settings['dynamic_timeout'], '30');
      final queueLimit = text(settings['deployment_queue_limit'], '1');
      final diskThreshold = text(
        settings['server_disk_usage_notification_threshold'] ??
            settings['docker_cleanup_threshold'],
        '80',
      );
      final diskFrequency = text(
        settings['server_disk_usage_check_frequency'] ??
            settings['docker_cleanup_frequency'],
      );
      final isBuildServer = settings['is_build_server'] == true;

      _initial = {
        'name': name,
        'description': description,
        'ip': ip,
        'port': port,
        'user': user,
        'private_key_uuid': privateKeyUuid,
        'proxy_type': proxyType,
        'concurrent_builds': concurrentBuilds,
        'dynamic_timeout': dynamicTimeout,
        'deployment_queue_limit': queueLimit,
        'server_disk_usage_notification_threshold': diskThreshold,
        'server_disk_usage_check_frequency': diskFrequency,
        'is_build_server': isBuildServer,
      };
      _nameController.text = name;
      _descriptionController.text = description;
      _ipController.text = ip;
      _portController.text = port;
      _userController.text = user;
      _privateKeyUuidController.text = privateKeyUuid;
      _proxyTypeController.text = proxyType;
      _concurrentBuildsController.text = concurrentBuilds;
      _dynamicTimeoutController.text = dynamicTimeout;
      _deploymentQueueLimitController.text = queueLimit;
      _diskThresholdController.text = diskThreshold;
      _diskCheckFrequencyController.text = diskFrequency;
      _isBuildServer = isBuildServer;
      if (privateKeyUuid.isNotEmpty) _loadSelectedKey(privateKeyUuid);
    } catch (error) {
      _error = apiErrorMessage(error);
      if (mounted) {
        AppToast.error(
          context,
          apiErrorMessage(error),
          title: widget.isEditing
              ? 'Could not load server'
              : 'Could not open form',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  int _parseInt(TextEditingController controller, {required int fallback}) {
    return int.tryParse(controller.text.trim()) ?? fallback;
  }

  Future<void> _save() async {
    if (_saving || !_isDirty) return;

    final name = _nameController.text.trim();
    final ip = _ipController.text.trim();
    final user = _userController.text.trim();

    if (name.isEmpty || ip.isEmpty || user.isEmpty) {
      AppToast.error(
        context,
        'Name, IP and user are required.',
        title: 'Validation failed',
      );
      return;
    }

    final body = {
      'name': name,
      'description': _descriptionController.text.trim(),
      'ip': ip,
      'port': _parseInt(_portController, fallback: 22),
      'user': user,
      'private_key_uuid': _privateKeyUuidController.text.trim(),
      'is_build_server': _isBuildServer,
      'instant_validate': true,
      'proxy_type': _proxyTypeController.text.trim(),
      'concurrent_builds': _parseInt(_concurrentBuildsController, fallback: 1),
      'dynamic_timeout': _parseInt(_dynamicTimeoutController, fallback: 30),
      'deployment_queue_limit': _parseInt(
        _deploymentQueueLimitController,
        fallback: 1,
      ),
      'server_disk_usage_notification_threshold': _parseInt(
        _diskThresholdController,
        fallback: 80,
      ),
      'server_disk_usage_check_frequency': _diskCheckFrequencyController.text
          .trim(),
    };

    // Only a change is sent: an empty value is rejected, and a changed one
    // starts the new proxy on the server.
    if (body['proxy_type'] == '' ||
        body['proxy_type'] == (_initial['proxy_type'] ?? '')) {
      body.remove('proxy_type');
    }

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
        // Creating only accepts the connection fields; the tuning values
        // below can be set once the server exists.
        const createFields = {
          'name',
          'description',
          'ip',
          'port',
          'user',
          'private_key_uuid',
          'is_build_server',
          'instant_validate',
          'proxy_type',
        };
        await api.servers.createServer(
          requestFromMap(
            {
              for (final entry in body.entries)
                if (createFields.contains(entry.key)) entry.key: entry.value,
            },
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

  Widget _field(
    String id,
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    bool enabled = true,
    int minLines = 1,
    int maxLines = 1,
    String? infoDescription,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ShadInputFormField(
        id: id,
        controller: controller,
        label: Text(label),
        keyboardType: keyboardType,
        enabled: enabled,
        minLines: minLines,
        maxLines: maxLines,
        trailing: infoDescription == null
            ? null
            : _FieldInfoPopover(title: label, description: infoDescription),
      ),
    );
  }

  Future<void> _loadSelectedKey(String uuid) async {
    setState(() => _loadingSelectedKey = true);
    try {
      final api = await CoolifyClientService.createClient();
      final key = await api.privateKeys.getPrivateKeyByUuid(uuid);
      if (mounted && _privateKeyUuidController.text.trim() == uuid) {
        setState(() => _selectedKey = key);
      }
    } catch (_) {
      // The card falls back to the UUID.
    } finally {
      if (mounted) setState(() => _loadingSelectedKey = false);
    }
  }

  Future<void> _pickKey() async {
    final key = await showPrivateKeyPicker(
      context,
      selectedUuid: _privateKeyUuidController.text.trim(),
    );
    if (key == null || !mounted) return;
    setState(() {
      _selectedKey = key;
      _loadingSelectedKey = false;
      _privateKeyUuidController.text = key.uuid ?? '';
    });
  }

  Widget _generalFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field('name', 'Name', _nameController),
        _field(
          'description',
          'Description',
          _descriptionController,
          keyboardType: TextInputType.multiline,
          minLines: 3,
          maxLines: 6,
        ),
        _field('ip', 'IP', _ipController),
        _field(
          'port',
          'Port',
          _portController,
          keyboardType: TextInputType.number,
        ),
        _field('user', 'User', _userController),
      ],
    );
  }

  Widget _advancedFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(
          'concurrent_builds',
          'Concurrent Builds',
          _concurrentBuildsController,
          keyboardType: TextInputType.number,
        ),
        _field(
          'dynamic_timeout',
          'Dynamic Timeout',
          _dynamicTimeoutController,
          keyboardType: TextInputType.number,
        ),
        _field(
          'deployment_queue_limit',
          'Deployment Queue Limit',
          _deploymentQueueLimitController,
          keyboardType: TextInputType.number,
        ),
        _field(
          'server_disk_usage_notification_threshold',
          'Server disk usage notification threshold (%)',
          _diskThresholdController,
          keyboardType: TextInputType.number,
          infoDescription:
              'If the server disk usage exceeds this threshold, Coolify will send a notification to the team members.',
        ),
        _field(
          'server_disk_usage_check_frequency',
          'Disk usage check frequency',
          _diskCheckFrequencyController,
          infoDescription:
              'Cron expression for disk usage check frequency.\nYou can use every_minute, hourly, daily, weekly, monthly, yearly.\n\nDefault is every night at 11:00 PM.',
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              const Expanded(child: CoolFieldLabel('Build server')),
              ShadSwitch(
                value: _isBuildServer,
                onChanged: (value) => setState(() => _isBuildServer = value),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The key in use and a button that opens the picker.
  Widget _privateKeyRow() {
    final t = CoolifyTokens.of(context);
    final uuid = _privateKeyUuidController.text.trim();
    final key = _selectedKey;
    final Widget details;
    if (uuid.isEmpty) {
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
          const SizedBox(height: 2),
          Text(
            key?.fingerprint ?? uuid,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: CoolifyTokens.fontMono,
              fontSize: 11,
              color: t.fgFaint,
            ),
          ),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Row(
        children: [
          CoolNavTile(icon: LucideIcons.keyRound, active: uuid.isNotEmpty),
          const SizedBox(width: 12),
          Expanded(child: details),
          const SizedBox(width: 12),
          ShadButton.outline(
            size: ShadButtonSize.sm,
            onPressed: _pickKey,
            child: Text(uuid.isEmpty ? 'Select' : 'Change'),
          ),
        ],
      ),
    );
  }

  static const _fieldsPadding = EdgeInsets.fromLTRB(16, 16, 16, 4);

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
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        CoolCard(
                          title: 'General',
                          wellPadding: _fieldsPadding,
                          child: _generalFields(),
                        ),
                        const SizedBox(height: 16),
                        CoolCard(
                          title: 'Private key',
                          description:
                              'Coolify connects to the server with this key.',
                          flush: true,
                          child: _privateKeyRow(),
                        ),
                        const SizedBox(height: 16),
                        CoolCard(
                          title: 'Proxy',
                          wellPadding: _fieldsPadding,
                          child: _field(
                            'proxy_type',
                            'Proxy Type',
                            _proxyTypeController,
                          ),
                        ),
                        const SizedBox(height: 16),
                        CoolCard(
                          title: 'Advanced',
                          wellPadding: _fieldsPadding,
                          child: _advancedFields(),
                        ),
                      ],
                    ),
                  ),
                  CoolSaveBar(
                    child: ShadButton(
                      enabled: !(!_isDirty || _saving),
                      onPressed: (!_isDirty || _saving) ? null : _save,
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
