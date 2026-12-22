/// What Coolify's web UI calls the settings the API names in snake_case.
///
/// Coolify decides the wording. A setting that is missing here falls back to
/// its key, which is rarely what Coolify calls it, so a test asks for an entry
/// for each one the app shows.
library;

const coolifyLabels = <String, String>{
  'name': 'Name',
  'description': 'Description',
  'image': 'Image',

  // Application: General
  'build_pack': 'Build strategy',
  'is_static': 'Site type',
  'is_spa': 'Site type',
  'base_directory': 'Base directory',
  'publish_directory': 'Publish directory',
  'install_command': 'Install command',
  'build_command': 'Build command',
  'start_command': 'Start command',
  'watch_paths': 'Watch paths',
  'dockerfile': 'Dockerfile',
  'dockerfile_location': 'Dockerfile location',
  'dockerfile_target_build': 'Docker build stage target',
  'docker_compose_location': 'Docker compose location',
  'docker_compose_custom_build_command': 'Custom build command',
  'docker_compose_custom_start_command': 'Custom start command',
  'is_preserve_repository_enabled': 'Preserve repository during deployment',
  'use_build_server': 'Builder selection',
  'docker_registry_image_name': 'Image',
  'docker_registry_image_tag': 'Tag',
  'pre_deployment_command': 'Pre-deployment',
  'pre_deployment_command_container': 'Container name',
  'post_deployment_command': 'Post-deployment',
  'post_deployment_command_container': 'Container name',
  'custom_nginx_configuration': 'Custom Nginx configuration',
  'ports_exposes': 'Ports exposes',
  'ports_mappings': 'Port mappings',
  'custom_network_aliases': 'Network aliases',
  'custom_docker_run_options': 'Custom Docker options',
  'custom_labels': 'Labels',
  'is_container_label_escape_enabled': 'Special characters',

  // Application: Domains
  'domains': 'Domains',
  'docker_compose_domains': 'Domains',
  'redirect': 'www redirect',
  'is_force_https_enabled': 'Redirect HTTP to HTTPS',

  // Application: Advanced
  'is_auto_deploy_enabled': 'Auto deploy',
  'connect_to_docker_network': 'Predefined network',

  // Application: Git Source and Webhooks. Coolify has one card per provider,
  // each with a "Webhook secret".
  'git_repository': 'Repository',
  'git_branch': 'Branch',
  'git_commit_sha': 'Commit SHA',
  'manual_webhook_secret_github': 'Webhook secret (GitHub)',
  'manual_webhook_secret_gitlab': 'Webhook secret (GitLab)',
  'manual_webhook_secret_bitbucket': 'Webhook secret (Bitbucket)',
  'manual_webhook_secret_gitea': 'Webhook secret (Gitea)',

  // Healthcheck
  'health_check_enabled': 'Enabled',
  'health_check_method': 'Method',
  'health_check_scheme': 'Scheme',
  'health_check_host': 'Host',
  'health_check_port': 'Port',
  'health_check_path': 'Path',
  'health_check_return_code': 'Expected code',
  'health_check_response_text': 'Expected response text',
  'health_check_interval': 'Interval (seconds)',
  'health_check_timeout': 'Timeout (seconds)',
  'health_check_retries': 'Retries',
  'health_check_start_period': 'Start period (seconds)',

  // Resource Limits
  'limits_cpus': 'CPU limit',
  'limits_cpuset': 'CPU set',
  'limits_cpu_shares': 'CPU weight',
  'limits_memory_reservation': 'Memory reservation',
  'limits_memory': 'Memory limit',
  'limits_memory_swap': 'Memory and swap limit',
  'limits_memory_swappiness': 'Swappiness',

  // Databases
  'is_public': 'Access',
  'public_port': 'Public port',
  'public_port_timeout': 'Proxy timeout',
  'postgres_user': 'Username',
  'postgres_password': 'Password',
  'postgres_db': 'Initial database',
  'postgres_initdb_args': 'Initial database arguments',
  'postgres_host_auth_method': 'Host authentication method',
  'postgres_conf': 'Custom PostgreSQL configuration',
  'clickhouse_admin_user': 'Username',
  'clickhouse_admin_password': 'Password',
  'dragonfly_password': 'Password',
  'redis_password': 'Password',
  'redis_conf': 'Custom Redis / Valkey configuration',
  'keydb_password': 'Password',
  'keydb_conf': 'Custom KeyDB configuration',
  'mariadb_root_password': 'Root password',
  'mariadb_user': 'Normal user',
  'mariadb_password': 'Normal user password',
  'mariadb_database': 'Initial database',
  'mariadb_conf': 'Custom MariaDB configuration',
  'mysql_root_password': 'Root password',
  'mysql_user': 'Normal user',
  'mysql_password': 'Normal user password',
  'mysql_database': 'Initial database',
  'mysql_conf': 'Custom MySQL configuration',
  'mongo_initdb_root_username': 'Username',
  'mongo_initdb_root_password': 'Password',
  'mongo_initdb_database': 'Database',
  'mongo_conf': 'Custom MongoDB configuration',
  'sqlite_databases': 'File names',
};

/// Settings that are on or off for the API, but a choice of two in Coolify.
const coolifyChoices = <String, List<(bool, String)>>{
  'use_build_server': [
    (false, 'Deployment server'),
    (true, 'Available build server (auto-select)'),
  ],
  'is_container_label_escape_enabled': [
    (true, r'Escape special characters ($ becomes $$)'),
    (false, 'Keep unescaped (allow env variables)'),
  ],
  'is_force_https_enabled': [(true, 'Enabled'), (false, 'Disabled')],
  'is_auto_deploy_enabled': [
    (true, 'Deploy on push (webhooks)'),
    (false, 'Manual deployments only'),
  ],
  'connect_to_docker_network': [
    (false, 'Use the stack network only'),
    (true, 'Connect to the predefined Coolify network'),
  ],
  'is_public': [(false, 'Private'), (true, 'Public through TCP proxy')],
};

/// The name of a setting, for its field and for errors about it.
String labelFor(String key) {
  if (coolifyLabels[key] case final label?) return label;
  final words = key.replaceAll('_', ' ').trim();
  if (words.isEmpty) return key;
  return '${words[0].toUpperCase()}${words.substring(1)}';
}
