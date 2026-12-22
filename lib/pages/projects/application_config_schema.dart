import 'dart:convert';

import '../../core/utils/compose_domains.dart';

enum ApplicationConfigFieldType {
  text,
  multiline,

  /// Several lines that the API takes base64 encoded.
  encoded,
  integer,
  boolean,
  jsonArray,
  dropdown,
}

class ApplicationConfigFieldDefinition {
  const ApplicationConfigFieldDefinition(
    this.key,
    this.type, {
    this.editable = false,
    this.patchOnly = false,
    this.hidden = false,
    this.options = const [],
  });

  final String key;
  final ApplicationConfigFieldType type;
  final bool editable;
  final bool patchOnly;
  final bool hidden;
  final List<String> options;
}

/// What decides which fields an application has, as on Coolify's
/// configuration pages.
class ApplicationBuild {
  const ApplicationBuild({
    required this.buildPack,
    required this.savedBuildPack,
    this.inlineDockerfile = false,
    this.publicRepository = false,
    this.isStatic = false,
  });

  /// [buildPack] and [isStatic] are the values being edited; without them the
  /// ones the instance has count.
  factory ApplicationBuild.of(
    Map<String, dynamic> raw, {
    String? buildPack,
    bool? isStatic,
  }) {
    final saved = ApplicationConfigSchema.stringValue(raw['build_pack']);
    final settings = raw['settings'];
    return ApplicationBuild(
      buildPack: buildPack ?? saved,
      savedBuildPack: saved,
      // Without `read:sensitive` the answer has no Dockerfile. Coolify gives
      // applications without a repository its own as a placeholder.
      inlineDockerfile:
          ApplicationConfigSchema.stringValue(raw['dockerfile']).isNotEmpty ||
          (saved == 'dockerfile' &&
              raw['git_repository'] == 'coollabsio/coolify'),
      // Source 0 is the public GitHub that comes with Coolify.
      publicRepository:
          raw['source_id'] == 0 &&
          '${raw['source_type']}'.endsWith('GithubApp'),
      isStatic:
          isStatic ?? (settings is Map && settings['is_static'] == true),
    );
  }

  final String buildPack;

  /// What the instance has; the API checks some fields against it.
  final String savedBuildPack;

  /// Created from the text of a Dockerfile, not from a repository.
  final bool inlineDockerfile;
  final bool publicRepository;
  final bool isStatic;

  bool get isCompose => buildPack == 'dockercompose';
  bool get isImage => buildPack == 'dockerimage';
  bool get isGit => !inlineDockerfile && !isImage;

  /// Railpack and Nixpacks run commands and can build a static site.
  bool get hasCommands => buildPack == 'railpack' || buildPack == 'nixpacks';

  /// Served by Coolify's web server, always on port 80.
  bool get servesStatic => isStatic || buildPack == 'static';

  /// What Coolify deletes on its own once [buildPack] is saved, or null when
  /// nothing of the user's gets lost.
  String? lostOnSwitch(Map<String, dynamic> raw) {
    if (buildPack == savedBuildPack) return null;
    if (savedBuildPack == 'dockercompose') {
      return 'Coolify deletes the domains of all services, the loaded compose '
          'file and all SERVICE_FQDN_* and SERVICE_URL_* variables, also '
          'those for preview deployments. Switching back does not restore '
          'the domains.';
    }
    if (savedBuildPack == 'dockerfile') {
      final location = ApplicationConfigSchema.stringValue(
        raw['dockerfile_location'],
      );
      final target = ApplicationConfigSchema.stringValue(
        raw['dockerfile_target_build'],
      );
      final lost = [
        if (location.isNotEmpty && location != '/Dockerfile')
          'the Dockerfile location ($location)',
        if (target.isNotEmpty) 'the target build stage ($target)',
      ];
      if (lost.isNotEmpty) return 'Coolify deletes ${lost.join(' and ')}.';
    }
    return null;
  }

