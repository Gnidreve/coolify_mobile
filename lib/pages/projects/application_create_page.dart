import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/build_pack.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/draft_controllers.dart';
import '../../core/services/app_toast.dart';
import '../../components/coolify_scope.dart';
import '../../core/utils/creation_input.dart';
import '../../core/utils/draft.dart';
import '../../design/coolify_widgets.dart';
import 'created_resource.dart';
import 'resource_create_selection.dart';
import 'resource_placement_card.dart';
import '../../components/unsaved_changes.dart';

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

/// The last step of creating an application: only what Coolify asks for. It
/// names the application and picks a domain itself; everything else is set in
/// the configuration, which opens next.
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
  late final Draft _draft;
  late final DraftControllers _controllers;
  bool _saving = false;

  /// Branches of the GitHub repository; null until loaded or if loading
  /// failed, then the branch is a text field.
  List<String>? _branches;

  bool get _isGit => switch (widget.type) {
    ApplicationCreateType.publicGit ||
    ApplicationCreateType.privateDeployKey ||
    ApplicationCreateType.privateGithubApp ||
    ApplicationCreateType.privateGiteaApp => true,
    _ => false,
  };

  List<DraftField> get _fields => switch (widget.type) {
    ApplicationCreateType.dockerfile => const [
      DraftField('dockerfile', DraftType.base64Text, blank: Blank.error),
    ],
    ApplicationCreateType.dockerCompose => const [
      DraftField(
        'docker_compose_raw',
        DraftType.base64Text,
        blank: Blank.error,
        label: 'Compose file',
      ),
    ],
    ApplicationCreateType.dockerImage => const [
      DraftField(
        'docker_registry_image_name',
        DraftType.text,
        blank: Blank.error,
        label: 'Image name',
      ),
      DraftField('docker_registry_image_tag', DraftType.text, label: 'Tag'),
      DraftField('digest', DraftType.text, label: 'SHA256 digest'),
    ],
    _ => [
      if (widget.type != ApplicationCreateType.privateGithubApp)
        DraftField(
          'git_repository',
          DraftType.text,
          blank: Blank.error,
          label: widget.type == ApplicationCreateType.privateGiteaApp
              ? 'Repository'
              : 'Repository URL',
        ),
      const DraftField(
        'git_branch',
        DraftType.text,
        blank: Blank.error,
        label: 'Branch',
      ),
      const DraftField('build_pack', DraftType.text),
      const DraftField('is_static', DraftType.boolean),
      const DraftField(
        'ports_exposes',
        DraftType.text,
        blank: Blank.error,
        label: 'Port',
      ),
      const DraftField('publish_directory', DraftType.text),
      const DraftField(
        'dockerfile_location',
        DraftType.text,
        label: 'Dockerfile',
      ),
      const DraftField(
        'docker_compose_location',
        DraftType.text,
        label: 'Compose file',
      ),
      const DraftField('base_directory', DraftType.text),
    ],
  };

  @override
  void initState() {
    super.initState();
    _draft = Draft(
      _fields,
      initial: {
        'git_branch': widget.source.defaultBranch ?? 'main',
        'build_pack': defaultBuildPack,
        'ports_exposes': '3000',
        'dockerfile_location': '/Dockerfile',
        'docker_compose_location': '/docker-compose.yaml',
        'base_directory': '/',
      },
    );
    _controllers = DraftControllers(_draft);

    if (widget.type == ApplicationCreateType.privateGithubApp) _loadBranches();
  }

  String get _buildPack => _draft.text('build_pack');

  /// Only these can build either a server or static files.
  bool get _hasOutputType =>
      _buildPack == 'railpack' || _buildPack == 'nixpacks';

  /// The fields of the chosen build pack, as in Coolify's form.
  Set<String> get _gitKeys => {
    if (_draft.has('git_repository')) 'git_repository',
    'git_branch',
    'build_pack',
    if (_hasOutputType) ...{
      'is_static',
      'ports_exposes',
      if (_draft.flag('is_static')) 'publish_directory',
    },
    if (_buildPack == 'dockerfile') 'dockerfile_location',
    if (_buildPack == 'dockercompose') 'docker_compose_location',
    'base_directory',
  };

  void _setBuildPack(String value) => setState(() {
    _draft['build_pack'] = value;
    if (!_hasOutputType) _draft['is_static'] = false;
    if (value == 'static') {
      _draft['ports_exposes'] = '80';
    } else if (!_draft.flag('is_static')) {
      _draft['ports_exposes'] = '3000';
    }
    _controllers.pull();
  });

  void _setStatic(bool value) => setState(() {
    _draft['is_static'] = value;
    _draft['ports_exposes'] = value ? '80' : '3000';
    _draft['publish_directory'] = value ? '/dist' : '';
    _controllers.pull();
  });

  /// Splits what was pasted into one field over the fields it belongs to.
  void _splitPasted() {
    if (_draft.has('digest')) {
      // Do not touch what was filled in by hand.
      if (_draft.text('docker_registry_image_tag').trim().isNotEmpty ||
          _draft.text('digest').trim().isNotEmpty) {
        return;
      }
      final image = DockerImageReference.parse(
        _draft.text('docker_registry_image_name'),
      );
      _draft['docker_registry_image_name'] = image.name;
      _draft['docker_registry_image_tag'] = image.tag;
      _draft['digest'] = image.digest;
    } else if (widget.type == ApplicationCreateType.publicGit) {
      final link = RepositoryLink.parse(_draft.text('git_repository'));
      _draft['git_repository'] = link.url;
      if (link.branch case final branch?) _draft['git_branch'] = branch;
      if (link.baseDirectory case final directory?) {
        _draft['base_directory'] = directory;
      }
    }
    setState(_controllers.pull);
  }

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
      final api = await CoolifyScope.of(context).client();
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
        if (!names.contains(_draft.text('git_branch'))) {
          _draft.preset('git_branch', names.first);
          _controllers.pull();
        }
      });
    } catch (_) {
      // The branch stays a text field with the default branch in it.
    }
  }

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  /// The request, or null after telling the user what is wrong.
  ///
  /// Fields that were not asked for are left out, so Coolify uses its own
  /// defaults for them.
  Map<String, dynamic>? _body() {
    final changes = _draft.changeSet(
      creating: true,
      only: _isGit ? _gitKeys : null,
      fixed: _fixedValues,
    );
    final errors = [
      for (final error in changes.errors) error.message,
      if (widget.type == ApplicationCreateType.publicGit)
        if (_draft.text('git_repository').trim() case final url
            when url.isNotEmpty)
          ?publicRepositoryError(url),
    ];
    final body = changes.body.cast<String, dynamic>();

    if (_isGit) {
      if (_draft.flag('is_static') == false) body.remove('is_static');
      if (_buildPack == 'static') body['ports_exposes'] = '80';
      if (_buildPack == 'dockerfile') body['ports_exposes'] = '3000';
      for (final key in const [
        'base_directory',
        'publish_directory',
        'dockerfile_location',
        'docker_compose_location',
      ]) {
        if (body[key] case final String path) {
          body[key] = normalizeDirectory(path);
        }
      }
    }
    if (widget.type == ApplicationCreateType.dockerImage) {
      body['ports_exposes'] = '80';
      if (body.remove('digest') case final String typed) {
        final digest = normalizeDigest(typed);
        if (digest == null) {
          errors.add('SHA256 digest must be 64 hexadecimal characters.');
        }
        if (body.containsKey('docker_registry_image_tag')) {
          errors.add('Provide either a tag or a SHA256 digest, not both.');
        }
        // Coolify's API takes the digest in place of the tag.
        body['docker_registry_image_tag'] = digest;
      } else {
        body['docker_registry_image_tag'] ??= 'latest';
      }
    }

    if (errors.isEmpty) return body;
    AppToast.error(context, errors.join('\n'), title: 'Validation failed');
    return null;
  }

  Future<void> _save() async {
    if (_saving) return;
    _splitPasted();
    final body = _body();
    if (body == null) return;

    setState(() => _saving = true);

    try {
      final api = await CoolifyScope.of(context).client();
      final applications = api.applications;
      final uuid = switch (widget.type) {
        ApplicationCreateType.privateGithubApp =>
          (await applications.createPrivateGithubAppApplication(
            requestFromMap(
              body,
              CreatePrivateGithubAppApplicationRequest.fromJson,
              (request) => request.toJson(),
            ),
          ))?.uuid,
        ApplicationCreateType.privateGiteaApp =>
          (await applications.createPrivateGiteaAppApplication(
            requestFromMap(
              body,
              CreatePrivateGiteaAppApplicationRequest.fromJson,
              (request) => request.toJson(),
            ),
          ))?.uuid,
        ApplicationCreateType.privateDeployKey =>
          (await applications.createPrivateDeployKeyApplication(
            requestFromMap(
              body,
              CreatePrivateDeployKeyApplicationRequest.fromJson,
              (request) => request.toJson(),
            ),
          ))?.uuid,
        ApplicationCreateType.publicGit =>
          (await applications.createPublicApplication(
            requestFromMap(
              body,
              CreatePublicApplicationRequest.fromJson,
              (request) => request.toJson(),
            ),
          ))?.uuid,
        ApplicationCreateType.dockerfile =>
          (await applications.createDockerfileApplication(
            requestFromMap(
              body,
              CreateDockerfileApplicationRequest.fromJson,
              (request) => request.toJson(),
            ),
          ))?.uuid,
        ApplicationCreateType.dockerImage =>
          (await applications.createDockerimageApplication(
            requestFromMap(
              body,
              CreateDockerimageApplicationRequest.fromJson,
              (request) => request.toJson(),
            ),
          ))?.uuid,
        // Coolify no longer has a Docker Compose application endpoint;
        // compose stacks are services created from a base64 compose file.
        ApplicationCreateType.dockerCompose =>
          (await api.services.createService(
            requestFromMap(
              body,
              CreateServiceRequest.fromJson,
              (request) => request.toJson(),
            ),
          ))?.uuid,
      };

      if (!mounted) return;
      AppToast.success(context, '${widget.type.title} created.');
      Navigator.of(context).pop(
        widget.type == ApplicationCreateType.dockerCompose
            ? CreatedService(uuid ?? '')
            : CreatedApplication(uuid ?? ''),
      );
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Create failed');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return UnsavedChanges(
      isDirty: () => _draft.isDirty,
      child: Scaffold(
        endDrawer: const AppSidebarDrawer(),
        appBar: AppPageHeader(),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    CoolPageTitle(title: widget.type.title),
                    const SizedBox(height: 20),
                    ResourcePlacementCard(
                      placement: widget.placement,
                      source: _sourceSummary,
                    ),
                    const SizedBox(height: 16),
                    CoolCard(
                      title: _isGit ? 'Build configuration' : 'Configuration',
                      description: _isGit
                          ? 'Choose how Coolify builds and runs this repository.'
                          : null,
                      wellPadding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final field in _draft.fields)
                            if (!_isGit || _gitKeys.contains(field.key))
                              _buildField(field),
                        ],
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

  Widget _buildField(DraftField field) {
    final key = field.key;
    if (key == 'build_pack') {
      return _labeled(
        field.label,
        BuildPackSelect(value: _buildPack, onChanged: _setBuildPack),
      );
    }

    if (key == 'is_static') {
      const labels = {false: 'Web application', true: 'Static site'};
      return _labeled(
        'Output type',
        ShadSelect<bool>(
          initialValue: _draft.flag(key),
          onChanged: (value) {
            if (value != null) _setStatic(value);
          },
          options: [
            for (final MapEntry(key: value, value: label) in labels.entries)
              ShadOption(value: value, child: Text(label)),
          ],
          selectedOptionBuilder: (context, value) => Text(labels[value]!),
        ),
      );
    }

    final branches = _branches;
    if (key == 'git_branch' && branches != null) {
      return _labeled(
        field.label,
        ShadSelect<String>(
          initialValue: _draft.text(key),
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              _draft[key] = value;
              _controllers.pull();
            });
          },
          options: [
            for (final branch in branches)
              ShadOption(value: branch, child: Text(branch)),
          ],
          selectedOptionBuilder: (context, value) => Text(value),
        ),
      );
    }

    final multiline = field.type == DraftType.base64Text;
    final placeholder = _placeholder(key);
    final description = _description(key);
    final input = ShadInputFormField(
      id: key,
      controller: _controllers[key],
      label: Text(field.label),
      description: description == null ? null : Text(description),
      placeholder: placeholder == null ? null : Text(placeholder),
      // A static site is served by Coolify's web server on port 80.
      enabled: !(key == 'ports_exposes' && _draft.flag('is_static')),
      keyboardType: multiline
          ? TextInputType.multiline
          : key == 'ports_exposes'
          ? TextInputType.number
          : TextInputType.text,
      autocorrect: false,
      minLines: multiline ? 12 : 1,
      maxLines: multiline ? 24 : 1,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: key == 'docker_registry_image_name' || key == 'git_repository'
          ? Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onFocusChange: (focused) {
                if (!focused) _splitPasted();
              },
              child: input,
            )
          : input,
    );
  }

  String? _placeholder(String key) => switch (key) {
    'git_repository' => switch (widget.type) {
      ApplicationCreateType.privateGiteaApp => 'owner/repository',
      ApplicationCreateType.privateDeployKey =>
        'git@github.com:owner/repository.git',
      _ => 'https://github.com/owner/repository',
    },
    'docker_registry_image_name' => 'nginx or ghcr.io/user/app:v1.2.3',
    'docker_registry_image_tag' => 'latest',
    'digest' => '59e02939b1bf39f16c93138a28727aec…',
    'dockerfile' => 'FROM nginx\nEXPOSE 80\nCMD ["nginx", "-g", "daemon off;"]',
    'docker_compose_raw' => 'services:\n  web:\n    image: nginx',
    _ => null,
  };

  String? _description(String key) => switch (key) {
    'docker_registry_image_name' =>
      'Paste a complete reference, or fill in a tag or a digest below.',
    'git_repository' when widget.type == ApplicationCreateType.publicGit =>
      'A link to a branch or folder fills in the fields below.',
    _ => null,
  };
}
