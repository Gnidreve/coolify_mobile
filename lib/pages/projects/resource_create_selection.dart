/// What the create wizard picked before the form opens.
///
/// Server and destination (the Docker network) are fixed once a resource
/// exists, so they are chosen here and never shown as fields again.
class ResourcePlacement {
  const ResourcePlacement({
    required this.serverUuid,
    required this.serverName,
    required this.destinationUuid,
    required this.destinationName,
    required this.network,
  });

  final String serverUuid;
  final String serverName;
  final String destinationUuid;
  final String destinationName;
  final String network;
}

/// The git source picked in the wizard, if the resource type has one.
class ApplicationSource {
  const ApplicationSource({
    this.githubAppUuid,
    this.githubAppId,
    this.githubAppName,
    this.repository,
    this.defaultBranch,
    this.privateKeyUuid,
    this.privateKeyName,
    this.giteaAppUuid,
    this.giteaAppName,
  });

  final String? githubAppUuid;

  /// `/github-apps/{id}/repositories/...` takes the numeric id.
  final int? githubAppId;
  final String? githubAppName;

  /// `owner/name` of a GitHub repository.
  final String? repository;
  final String? defaultBranch;

  final String? privateKeyUuid;
  final String? privateKeyName;

  final String? giteaAppUuid;
  final String? giteaAppName;
}

/// A repository a GitHub App installation can access.
class GithubRepository {
  const GithubRepository({
    required this.fullName,
    this.description,
    this.isPrivate = false,
    this.defaultBranch,
  });

  final String fullName;
  final String? description;
  final bool isPrivate;
  final String? defaultBranch;

  /// Reads one entry of `GET /github-apps/{id}/repositories`, which passes
  /// GitHub's repository objects through.
  static GithubRepository? fromJson(Object? json) {
    if (json is! Map) return null;
    final fullName = json['full_name'];
    if (fullName is! String || fullName.isEmpty) return null;
    final description = json['description'];
    final branch = json['default_branch'];
    return GithubRepository(
      fullName: fullName,
      description: description is String && description.isNotEmpty
          ? description
          : null,
      isPrivate: json['private'] == true,
      defaultBranch: branch is String && branch.isNotEmpty ? branch : null,
    );
  }
}
