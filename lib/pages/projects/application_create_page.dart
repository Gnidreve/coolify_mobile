import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/domains_editor.dart';
import '../../core/services/app_toast.dart';
import '../../core/services/coolify_client_service.dart';
import '../../design/coolify_widgets.dart';
import 'resource_create_selection.dart';
import 'resource_placement_card.dart';

enum ApplicationCreateType {
  publicGit,
  privateDeployKey,
  privateGithubApp,
  privateGiteaApp,
  dockerfile,
  dockerCompose,
  dockerImage;

  /// Name as in the Coolify web UI's "Add Resource" page.
  String get title => switch (this) {
    ApplicationCreateType.publicGit => 'Public Git Repository',
    ApplicationCreateType.privateDeployKey =>
      'Private Git Repository (with Deploy Key)',
    ApplicationCreateType.privateGithubApp =>
      'Git Repository (with GitHub App)',
    ApplicationCreateType.privateGiteaApp =>
      'Git Repository (with Gitea / Forgejo App)',
    ApplicationCreateType.dockerfile => 'Dockerfile',
    ApplicationCreateType.dockerCompose => 'Docker Compose',
    ApplicationCreateType.dockerImage => 'Docker Image',
  };

  /// Kind of source shown under the title.
  String get sourceLabel => switch (this) {
    ApplicationCreateType.publicGit ||
    ApplicationCreateType.privateDeployKey ||
    ApplicationCreateType.privateGithubApp ||
    ApplicationCreateType.privateGiteaApp => 'Git source',
    ApplicationCreateType.dockerfile ||
    ApplicationCreateType.dockerCompose ||
    ApplicationCreateType.dockerImage => 'Docker source',
  };

  /// Documentation page of this resource type; null until a link is set.
  String? get docsUrl => switch (this) {
    ApplicationCreateType.privateDeployKey =>
      'https://coolify.io/docs/applications/sources/deploy-keys',
    _ => null,
  };
}

enum _ApplicationCreateSection { general, source, advanced }

enum _ApplicationFieldType { text, multiline, integer, boolean, select }

class _ApplicationFieldDefinition {
  const _ApplicationFieldDefinition(this.key, this.type);

  final String key;
  final _ApplicationFieldType type;
}

class ApplicationCreatePage extends StatefulWidget {
  const ApplicationCreatePage({
    super.key,
    required this.type,
    required this.projectUuid,
    required this.projectName,
    required this.environment,
    required this.placement,
    this.source = const ApplicationSource(),
  });

  final ApplicationCreateType type;
  final String projectUuid;
  final String projectName;
  final Environment environment;

  /// Server and destination from the create wizard; not editable here.
  final ResourcePlacement placement;

  /// GitHub App and repository, deploy key or Gitea app from the wizard.
  final ApplicationSource source;

  @override
  State<ApplicationCreatePage> createState() => _ApplicationCreatePageState();
}

class _ApplicationCreatePageState extends State<ApplicationCreatePage> {
  static const _generalFields = <_ApplicationFieldDefinition>[
    _ApplicationFieldDefinition('name', _ApplicationFieldType.text),
    _ApplicationFieldDefinition('description', _ApplicationFieldType.multiline),
    _ApplicationFieldDefinition('domains', _ApplicationFieldType.text),
    _ApplicationFieldDefinition('ports_exposes', _ApplicationFieldType.text),
  ];

  /// Flags of the shared advanced section that the Dockerfile and Docker
  /// image endpoints do not accept (see openapi.yaml).
  Set<String> get _unsupportedFlags => switch (widget.type) {
    ApplicationCreateType.dockerfile ||
    ApplicationCreateType.dockerImage => const {'is_static', 'is_spa'},
    _ => const {},
  };

  static const _gitFields = <_ApplicationFieldDefinition>[
    _ApplicationFieldDefinition('git_repository', _ApplicationFieldType.text),
    ..._gitBuildFields,
  ];

