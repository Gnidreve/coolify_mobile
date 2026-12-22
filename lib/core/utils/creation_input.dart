/// What the create forms accept beyond the plain field values, read the way
/// Coolify's own forms read it.
library;

/// A Docker image as Coolify stores it: the name, and a tag or a digest.
class DockerImageReference {
  const DockerImageReference(this.name, {this.tag = '', this.digest = ''});

  /// Splits a pasted reference such as `ghcr.io/user/app:v1.2.3` or
  /// `nginx:stable@sha256:…`. A digest wins over a tag.
  factory DockerImageReference.parse(String input) {
    var name = input.trim();
    var digest = '';
    final pinned = RegExp(
      r'^(.+)@sha256:([a-f0-9]{64})$',
      caseSensitive: false,
    ).firstMatch(name);
    if (pinned != null) {
      name = pinned.group(1)!;
      digest = pinned.group(2)!;
    }
    // A colon before the last slash is the port of the registry.
    final colon = name.indexOf(':', name.lastIndexOf('/') + 1);
    if (colon < 0) return DockerImageReference(name, digest: digest);
    return DockerImageReference(
      name.substring(0, colon),
      tag: digest.isEmpty ? name.substring(colon + 1) : '',
      digest: digest,
    );
  }

  final String name;
  final String tag;
  final String digest;
}

/// The 64 characters of a digest, without the `sha256:` it may be pasted
/// with; null when it is none.
String? normalizeDigest(String input) {
  final digest = input.trim().replaceFirst(
    RegExp('^sha256:', caseSensitive: false),
    '',
  );
  return RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(digest) ? digest : null;
}

/// A repository link copied from the browser, taken apart.
class RepositoryLink {
  const RepositoryLink(this.url, {this.branch, this.baseDirectory});

  /// Reads `https://github.com/owner/repo/tree/main/apps/web`.
  ///
  /// Coolify asks GitHub which part after `tree/` is the branch. Its API does
  /// not offer that, so the first segment is taken: a branch with a slash in
  /// its name has to be corrected in the form.
  factory RepositoryLink.parse(String input) {
    final url = input.trim();
    final match = RegExp(
      r'^(https?://[^/]+/[^/]+/[^/]+)/tree/([^/?#]+)(/[^?#]*)?',
    ).firstMatch(url);
    if (match == null) return RepositoryLink(url);
    return RepositoryLink(
      match.group(1)!,
      branch: Uri.decodeComponent(match.group(2)!),
      baseDirectory: normalizeDirectory(match.group(3) ?? ''),
    );
  }

  final String url;
  final String? branch;
  final String? baseDirectory;
}

/// Why [url] cannot be a public repository, or null.
String? publicRepositoryError(String url) {
  final uri = Uri.tryParse(url.trim());
  final segments = uri?.pathSegments.where((part) => part.isNotEmpty).length;
  if (uri == null ||
      !(uri.isScheme('https') || uri.isScheme('http')) ||
      uri.host.isEmpty ||
      segments! < 1) {
    return 'Enter the HTTPS URL of the repository, such as '
        'https://github.com/owner/repository.';
  }
  return null;
}

/// `apps/web/` becomes `/apps/web`, nothing becomes `/`.
String normalizeDirectory(String path) =>
    '/${path.trim().replaceAll(RegExp(r'^/+|/+$'), '')}';