  /// Whether the field [key] means anything for this application.
  bool shows(String key) => switch (key) {
    'build_pack' || 'is_auto_deploy_enabled' => isGit,
    'watch_paths' => isGit && !publicRepository,
    'base_directory' => !isImage,
    'install_command' ||
    'build_command' ||
    'start_command' ||
    'publish_directory' ||
    'is_static' => hasCommands,
    // Part of the site type, see `is_static`.
    'is_spa' => false,
    'dockerfile' => inlineDockerfile,
    'dockerfile_location' => buildPack == 'dockerfile' && !inlineDockerfile,
    'dockerfile_target_build' => buildPack == 'dockerfile',
    'use_build_server' => !isCompose && !isImage,
    'docker_compose_location' ||
    'docker_compose_custom_start_command' ||
    'docker_compose_custom_build_command' ||
    'is_preserve_repository_enabled' ||
    'connect_to_docker_network' ||
    'pre_deployment_command_container' ||
    'post_deployment_command_container' => isCompose,
    // The services are only known once Coolify has read the compose file.
    'docker_compose_domains' => isCompose && savedBuildPack == buildPack,
    'domains' => !(isCompose && savedBuildPack == buildPack),
    'redirect' ||
    'docker_registry_image_name' ||
    'docker_registry_image_tag' ||
    'custom_docker_run_options' ||
    'custom_labels' ||
    'ports_exposes' ||
    'ports_mappings' ||
    'custom_network_aliases' => !isCompose,
    _ => true,
  };
}

class ApplicationConfigFieldGroup {
  const ApplicationConfigFieldGroup({
    this.title,
    required this.fields,
  });

  final String? title;
  final List<ApplicationConfigFieldDefinition> fields;
}

class ApplicationConfigSchema {
  const ApplicationConfigSchema._();