  static const _gitBuildFields = <_ApplicationFieldDefinition>[
    _ApplicationFieldDefinition('git_branch', _ApplicationFieldType.text),
    _ApplicationFieldDefinition('build_pack', _ApplicationFieldType.select),
    _ApplicationFieldDefinition('base_directory', _ApplicationFieldType.text),
    _ApplicationFieldDefinition(
      'publish_directory',
      _ApplicationFieldType.text,
    ),
  ];

  /// The repository is picked in the wizard, so only branch and build.
  static const _privateGithubFields = _gitBuildFields;

  /// Build packs `POST /applications/*` accepts (BuildPackTypes).
  static const _buildPacks = <(String, String)>[
    ('nixpacks', 'Nixpacks'),
    ('railpack', 'Railpack'),
    ('static', 'Static'),
    ('dockerfile', 'Dockerfile'),
    ('dockercompose', 'Docker Compose'),
  ];

  static const _dockerfileFields = <_ApplicationFieldDefinition>[
    _ApplicationFieldDefinition('dockerfile', _ApplicationFieldType.multiline),
  ];

  static const _dockerImageFields = <_ApplicationFieldDefinition>[
    _ApplicationFieldDefinition(
      'docker_registry_image_name',
      _ApplicationFieldType.text,
    ),
    _ApplicationFieldDefinition(
      'docker_registry_image_tag',
      _ApplicationFieldType.text,
    ),
  ];

  static const _dockerComposeFields = <_ApplicationFieldDefinition>[
    _ApplicationFieldDefinition(
      'docker_compose_raw',
      _ApplicationFieldType.multiline,
    ),
  ];

  static const _advancedFields = <_ApplicationFieldDefinition>[
    _ApplicationFieldDefinition(
      'instant_deploy',
      _ApplicationFieldType.boolean,
    ),
    _ApplicationFieldDefinition(
      'use_build_server',
      _ApplicationFieldType.boolean,
    ),
    _ApplicationFieldDefinition(
      'connect_to_docker_network',
      _ApplicationFieldType.boolean,
    ),
    _ApplicationFieldDefinition(
      'force_domain_override',
      _ApplicationFieldType.boolean,
    ),
    _ApplicationFieldDefinition(
      'is_container_label_escape_enabled',
      _ApplicationFieldType.boolean,
    ),
    _ApplicationFieldDefinition('is_static', _ApplicationFieldType.boolean),
    _ApplicationFieldDefinition('is_spa', _ApplicationFieldType.boolean),
    _ApplicationFieldDefinition(
      'is_force_https_enabled',
      _ApplicationFieldType.boolean,
    ),
  ];

  late final Map<String, TextEditingController> _controllers;
  late final Map<String, bool> _boolValues;
  final Map<String, String> _selectValues = {'build_pack': 'nixpacks'};

  bool _saving = false;
  _ApplicationCreateSection _section = _ApplicationCreateSection.general;

  /// Branches of the GitHub repository; null until loaded or if loading
  /// failed, then the branch is a text field.
  List<String>? _branches;

  List<_ApplicationFieldDefinition> get _sourceFields => switch (widget.type) {
    ApplicationCreateType.privateGithubApp => _privateGithubFields,
    ApplicationCreateType.privateGiteaApp => _gitFields,
    ApplicationCreateType.privateDeployKey => _gitFields,
    ApplicationCreateType.publicGit => _gitFields,
    ApplicationCreateType.dockerfile => _dockerfileFields,
    ApplicationCreateType.dockerImage => _dockerImageFields,
    ApplicationCreateType.dockerCompose => _dockerComposeFields,
  };

  List<_ApplicationCreateSection> get _sections => [
    _ApplicationCreateSection.general,
    if (_sourceFields.isNotEmpty) _ApplicationCreateSection.source,
    _ApplicationCreateSection.advanced,
  ];

  List<_ApplicationFieldDefinition> get _visibleFields => switch (_section) {
    _ApplicationCreateSection.general => _generalFields,
    _ApplicationCreateSection.source => _sourceFields,
    _ApplicationCreateSection.advanced => _advancedFields,
  };

