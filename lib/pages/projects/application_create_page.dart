import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../core/services/app_toast.dart';
import '../../core/services/coolify_client_service.dart';
import '../../components/state_views.dart';
import '../../design/coolify_widgets.dart';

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

enum _ApplicationFieldType { text, multiline, integer, boolean }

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
  });

  final ApplicationCreateType type;
  final String projectUuid;
  final String projectName;
  final Environment environment;

  @override
  State<ApplicationCreatePage> createState() => _ApplicationCreatePageState();
}

class _ApplicationCreatePageState extends State<ApplicationCreatePage> {
  static const _generalFields = <_ApplicationFieldDefinition>[
    _ApplicationFieldDefinition('project_uuid', _ApplicationFieldType.text),
    _ApplicationFieldDefinition('environment_uuid', _ApplicationFieldType.text),
    _ApplicationFieldDefinition('environment_name', _ApplicationFieldType.text),
    _ApplicationFieldDefinition('server_uuid', _ApplicationFieldType.text),
    _ApplicationFieldDefinition('destination_uuid', _ApplicationFieldType.text),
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
    _ApplicationFieldDefinition('git_branch', _ApplicationFieldType.text),
    _ApplicationFieldDefinition('build_pack', _ApplicationFieldType.text),
    _ApplicationFieldDefinition('base_directory', _ApplicationFieldType.text),
    _ApplicationFieldDefinition(
      'publish_directory',
      _ApplicationFieldType.text,
    ),
  ];

  static const _privateGithubFields = <_ApplicationFieldDefinition>[
    _ApplicationFieldDefinition('github_app_uuid', _ApplicationFieldType.text),
    ..._gitFields,
  ];

  static const _privateGiteaFields = <_ApplicationFieldDefinition>[
    _ApplicationFieldDefinition('gitea_app_uuid', _ApplicationFieldType.text),
    ..._gitFields,
  ];

