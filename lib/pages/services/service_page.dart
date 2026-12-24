import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/choice_field.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/coolify_scope.dart';
import '../../components/environment_variables.dart';
import '../../components/domain_conflict_dialog.dart';
import '../../components/domains_editor.dart';
import '../../components/draft_controllers.dart';
import '../../components/resource_action_menu_button.dart';
import '../../components/resource_danger_zone.dart';
import '../../components/runtime_logs.dart';
import '../../components/scheduled_tasks.dart';
import '../../components/state_views.dart';
import '../../components/storages.dart';
import '../../core/services/app_toast.dart';
import '../../core/utils/coolify_labels.dart';
import '../../core/utils/draft.dart';
import '../../design/coolify_widgets.dart';
import '../../components/unsaved_changes.dart';

/// A compose stack: its configuration, the logs of its containers, and
/// deploying, stopping and deleting it.
class ServicePage extends StatefulWidget {
  const ServicePage({
    super.key,
    required this.serviceUuid,
    required this.fallbackTitle,
    this.parentCrumbs = const [],
  });

  final String serviceUuid;
  final String fallbackTitle;
  final List<String> parentCrumbs;

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  static const _domainsPrefix = 'domains:';
  static const _tabs = ['Config', 'Logs'];

  /// Named and ordered as in Coolify.
  static const _sections = [
    'General',
    'Domains',
    'Environment Variables',
    'Persistent Storage',
    'Scheduled Tasks',
    'Danger Zone',
  ];

  String _tab = _tabs.first;
  String _section = _sections.first;

  ServiceDetails? _service;
  Draft? _draft;
  DraftControllers? _controllers;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controllers?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = await CoolifyScope.of(context).client();
      final service = await api.getServiceDetails(widget.serviceUuid);
      if (!mounted) return;
      _show(service);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// The containers come from the compose file, so the fields for their
  /// domains are only known once the service is loaded.
  void _show(ServiceDetails service) {
    _controllers?.dispose();
    final draft = Draft(
      [
        const DraftField('name', DraftType.text, blank: Blank.error),
        const DraftField('description', DraftType.text),
        const DraftField('connect_to_docker_network', DraftType.boolean),
        if (service.composeFile != null)
          const DraftField(
            'docker_compose_raw',
            DraftType.base64Text,
            label: 'Compose file',
          ),
        for (final container in service.applications)
          DraftField('$_domainsPrefix${container.name}', DraftType.text),
      ],
      initial: {
        'name': service.name,
        'description': service.raw['description'],
        'connect_to_docker_network': service.raw['connect_to_docker_network'],
        'docker_compose_raw': service.composeFile,
        for (final container in service.applications)
          '$_domainsPrefix${container.name}': container.domains,
      },
    );
    setState(() {
      _service = service;
      _draft = draft;
      _controllers = DraftControllers(draft);
    });
  }

  /// Only the status, so what was typed stays.
  Future<void> _refreshStatus() async {
    final api = await CoolifyScope.of(context).client();
    final service = await api.getServiceDetails(widget.serviceUuid);
    if (mounted) setState(() => _service = service);
  }

