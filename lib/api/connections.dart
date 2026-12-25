import 'api_support.dart';

String _text(Object? value) => '${value ?? ''}'.trim();

/// The registries a server is logged in to, or needs a login for.
class RegistryLogins {
  const RegistryLogins(this.raw);

  final JsonMap raw;

  /// Why the logins could not be read; the list then only has the registries
  /// that resources use.
  String? get error => raw['error'] as String?;

  List<RegistryLogin> get registries => [
    for (final row in raw['registries'] as List? ?? const [])
      RegistryLogin(JsonMap.from(row as Map)),
  ];
}

class RegistryLogin {
  const RegistryLogin(this.raw);

  final JsonMap raw;

  String get registry => _text(raw['registry']);
  String get username => _text(raw['username']);
  bool get isLoggedIn => raw['logged_in'] == true;

  /// Set up on the server itself, not with `docker login`.
  bool get isCredentialHelper => raw['source'] == 'credHelpers';

  /// The names of the resources that pull from it.
  List<String> get usedBy => [
    for (final user in raw['used_by'] as List? ?? const [])
      _text((user as Map)['name']),
  ];
}

enum IntegrationProvider {
  cloudflare('Cloudflare'),
  doppler('Doppler'),
  infisical('Infisical'),
  vault('HashiCorp Vault');

  const IntegrationProvider(this.label);

  final String label;
}

/// The credentials of another provider: for DNS, or as a secret manager. The
/// API returns neither the token nor the address of the provider.
class ProviderToken {
  const ProviderToken(this.raw);

  final JsonMap raw;

  String get uuid => _text(raw['uuid']);
  String get name => _text(raw['name']);

  /// Null for one this app does not know.
  IntegrationProvider? get provider =>
      IntegrationProvider.values.asNameMap()[raw['provider']];
  String get providerLabel => provider?.label ?? _text(raw['provider']);

  bool get hasTunnel =>
      (raw['capabilities'] as List? ?? const []).contains('tunnel');
  bool get automaticDns => raw['automatic_dns'] == true;
  bool get proxiedDns => raw['proxied_dns'] == true;
  int get domains => raw['dns_zones_count'] as int? ?? 0;
}

enum GitProvider {
  github('GitHub', 'github-apps'),
  gitlab('GitLab', 'gitlab-apps'),
  gitea('Gitea / Forgejo', 'gitea-apps');

  const GitProvider(this.label, this.path);

  final String label;
  final String path;

  /// Coolify has no endpoint to change or delete a Gitea source.
  bool get isEditable => this != gitea;
}

/// An app at a Git provider through which Coolify reads repositories.
class GitSource {
  const GitSource(this.provider, this.raw);

  final GitProvider provider;
  final JsonMap raw;

  int get id => raw['id'] as int;
  String get name => _text(raw['name']);
  String get htmlUrl => _text(raw['html_url']);
  String get customUser => _text(raw['custom_user']);
  String get customPort => _text(raw['custom_port']);
  bool get isPublic => raw['is_public'] == true;
  bool get isSystemWide => raw['is_system_wide'] == true;

  /// The field for the organization, which GitLab calls a group.
  String get ownerField =>
      provider == GitProvider.gitlab ? 'group_name' : 'organization';
  String get owner => _text(raw[ownerField]);

  /// Null for GitLab, where the API does not tell.
  bool? get isConnected => switch (provider) {
    GitProvider.github =>
      raw['app_id'] != null && raw['installation_id'] != null,
    GitProvider.gitlab => null,
    GitProvider.gitea => raw['is_connected'] as bool?,
  };
}

class TeamDetails {
  const TeamDetails(this.raw);

  final JsonMap raw;

  String get name => _text(raw['name']);
  String get description => _text(raw['description']);
}

class TeamMember {
  const TeamMember(this.raw);

  final JsonMap raw;

  String get name => _text(raw['name']);
  String get email => _text(raw['email']);

  /// Null when the token may not see it.
  bool? get hasTwoFactor => raw.containsKey('two_factor_confirmed_at')
      ? raw['two_factor_confirmed_at'] != null
      : null;
}