  static const List<ApplicationConfigFieldDefinition> getFieldDefinitions = [
    ApplicationConfigFieldDefinition('id', ApplicationConfigFieldType.integer),
    ApplicationConfigFieldDefinition(
      'description',
      ApplicationConfigFieldType.multiline,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'repository_project_id',
      ApplicationConfigFieldType.integer,
    ),
    ApplicationConfigFieldDefinition('uuid', ApplicationConfigFieldType.text),
    ApplicationConfigFieldDefinition(
      'name',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition('fqdn', ApplicationConfigFieldType.text),
    ApplicationConfigFieldDefinition(
      'config_hash',
      ApplicationConfigFieldType.text,
    ),
    ApplicationConfigFieldDefinition(
      'git_repository',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'git_branch',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'git_commit_sha',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'git_full_url',
      ApplicationConfigFieldType.text,
    ),
    ApplicationConfigFieldDefinition(
      'docker_registry_image_name',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'docker_registry_image_tag',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'build_pack',
      ApplicationConfigFieldType.dropdown,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'static_image',
      ApplicationConfigFieldType.text,
    ),
    ApplicationConfigFieldDefinition(
      'install_command',
      ApplicationConfigFieldType.multiline,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'build_command',
      ApplicationConfigFieldType.multiline,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'start_command',
      ApplicationConfigFieldType.multiline,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'ports_exposes',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'ports_mappings',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'custom_network_aliases',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'base_directory',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'publish_directory',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'health_check_enabled',
      ApplicationConfigFieldType.boolean,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'health_check_path',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'health_check_port',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'health_check_host',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'health_check_method',
      ApplicationConfigFieldType.dropdown,
      editable: true,
      options: ['GET', 'POST'],
    ),
    ApplicationConfigFieldDefinition(
      'health_check_return_code',
      ApplicationConfigFieldType.integer,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'health_check_scheme',
      ApplicationConfigFieldType.dropdown,
      editable: true,
      options: ['http', 'https'],
    ),
    ApplicationConfigFieldDefinition(
      'health_check_response_text',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'health_check_interval',
      ApplicationConfigFieldType.integer,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'health_check_timeout',
      ApplicationConfigFieldType.integer,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'health_check_retries',
      ApplicationConfigFieldType.integer,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'health_check_start_period',
      ApplicationConfigFieldType.integer,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'health_check_type',
      ApplicationConfigFieldType.text,
    ),
    ApplicationConfigFieldDefinition(
      'health_check_command',
      ApplicationConfigFieldType.text,
    ),
    ApplicationConfigFieldDefinition(
      'limits_memory',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'limits_memory_swap',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'limits_memory_swappiness',
      ApplicationConfigFieldType.integer,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'limits_memory_reservation',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'limits_cpus',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'limits_cpuset',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'limits_cpu_shares',
      ApplicationConfigFieldType.integer,
      editable: true,
    ),
    ApplicationConfigFieldDefinition('status', ApplicationConfigFieldType.text),
    ApplicationConfigFieldDefinition(
      'preview_url_template',
      ApplicationConfigFieldType.text,
    ),
    ApplicationConfigFieldDefinition(
      'destination_type',
      ApplicationConfigFieldType.text,
    ),
    ApplicationConfigFieldDefinition(
      'destination_id',
      ApplicationConfigFieldType.integer,
    ),
    ApplicationConfigFieldDefinition(
      'source_id',
      ApplicationConfigFieldType.integer,
    ),
    ApplicationConfigFieldDefinition(
      'private_key_id',
      ApplicationConfigFieldType.integer,
    ),
    ApplicationConfigFieldDefinition(
      'environment_id',
      ApplicationConfigFieldType.integer,
    ),
    ApplicationConfigFieldDefinition(
      'dockerfile',
      ApplicationConfigFieldType.encoded,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'dockerfile_location',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'custom_labels',
      ApplicationConfigFieldType.encoded,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'dockerfile_target_build',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'manual_webhook_secret_github',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'manual_webhook_secret_gitlab',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'manual_webhook_secret_bitbucket',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'manual_webhook_secret_gitea',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'docker_compose_location',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'docker_compose',
      ApplicationConfigFieldType.multiline,
    ),
    ApplicationConfigFieldDefinition(
      'docker_compose_raw',
      ApplicationConfigFieldType.multiline,
    ),
    ApplicationConfigFieldDefinition(
      'docker_compose_domains',
      ApplicationConfigFieldType.jsonArray,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'docker_compose_custom_start_command',
      ApplicationConfigFieldType.multiline,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'docker_compose_custom_build_command',
      ApplicationConfigFieldType.multiline,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'swarm_replicas',
      ApplicationConfigFieldType.integer,
    ),
    ApplicationConfigFieldDefinition(
      'swarm_placement_constraints',
      ApplicationConfigFieldType.text,
    ),
    ApplicationConfigFieldDefinition(
      'custom_docker_run_options',
      ApplicationConfigFieldType.multiline,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'post_deployment_command',
      ApplicationConfigFieldType.multiline,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'post_deployment_command_container',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'pre_deployment_command',
      ApplicationConfigFieldType.multiline,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'pre_deployment_command_container',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'watch_paths',
      ApplicationConfigFieldType.multiline,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'custom_healthcheck_found',
      ApplicationConfigFieldType.boolean,
    ),
    ApplicationConfigFieldDefinition(
      'redirect',
      ApplicationConfigFieldType.text,
      editable: true,
    ),
    ApplicationConfigFieldDefinition(
      'compose_parsing_version',
      ApplicationConfigFieldType.text,
    ),
    ApplicationConfigFieldDefinition(
      'custom_nginx_configuration',
      ApplicationConfigFieldType.multiline,
    ),
    ApplicationConfigFieldDefinition(
      'is_http_basic_auth_enabled',
      ApplicationConfigFieldType.boolean,
    ),
    ApplicationConfigFieldDefinition(
      'http_basic_auth_username',
      ApplicationConfigFieldType.text,
    ),
    ApplicationConfigFieldDefinition(
      'http_basic_auth_password',
      ApplicationConfigFieldType.text,
    ),
  ];

  static const List<ApplicationConfigFieldDefinition> patchOnlyDefinitions = [
    ApplicationConfigFieldDefinition(
      'project_uuid',
      ApplicationConfigFieldType.text,
      editable: true,
      patchOnly: true,
      hidden: true,
    ),
    ApplicationConfigFieldDefinition(
      'server_uuid',
      ApplicationConfigFieldType.text,
      editable: true,
      patchOnly: true,
      hidden: true,
    ),
    ApplicationConfigFieldDefinition(
      'environment_name',
      ApplicationConfigFieldType.text,
      editable: true,
      patchOnly: true,
      hidden: true,
    ),
    ApplicationConfigFieldDefinition(
      'github_app_uuid',
      ApplicationConfigFieldType.text,
      editable: true,
      patchOnly: true,
      hidden: true,
    ),
    ApplicationConfigFieldDefinition(
      'domains',
      ApplicationConfigFieldType.text,
      editable: true,
      patchOnly: true,
    ),
    // Picked once in the create wizard; Coolify keeps the network for the
    // life of the resource, so the app never offers to change it.
    ApplicationConfigFieldDefinition(
      'destination_uuid',
      ApplicationConfigFieldType.text,
      patchOnly: true,
      hidden: true,
    ),
    ApplicationConfigFieldDefinition(
      'is_static',
      ApplicationConfigFieldType.boolean,
      editable: true,
      patchOnly: true,
    ),
    ApplicationConfigFieldDefinition(
      'is_spa',
      ApplicationConfigFieldType.boolean,
      editable: true,
      patchOnly: true,
    ),
    ApplicationConfigFieldDefinition(
      'is_auto_deploy_enabled',
      ApplicationConfigFieldType.boolean,
      editable: true,
      patchOnly: true,
    ),
    ApplicationConfigFieldDefinition(
      'is_force_https_enabled',
      ApplicationConfigFieldType.boolean,
      editable: true,
      patchOnly: true,
    ),
    ApplicationConfigFieldDefinition(
      'instant_deploy',
      ApplicationConfigFieldType.boolean,
      editable: true,
      patchOnly: true,
    ),
    ApplicationConfigFieldDefinition(
      'use_build_server',
      ApplicationConfigFieldType.boolean,
      editable: true,
      patchOnly: true,
    ),
    ApplicationConfigFieldDefinition(
      'connect_to_docker_network',
      ApplicationConfigFieldType.boolean,
      editable: true,
      patchOnly: true,
    ),
    ApplicationConfigFieldDefinition(
      'force_domain_override',
      ApplicationConfigFieldType.boolean,
      editable: true,
      patchOnly: true,
    ),
    ApplicationConfigFieldDefinition(
      'is_container_label_escape_enabled',
      ApplicationConfigFieldType.boolean,
      editable: true,
      patchOnly: true,
    ),
    ApplicationConfigFieldDefinition(
      'is_preserve_repository_enabled',
      ApplicationConfigFieldType.boolean,
      editable: true,
      patchOnly: true,
    ),
  ];

  static List<ApplicationConfigFieldDefinition> get allDefinitions => [
    ...getFieldDefinitions,
    ...patchOnlyDefinitions,
  ];

  static const Set<String> _gitKeys = {
    'repository_project_id',
    'git_repository',
    'git_branch',
    'git_commit_sha',
    'git_full_url',
    'source_id',
    'github_app_uuid',
  };

  static const Set<String> _webhookKeys = {
    'manual_webhook_secret_github',
    'manual_webhook_secret_gitlab',
    'manual_webhook_secret_bitbucket',
    'manual_webhook_secret_gitea',
  };

  static const Set<String> _healthCheckKeys = {
    'health_check_enabled',
    'health_check_path',
    'health_check_port',
    'health_check_host',
    'health_check_method',
    'health_check_return_code',
    'health_check_scheme',
    'health_check_response_text',
    'health_check_interval',
    'health_check_timeout',
    'health_check_retries',
    'health_check_start_period',
    'health_check_type',
    'health_check_command',
    'custom_healthcheck_found',
  };

  static const Set<String> _limitsKeys = {
    'limits_memory',
    'limits_memory_swap',
    'limits_memory_swappiness',
    'limits_memory_reservation',
    'limits_cpus',
    'limits_cpuset',
    'limits_cpu_shares',
  };

  // Keys that belong to the General tab groups (excluded from Advanced).
  static const Set<String> _generalGroupKeys = {
    'name',
    'description',
    'build_pack',
    'domains',
    'redirect',
    'docker_registry_image_name',
    'docker_registry_image_tag',
    'base_directory',
    'publish_directory',
    'dockerfile_location',
    'dockerfile_target_build',
    'custom_docker_run_options',
    'use_build_server',
    'install_command',
    'build_command',
    'start_command',
    'ports_exposes',
    'ports_mappings',
    'custom_network_aliases',
    'dockerfile',
    'docker_compose_location',
    'docker_compose_domains',
    'docker_compose_custom_start_command',
    'docker_compose_custom_build_command',
    'is_static',
    'is_spa',
    'is_preserve_repository_enabled',
  };

  static const Set<String> _advancedKeys = {
    'static_image',
    'preview_url_template',
    'custom_labels',
    'docker_compose',
    'docker_compose_raw',
    'swarm_replicas',
    'swarm_placement_constraints',
    'post_deployment_command',
    'post_deployment_command_container',
    'pre_deployment_command',
    'pre_deployment_command_container',
    'watch_paths',
    'compose_parsing_version',
    'custom_nginx_configuration',
    'is_http_basic_auth_enabled',
    'http_basic_auth_username',
    'http_basic_auth_password',
    'is_auto_deploy_enabled',
    'is_force_https_enabled',
    'instant_deploy',
    'connect_to_docker_network',
    'force_domain_override',
    'is_container_label_escape_enabled',
  };

  static List<ApplicationConfigFieldDefinition> get generalFields =>
      allDefinitions
          .where(
            (field) =>
                !_gitKeys.contains(field.key) &&
                !_webhookKeys.contains(field.key) &&
                !_healthCheckKeys.contains(field.key) &&
                !_advancedKeys.contains(field.key) &&
                !_limitsKeys.contains(field.key) &&
                !_generalGroupKeys.contains(field.key),
          )
          .toList();

  static ApplicationConfigFieldDefinition _def(String key) =>
      allDefinitions.firstWhere((f) => f.key == key);

  static List<ApplicationConfigFieldGroup> get generalGroups => [
    ApplicationConfigFieldGroup(fields: [
      _def('name'),
      _def('description'),
      _def('build_pack'),
      _def('domains'),
      _def('redirect'),
    ]),
    ApplicationConfigFieldGroup(title: 'Docker Registry', fields: [
      _def('docker_registry_image_name'),
      _def('docker_registry_image_tag'),
    ]),
    ApplicationConfigFieldGroup(title: 'Build', fields: [
      _def('is_static'),
      _def('is_spa'),
      _def('base_directory'),
      _def('publish_directory'),
      _def('dockerfile'),
      _def('dockerfile_location'),
      _def('dockerfile_target_build'),
      _def('custom_docker_run_options'),
      _def('install_command'),
      _def('build_command'),
      _def('start_command'),
      _def('use_build_server'),
      _def('docker_compose_location'),
      _def('docker_compose_custom_build_command'),
      _def('docker_compose_custom_start_command'),
      _def('is_preserve_repository_enabled'),
    ]),
    ApplicationConfigFieldGroup(title: 'Domains per service', fields: [
      _def('docker_compose_domains'),
    ]),
    ApplicationConfigFieldGroup(title: 'Network', fields: [
      _def('ports_exposes'),
      _def('ports_mappings'),
      _def('custom_network_aliases'),
    ]),
  ];

  static List<ApplicationConfigFieldDefinition> get limitsFields =>
      _filterByKeys(_limitsKeys);

  static List<ApplicationConfigFieldDefinition> get gitFields =>
      _filterByKeys(_gitKeys);

  static List<ApplicationConfigFieldDefinition> get webhookFields =>
      _filterByKeys(_webhookKeys);

  static List<ApplicationConfigFieldDefinition> get healthCheckFields =>
      _filterByKeys(_healthCheckKeys);

  static List<ApplicationConfigFieldDefinition> get advancedFields =>
      _filterByKeys(_advancedKeys);

  static List<ApplicationConfigFieldDefinition> _filterByKeys(
    Set<String> keys,
  ) {
    return allDefinitions.where((field) => keys.contains(field.key)).toList();
  }

  /// Fields `PATCH` takes under another name than `GET` answers.
  ///
  /// The switches are in the `settings` of the application. `instant_deploy`
  /// and `force_domain_override` are not there: they only apply to the one
  /// request that carries them, so they always start off.
  static Object? _patchOnlyValue(String key, Map<String, dynamic> raw) {
    final settings = raw['settings'];
    return switch (key) {
      'domains' => raw['fqdn'],
      'use_build_server' =>
        settings is Map ? settings['is_build_server_enabled'] : null,
      _ => settings is Map ? settings[key] : null,
    };
  }

  static Object? _value(
    ApplicationConfigFieldDefinition field,
    Map<String, dynamic> raw,
  ) => field.patchOnly ? _patchOnlyValue(field.key, raw) : raw[field.key];

  static String readText(
    ApplicationConfigFieldDefinition field,
    Map<String, dynamic> raw,
  ) {
    final value = field.key == 'docker_compose_domains'
        ? readComposeDomains(raw)
        : _value(field, raw);

    if (field.key == 'docker_compose_domains') return jsonEncode(value);
    if (value is List || value is Map) {
      return const JsonEncoder.withIndent('  ').convert(value);
    }

    final text = stringValue(value);
    // Unlike the Dockerfile, Coolify also stores and answers these encoded.
    if (field.key == 'custom_labels') return _decoded(text);
    if (field.type == ApplicationConfigFieldType.jsonArray) {
      if (text.isEmpty || text == 'string') {
        return '[]';
      }
      if (text.trimLeft().startsWith('[')) {
        return text;
      }
    }

    return text;
  }

  static bool readBool(
    ApplicationConfigFieldDefinition field,
    Map<String, dynamic> raw,
  ) {
    final value = _value(field, raw);

    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1';
    }

    return false;
  }

  static String stringValue(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return '$value';
  }

  /// [text] decoded, or as it is when it is not base64.
  static String _decoded(String text) {
    try {
      return utf8.decode(base64Decode(text));
    } on FormatException {
      return text;
    }
  }
}