  Future<void> _save() async {
    final draft = _draft;
    if (_saving || draft == null) return;
    final changes = draft.changeSet();
    if (!changes.isValid) {
      AppToast.error(context, changes.message, title: 'Validation failed');
      return;
    }
    if (changes.isEmpty) {
      AppToast.info(context, 'Nothing to save.');
      return;
    }
    final urls = [
      for (final MapEntry(:key, :value) in changes.body.entries)
        if (key.startsWith(_domainsPrefix))
          // An empty URL removes the domains of the container.
          {'name': key.substring(_domainsPrefix.length), 'url': value ?? ''},
    ];
    final body = <String, dynamic>{
      for (final MapEntry(:key, :value) in changes.body.entries)
        if (!key.startsWith(_domainsPrefix)) key: value,
      if (urls.isNotEmpty) 'urls': urls,
    };

    setState(() => _saving = true);
    try {
      final api = await CoolifyScope.of(context).client();
      if (!mounted) return;
      final sent = await sendWithDomainCheck(context, body, (body) async {
        await api.services.updateServiceByUuid(
          widget.serviceUuid,
          requestFromMap(
            body,
            UpdateServiceByUuidRequest.fromJson,
            (request) => request.toJson(),
            explicitNulls: true,
          ),
        );
        return true;
      });
      if (!mounted || sent == null) return;
      AppToast.success(context, 'Service saved. Deploy or restart to apply.');
      final service = await api.getServiceDetails(widget.serviceUuid);
      if (mounted) _show(service);
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Save failed');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<String?> _run(CoolifyApi api, ResourceAction action) async {
    final uuid = widget.serviceUuid;
    return switch (action) {
      ResourceAction.start => (await api.services.startServiceByUuid(
        uuid,
      ))?.message,
      ResourceAction.restart => (await api.services.restartServiceByUuid(
        uuid,
      ))?.message,
      ResourceAction.stop => (await api.services.stopServiceByUuid(
        uuid,
      ))?.message,
    };
  }

  @override
  Widget build(BuildContext context) {
    final service = _service;
    return UnsavedChanges(
      isDirty: () => _draft?.isDirty ?? false,
      child: Scaffold(
        endDrawer: const AppSidebarDrawer(),
        appBar: AppPageHeader(
          actions: service == null
              ? null
              : [
                  ResourceActionMenuButton(
                    kind: 'service',
                    name: service.name,
                    status: service.status,
                    startLabel: 'Deploy',
                    run: _run,
                    onActionCompleted: _refreshStatus,
                  ),
                  const SizedBox(width: 8),
                ],
        ),
        body: SafeArea(
          top: false,
          child: _loading
              ? LoadingStateView(title: widget.fallbackTitle)
              : _error != null
              ? ErrorStateView(
                  title: widget.fallbackTitle,
                  message: _error!,
                  onRetry: _load,
                )
              : _content(service!, _draft!, _controllers!),
        ),
      ),
    );
  }

  Widget _content(
    ServiceDetails service,
    Draft draft,
    DraftControllers controllers,
  ) {
    final config = _tab == 'Config';
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(child: CoolPageTitle(title: service.name)),
                  if (service.status.isNotEmpty) CoolStatus.of(service.status),
                ],
              ),
              const SizedBox(height: 16),
              ShadTabs<String>(
                value: _tab,
                onChanged: (value) => setState(() => _tab = value),
                tabs: [
                  for (final tab in _tabs)
                    ShadTab(
                      value: tab,
                      content: const SizedBox.shrink(),
                      child: CoolTabLabel(tab),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (config) ...[
                SizedBox(
                  width: double.infinity,
                  child: ShadSelect<String>(
                    key: const Key('service-section'),
                    initialValue: _section,
                    onChanged: (value) {
                      if (value != null) setState(() => _section = value);
                    },
                    options: [
                      for (final section in _sections)
                        ShadOption(value: section, child: Text(section)),
                    ],
                    selectedOptionBuilder: (context, value) => Text(value),
                  ),
                ),
                const SizedBox(height: 16),
                ..._sectionOf(service, draft, controllers),
              ] else
                RuntimeLogsSection(
                  owner: _owner,
                  containers: {
                    for (final c in _containersOf(service)) c.name: c.status,
                  },
                ),
            ],
          ),
        ),
        // One form in two sections; the others save on their own.
        if (config && (_section == 'General' || _section == 'Domains'))
          CoolSaveBar(
            child: ShadButton(
              enabled: !_saving,
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save'),
            ),
          ),
      ],
    );
  }

  ResourceOwner get _owner =>
      (kind: OwnerKind.service, uuid: widget.serviceUuid);

  static List<ServiceContainer> _containersOf(ServiceDetails service) => [
    ...service.applications,
    ...service.databases,
  ];

  List<Widget> _sectionOf(
    ServiceDetails service,
    Draft draft,
    DraftControllers controllers,
  ) {
    final containers = _containersOf(service);
    return switch (_section) {
      'Domains' => [_domains(service, draft)],
      'Environment Variables' => [EnvironmentVariablesSection(owner: _owner)],
      'Persistent Storage' => [
        StoragesSection(
          owner: _owner,
          fromCompose: true,
          containers: {for (final c in containers) c.uuid: c.name},
        ),
      ],
      'Scheduled Tasks' => [
        ScheduledTasksSection(
          owner: _owner,
          containers: [for (final c in containers) c.name],
          parentCrumbs: [...widget.parentCrumbs, service.name],
        ),
      ],
      'Danger Zone' => [
        ResourceDangerZone(
          kind: 'service',
          name: service.name,
          delete: (api, options) async =>
              (await api.services.deleteServiceByUuid(
                widget.serviceUuid,
                deleteVolumes: options.volumes,
                deleteConnectedNetworks: options.networks,
                deleteConfigurations: options.configurations,
                dockerCleanup: options.dockerCleanup,
                deleteBackups: options.backups,
              ))?.message,
          onDeleted: () => Navigator.of(context).pop(true),
        ),
      ],
      _ => _general(service, draft, controllers),
    };
  }

  List<Widget> _general(
    ServiceDetails service,
    Draft draft,
    DraftControllers controllers,
  ) => [
    CoolCard(
      title: 'Service details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShadInputFormField(
            id: 'name',
            controller: controllers['name'],
            label: const Text('Service name'),
          ),
          const SizedBox(height: 12),
          ShadInputFormField(
            id: 'description',
            controller: controllers['description'],
            label: const Text('Description'),
          ),
          const SizedBox(height: 12),
          ChoiceField<bool>(
            label: labelFor('connect_to_docker_network'),
            value: draft.flag('connect_to_docker_network'),
            options: coolifyChoices['connect_to_docker_network']!,
            onChanged: (value) =>
                setState(() => draft['connect_to_docker_network'] = value),
          ),
        ],
      ),
    ),
    const SizedBox(height: 16),
    CoolCard(
      title: 'Compose resources',
      description: 'Read from the compose file.',
      child: _spaced([
        for (final container in _containersOf(service))
          _containerTitle(container),
      ], empty: 'No containers.'),
    ),
    const SizedBox(height: 16),
    CoolCard(
      title: 'Compose file',
      child: service.composeFile == null
          ? const Text(
              'Hidden: the API token has no read:sensitive permission.',
            )
          : ShadInputFormField(
              id: 'docker_compose_raw',
              controller: controllers['docker_compose_raw'],
              keyboardType: TextInputType.multiline,
              minLines: 8,
              maxLines: 20,
            ),
    ),
  ];

  Widget _domains(ServiceDetails service, Draft draft) => CoolCard(
    title: 'Domains',
    child: _spaced([
      for (final container in service.applications)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _containerTitle(container),
            const SizedBox(height: 12),
            DomainsField(
              value: draft.text('$_domainsPrefix${container.name}'),
              dirty: draft.isChanged('$_domainsPrefix${container.name}'),
              emptyHint: 'Make this container available from a URL',
              onChanged: (value) => setState(
                () => draft['$_domainsPrefix${container.name}'] = value,
              ),
            ),
          ],
        ),
    ], empty: 'No container of this service can have a domain.'),
  );

  Widget _spaced(List<Widget> rows, {required String empty}) => rows.isEmpty
      ? Text(empty)
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, row) in rows.indexed) ...[
              if (i > 0) const SizedBox(height: 20),
              row,
            ],
          ],
        );

  Widget _containerTitle(ServiceContainer container) => Row(
    children: [
      Expanded(
        child: CoolTitleBlock(title: container.name, subtitle: container.image),
      ),
      if (container.status.isNotEmpty) ...[
        const SizedBox(width: 8),
        CoolStatus.of(container.status),
      ],
    ],
  );
}