  static const _privateDeployFields = <_ApplicationFieldDefinition>[
    _ApplicationFieldDefinition('private_key_uuid', _ApplicationFieldType.text),
    ..._gitFields,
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

  bool _loading = false;
  bool _saving = false;
  String? _error;
  _ApplicationCreateSection _section = _ApplicationCreateSection.general;

  List<PrivateKey> _privateKeys = const [];
  List<ListGithubApps200ResponseInner> _githubApps = const [];
  List<ListGiteaApps200ResponseInner> _giteaApps = const [];

  List<_ApplicationFieldDefinition> get _sourceFields => switch (widget.type) {
    ApplicationCreateType.privateGithubApp => _privateGithubFields,
    ApplicationCreateType.privateGiteaApp => _privateGiteaFields,
    ApplicationCreateType.privateDeployKey => _privateDeployFields,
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
      ..._privateGithubFields,
      ..._privateGiteaFields,
      ..._privateDeployFields,
      ..._dockerfileFields,
      ..._dockerImageFields,
      ..._dockerComposeFields,
      ..._advancedFields,
    ];

    _controllers = {
      for (final field in allFields.where(
        (field) => field.type != _ApplicationFieldType.boolean,
      ))
        field.key: TextEditingController(),
    };
    _boolValues = {
      for (final field in allFields.where(
        (field) => field.type == _ApplicationFieldType.boolean,
      ))
        field.key: false,
    };

    _controllers['project_uuid']!.text = widget.projectUuid;
    _controllers['environment_uuid']!.text = widget.environment.uuid ?? '';
    _controllers['environment_name']!.text = widget.environment.displayName;
    _controllers['git_branch']!.text = 'main';
    _controllers['docker_registry_image_tag']!.text = 'latest';
    _loadLookups();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadLookups() async {
    final needsPrivateKeys =
        widget.type == ApplicationCreateType.privateDeployKey;
    final needsGithubApps =
        widget.type == ApplicationCreateType.privateGithubApp;
    final needsGiteaApps = widget.type == ApplicationCreateType.privateGiteaApp;
    if (!needsPrivateKeys && !needsGithubApps && !needsGiteaApps) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyClientService.createClient();
      if (needsPrivateKeys) {
        _privateKeys =
            await api.privateKeys.listPrivateKeys() ?? const <PrivateKey>[];
      }
      if (needsGiteaApps) {
        _giteaApps =
            await api.giteaApps.listGiteaApps() ??
            const <ListGiteaApps200ResponseInner>[];
      }
      if (needsGithubApps) {
        _githubApps =
            await api.githubApps.listGithubApps() ??
            const <ListGithubApps200ResponseInner>[];
      }
    } catch (error) {
      _error = apiErrorMessage(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  static String _appLabel(String? name, String? organization) {
    final label = name ?? '';
    final org = organization ?? '';
    return org.isEmpty ? label : '$label ($org)';
  }

  /// Configured git apps (GitHub or Gitea) to pick from for [fieldKey].
  List<({String uuid, String label})> _gitAppOptions(
    String fieldKey,
  ) => switch (fieldKey) {
    'github_app_uuid' => [
      for (final app in _githubApps)
        (uuid: app.uuid ?? '', label: _appLabel(app.name, app.organization)),
    ],
    'gitea_app_uuid' => [
      for (final app in _giteaApps)
        (uuid: app.uuid ?? '', label: _appLabel(app.name, app.organization)),
    ],
    _ => const [],
  };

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

    final name = _controllers['name']!.text.trim();
    final serverUuid = _controllers['server_uuid']!.text.trim();
    final destinationUuid = _controllers['destination_uuid']!.text.trim();

    if (name.isEmpty || serverUuid.isEmpty || destinationUuid.isEmpty) {
      AppToast.error(
        context,
        'Name, server UUID and destination UUID are required.',
        title: 'Validation failed',
      );
      return;
    }

    final missingSourceField = switch (widget.type) {
      ApplicationCreateType.privateGithubApp =>
        _controllers['github_app_uuid']!.text.trim().isEmpty
            ? 'GitHub App UUID'
            : _controllers['git_repository']!.text.trim().isEmpty
            ? 'Git Repository'
            : null,
      ApplicationCreateType.privateGiteaApp =>
        _controllers['gitea_app_uuid']!.text.trim().isEmpty
            ? 'Gitea / Forgejo App UUID'
            : _controllers['git_repository']!.text.trim().isEmpty
            ? 'Git Repository'
            : null,
      ApplicationCreateType.privateDeployKey =>
        _controllers['private_key_uuid']!.text.trim().isEmpty
            ? 'Private Key UUID'
            : _controllers['git_repository']!.text.trim().isEmpty
            ? 'Git Repository'
            : null,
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

    final body = <String, dynamic>{};
    for (final entry in _controllers.entries) {
      final value = entry.value.text.trim();
      if (value.isNotEmpty) {
        body[entry.key] = value;
      }
    }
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
        child: _loading
            ? const LoadingStateView()
            : _error != null
            ? ErrorStateView(message: _error!, onRetry: _loadLookups)
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (_sections.length > 1) ...[
                          ShadTabs<_ApplicationCreateSection>(
                            value: _section,
                            onChanged: (value) =>
                                setState(() => _section = value),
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
    if (field.key == 'private_key_uuid' && _privateKeys.isNotEmpty) {
      final currentValue = _controllers[field.key]!.text.trim().isEmpty
          ? null
          : _controllers[field.key]!.text.trim();
      return _labeled(
        'Private key',
        SizedBox(
          width: double.infinity,
          child: ShadSelect<String>(
            initialValue: currentValue,
            placeholder: const Text('Select private key'),
            onChanged: (value) {
              _controllers[field.key]!.text = value ?? '';
              setState(() {});
            },
            options: _privateKeys
                .map(
                  (key) => ShadOption(
                    value: key.uuid ?? '',
                    child: Text(
                      (key.name ?? '').isNotEmpty ? key.name! : key.uuid ?? '',
                    ),
                  ),
                )
                .toList(),
            selectedOptionBuilder: (context, value) {
              final match = _privateKeys
                  .where((key) => key.uuid == value)
                  .first;
              return Text(
                (match.name ?? '').isNotEmpty ? match.name! : match.uuid ?? '',
              );
            },
          ),
        ),
      );
    }

    final gitApps = _gitAppOptions(field.key);
    if (gitApps.isNotEmpty) {
      final currentValue = _controllers[field.key]!.text.trim().isEmpty
          ? null
          : _controllers[field.key]!.text.trim();
      return _labeled(
        field.key == 'gitea_app_uuid' ? 'Gitea / Forgejo app' : 'GitHub app',
        SizedBox(
          width: double.infinity,
          child: ShadSelect<String>(
            initialValue: currentValue,
            placeholder: Text(
              field.key == 'gitea_app_uuid'
                  ? 'Select Gitea / Forgejo app'
                  : 'Select GitHub app',
            ),
            onChanged: (value) {
              _controllers[field.key]!.text = value ?? '';
              setState(() {});
            },
            options: gitApps
                .map(
                  (app) => ShadOption(value: app.uuid, child: Text(app.label)),
                )
                .toList(),
            selectedOptionBuilder: (context, value) =>
                Text(gitApps.firstWhere((app) => app.uuid == value).label),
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