  @override
  void initState() {
    super.initState();
    final allFields = [
      ..._generalFields,
      ..._gitFields,
      ..._dockerfileFields,
      ..._dockerImageFields,
      ..._dockerComposeFields,
      ..._advancedFields,
    ];

    _controllers = {
      for (final field in allFields.where(
        (field) =>
            field.type != _ApplicationFieldType.boolean &&
            field.type != _ApplicationFieldType.select,
      ))
        field.key: TextEditingController(),
    };
    _boolValues = {
      for (final field in allFields.where(
        (field) => field.type == _ApplicationFieldType.boolean,
      ))
        field.key: false,
    };

    _controllers['git_branch']!.text = widget.source.defaultBranch ?? 'main';
    _controllers['docker_registry_image_tag']!.text = 'latest';
    if (_isGit) _controllers['ports_exposes']!.text = '3000';
    if (widget.type == ApplicationCreateType.privateGithubApp) _loadBranches();
  }

  bool get _isGit => switch (widget.type) {
    ApplicationCreateType.publicGit ||
    ApplicationCreateType.privateDeployKey ||
    ApplicationCreateType.privateGithubApp ||
    ApplicationCreateType.privateGiteaApp => true,
    _ => false,
  };

  /// Fixed values from the wizard that every create request carries.
  Map<String, dynamic> get _fixedValues => {
    'project_uuid': widget.projectUuid,
    'environment_uuid': widget.environment.uuid ?? '',
    'environment_name': widget.environment.displayName,
    'server_uuid': widget.placement.serverUuid,
    'destination_uuid': widget.placement.destinationUuid,
    ...switch (widget.type) {
      ApplicationCreateType.privateGithubApp => {
        'github_app_uuid': widget.source.githubAppUuid ?? '',
        'git_repository': widget.source.repository ?? '',
      },
      ApplicationCreateType.privateGiteaApp => {
        'gitea_app_uuid': widget.source.giteaAppUuid ?? '',
      },
      ApplicationCreateType.privateDeployKey => {
        'private_key_uuid': widget.source.privateKeyUuid ?? '',
      },
      _ => const <String, dynamic>{},
    },
  };

  /// Source rows for the summary card.
  List<(String, String)> get _sourceSummary => switch (widget.type) {
    ApplicationCreateType.privateGithubApp => [
      ('GitHub App', widget.source.githubAppName ?? ''),
      ('Repository', widget.source.repository ?? ''),
    ],
    ApplicationCreateType.privateGiteaApp => [
      ('Gitea / Forgejo App', widget.source.giteaAppName ?? ''),
    ],
    ApplicationCreateType.privateDeployKey => [
      ('Private key', widget.source.privateKeyName ?? ''),
    ],
    _ => const [],
  };

  Future<void> _loadBranches() async {
    final appId = widget.source.githubAppId;
    final parts = (widget.source.repository ?? '').split('/');
    if (appId == null || parts.length != 2) return;
    try {
      final api = await CoolifyClientService.createClient();
      final response = await api.githubApps.loadBranches(
        appId,
        parts[0],
        parts[1],
      );
      final raw = response?.branches;
      final names = [
        if (raw is List)
          for (final entry in raw)
            if (entry is Map && entry['name'] is String)
              entry['name'] as String,
      ];
      if (!mounted || names.isEmpty) return;
      setState(() {
        _branches = names;
        final current = _controllers['git_branch']!.text;
        if (!names.contains(current)) {
          _controllers['git_branch']!.text = names.first;
        }
      });
    } catch (_) {
      // The branch stays a text field with the default branch in it.
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Fields `POST /services` accepts; the shared application form also has
  /// domain and port fields that do not apply to a compose service.
  static const _serviceFields = {
    'project_uuid',
    'environment_uuid',
    'environment_name',
    'server_uuid',
    'destination_uuid',
    'name',
    'description',
    'instant_deploy',
    'connect_to_docker_network',
    'force_domain_override',
    'is_container_label_escape_enabled',
  };

  Map<String, dynamic> _composeServiceBody(Map<String, dynamic> body) {
    return {
      for (final entry in body.entries)
        if (_serviceFields.contains(entry.key)) entry.key: entry.value,
      'docker_compose_raw': base64Encode(
        utf8.encode('${body['docker_compose_raw'] ?? ''}'),
      ),
    };
  }

  Future<void> _save() async {
    if (_saving) return;

    final missingSourceField = switch (widget.type) {
      ApplicationCreateType.privateGithubApp =>
        _controllers['git_branch']!.text.trim().isEmpty ? 'Git Branch' : null,
      ApplicationCreateType.privateGiteaApp ||
      ApplicationCreateType.privateDeployKey ||
      ApplicationCreateType.publicGit =>
        _controllers['git_repository']!.text.trim().isEmpty
            ? 'Git Repository'
            : null,
      ApplicationCreateType.dockerfile =>
        _controllers['dockerfile']!.text.trim().isEmpty ? 'Dockerfile' : null,
      ApplicationCreateType.dockerImage =>
        _controllers['docker_registry_image_name']!.text.trim().isEmpty
            ? 'Docker Registry Image Name'
            : null,
      ApplicationCreateType.dockerCompose =>
        _controllers['docker_compose_raw']!.text.trim().isEmpty
            ? 'Docker Compose'
            : null,
    };

    if (missingSourceField != null) {
      AppToast.error(
        context,
        '$missingSourceField is required.',
        title: 'Validation failed',
      );
      return;
    }

    // Only the fields of this type, so a Dockerfile app sends no branch.
    final visibleKeys = {
      for (final field in [..._generalFields, ..._sourceFields]) field.key,
    };
    final body = <String, dynamic>{};
    for (final entry in _controllers.entries) {
      final value = entry.value.text.trim();
      if (value.isNotEmpty && visibleKeys.contains(entry.key)) {
        body[entry.key] = value;
      }
    }
    for (final entry in _selectValues.entries) {
      if (visibleKeys.contains(entry.key)) body[entry.key] = entry.value;
    }
    body.addAll(_fixedValues);
    for (final entry in _boolValues.entries) {
      if (_unsupportedFlags.contains(entry.key)) continue;
      body[entry.key] = entry.value;
    }

    setState(() => _saving = true);

    try {
      final api = await CoolifyClientService.createClient();
      final applications = api.applications;
      await switch (widget.type) {
        ApplicationCreateType.privateGithubApp =>
          applications.createPrivateGithubAppApplication(
            requestFromMap(
              body,
              CreatePrivateGithubAppApplicationRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
        ApplicationCreateType.privateGiteaApp =>
          applications.createPrivateGiteaAppApplication(
            requestFromMap(
              body,
              CreatePrivateGiteaAppApplicationRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
        ApplicationCreateType.privateDeployKey =>
          applications.createPrivateDeployKeyApplication(
            requestFromMap(
              body,
              CreatePrivateDeployKeyApplicationRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
        ApplicationCreateType.publicGit => applications.createPublicApplication(
          requestFromMap(
            body,
            CreatePublicApplicationRequest.fromJson,
            (request) => request.toJson(),
          ),
        ),
        ApplicationCreateType.dockerfile =>
          applications.createDockerfileApplication(
            requestFromMap(
              body,
              CreateDockerfileApplicationRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
        ApplicationCreateType.dockerImage =>
          applications.createDockerimageApplication(
            requestFromMap(
              body,
              CreateDockerimageApplicationRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
        // Coolify no longer has a Docker Compose application endpoint;
        // compose stacks are services created from a base64 compose file.
        ApplicationCreateType.dockerCompose => api.services.createService(
          requestFromMap(
            _composeServiceBody(body),
            CreateServiceRequest.fromJson,
            (request) => request.toJson(),
          ),
        ),
      };

      if (!mounted) return;
      AppToast.success(context, '${widget.type.title} created.');
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Create failed');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: const AppSidebarDrawer(),
      appBar: AppPageHeader(
        crumbs: [
          'Projects',
          widget.projectName,
          widget.environment.displayName,
          'Add Resource',
          widget.type.title,
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ResourcePlacementCard(
                    placement: widget.placement,
                    source: _sourceSummary,
                  ),
                  const SizedBox(height: 16),
                  if (_sections.length > 1) ...[
                    ShadTabs<_ApplicationCreateSection>(
                      value: _section,
                      onChanged: (value) => setState(() => _section = value),
                      tabs: [
                        for (final section in _sections)
                          ShadTab(
                            value: section,
                            content: const SizedBox.shrink(),
                            child: CoolTabLabel(_sectionLabel(section)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  CoolCard(
                    title: _sectionLabel(_section),
                    wellPadding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _visibleFields.map(_buildField).toList(),
                    ),
                  ),
                ],
              ),
            ),
            CoolSaveBar(
              child: ShadButton(
                enabled: !_saving,
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Create'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A select with its label above, as the inputs show theirs.
  Widget _labeled(String label, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [CoolFieldLabel(label), const SizedBox(height: 8), child],
    ),
  );

  Widget _buildField(_ApplicationFieldDefinition field) {
    if (field.type == _ApplicationFieldType.select) {
      return _labeled(
        _labelFor(field.key),
        SizedBox(
          width: double.infinity,
          child: ShadSelect<String>(
            initialValue: _selectValues[field.key],
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectValues[field.key] = value);
              }
            },
            options: [
              for (final (value, label) in _buildPacks)
                ShadOption(value: value, child: Text(label)),
            ],
            selectedOptionBuilder: (context, value) =>
                Text(_buildPacks.firstWhere((pack) => pack.$1 == value).$2),
          ),
        ),
      );
    }

    final branches = _branches;
    if (field.key == 'git_branch' && branches != null) {
      return _labeled(
        'Git Branch',
        SizedBox(
          width: double.infinity,
          child: ShadSelect<String>(
            initialValue: _controllers['git_branch']!.text,
            onChanged: (value) {
              if (value != null) {
                setState(() => _controllers['git_branch']!.text = value);
              }
            },
            options: [
              for (final branch in branches)
                ShadOption(value: branch, child: Text(branch)),
            ],
            selectedOptionBuilder: (context, value) => Text(value),
          ),
        ),
      );
    }

    if (field.type == _ApplicationFieldType.boolean) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(child: CoolFieldLabel(_labelFor(field.key))),
            ShadSwitch(
              value: _boolValues[field.key] ?? false,
              onChanged: (value) =>
                  setState(() => _boolValues[field.key] = value),
            ),
          ],
        ),
      );
    }

    if (field.key == 'domains') {
      final controller = _controllers['domains']!;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DomainsField(
          value: controller.text,
          // autogenerate_domain defaults to true in Coolify's create API.
          emptyHint: 'Leave empty and Coolify generates one',
          onChanged: (value) => setState(() => controller.text = value),
        ),
      );
    }

    final keyboardType = field.type == _ApplicationFieldType.integer
        ? TextInputType.number
        : TextInputType.multiline;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ShadInputFormField(
        id: field.key,
        controller: _controllers[field.key],
        label: Text(_labelFor(field.key)),
        keyboardType: keyboardType,
        minLines: field.type == _ApplicationFieldType.multiline ? 3 : 1,
        maxLines: field.type == _ApplicationFieldType.multiline ? 10 : 1,
      ),
    );
  }

  String _sectionLabel(_ApplicationCreateSection section) => switch (section) {
    _ApplicationCreateSection.general => 'General',
    _ApplicationCreateSection.source => 'Source',
    _ApplicationCreateSection.advanced => 'Advanced',
  };

  String _labelFor(String key) {
    return key
        .split('_')
        .map(
          (part) => part.isEmpty
              ? part
              : '${part[0].toUpperCase()}${part.substring(1)}',
        )
        .join(' ');
  }
}
