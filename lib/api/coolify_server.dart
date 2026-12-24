import 'api_changes.g.dart';

/// A Coolify version such as `4.7.12` or `4.8.0-rc.2`.
class CoolifyVersion implements Comparable<CoolifyVersion> {
  const CoolifyVersion(this.major, this.minor, this.patch, [this.suffix = '']);

  /// Null when [text] is no version.
  static CoolifyVersion? tryParse(String text) {
    final match = RegExp(
      r'^v?(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.-]+))?$',
    ).firstMatch(text.trim());
    if (match == null) return null;
    return CoolifyVersion(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
      match[4] ?? '',
    );
  }

  static CoolifyVersion parse(String text) =>
      tryParse(text) ?? (throw FormatException('Not a version', text));

  final int major;
  final int minor;
  final int patch;

  /// `rc.2` of `4.8.0-rc.2`.
  final String suffix;

  /// Before the release itself. Any other suffix marks a build of it, as
  /// forks use them.
  bool get isPrerelease =>
      RegExp(r'^(alpha|beta|rc|nightly|dev)\b').hasMatch(suffix);

  @override
  int compareTo(CoolifyVersion other) {
    for (final (a, b) in [
      (major, other.major),
      (minor, other.minor),
      (patch, other.patch),
      (isPrerelease ? 0 : 1, other.isPrerelease ? 0 : 1),
    ]) {
      if (a != b) return a.compareTo(b);
    }
    if (!isPrerelease) return 0;
    // alpha, beta and rc sort by name; their numbers do not (rc.10, rc.9).
    final (name, number) = _prerelease;
    final (otherName, otherNumber) = other._prerelease;
    final byName = name.compareTo(otherName);
    return byName != 0 ? byName : number.compareTo(otherNumber);
  }

  (String, int) get _prerelease {
    final parts = suffix.split('.');
    return (parts.first, parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0);
  }

  bool operator <(CoolifyVersion other) => compareTo(other) < 0;
  bool operator >(CoolifyVersion other) => compareTo(other) > 0;
  bool operator >=(CoolifyVersion other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is CoolifyVersion && compareTo(other) == 0;

  @override
  int get hashCode =>
      Object.hash(major, minor, patch, isPrerelease ? suffix : '');

  @override
  String toString() =>
      '$major.$minor.$patch${suffix.isEmpty ? '' : '-$suffix'}';
}

/// What the connected Coolify can do, going by its version.
class CoolifyServer {
  const CoolifyServer(this.version);

  final CoolifyVersion version;

  /// The first version the app works with.
  static final oldest = CoolifyVersion.parse(knownReleases.first);

  /// The last version the app knows.
  static final newest = CoolifyVersion.parse(knownReleases.last);

  bool get isTooOld => version < oldest;

  /// The app then treats it like [newest].
  bool get isNewerThanKnown => version > newest;

  /// Whether the server has an endpoint, such as `GET` and
  /// `/servers/{uuid}/destinations`; the path may also hold real values.
  bool has(String method, String path) =>
      whyNot(method, path, const []) == null;

  /// Whether that endpoint takes [field] in its body, or `?name` as a query
  /// parameter.
  bool takes(String method, String path, String field) =>
      whyNot(method, path, [field]) == null;

  /// Whether that endpoint refuses a body without [field]. Only for what the
  /// known releases disagree on; false otherwise.
  bool requires(String method, String path, String field) {
    final when = _find(requiredChanges, method, path)?[field];
    return when != null && _isWithin(when);
  }

  /// What keeps the server from understanding a request with [fields] in its
  /// body or, as `?name`, in its query; null when it does. Only what the specs tell apart is known here:
  /// a field in none of them counts as understood.
  UnsupportedByServerException? whyNot(
    String method,
    String path,
    Iterable<String> fields,
  ) {
    UnsupportedByServerException? check(String what, (String?, String?)? when) {
      if (when == null || _isWithin(when)) return null;
      return UnsupportedByServerException(what, version, when);
    }

    final endpoint = _find(endpointChanges, method, path);
    if (check('$method $path', endpoint) case final problem?) return problem;
    final changed = _find(fieldChanges, method, path);
    if (changed == null) return null;
    for (final field in fields) {
      if (check('"$field"', changed[field]) case final problem?) return problem;
    }
    return null;
  }

  bool _isWithin((String?, String?) when) {
    final (since, until) = when;
    return (since == null || version >= CoolifyVersion.parse(since)) &&
        (until == null || version < CoolifyVersion.parse(until));
  }

  /// The entry for a path. A literal segment wins over a parameter, as in
  /// Coolify's router.
  static T? _find<T>(Map<String, T> table, String method, String path) {
    final wanted = path.split('/');
    T? found;
    var fewest = wanted.length + 1;
    for (final MapEntry(:key, :value) in table.entries) {
      if (!key.startsWith('$method ')) continue;
      final segments = key.substring(method.length + 1).split('/');
      if (segments.length != wanted.length) continue;
      var parameters = 0;
      var matches = true;
      for (final (i, segment) in segments.indexed) {
        if (segment == '{}') {
          parameters++;
        } else if (segment != wanted[i]) {
          matches = false;
          break;
        }
      }
      if (matches && parameters < fewest) {
        found = value;
        fewest = parameters;
      }
    }
    return found;
  }
}

/// A request the connected Coolify does not understand. It was not sent.
class UnsupportedByServerException implements Exception {
  const UnsupportedByServerException(this.what, this.version, this._when);

  final String what;
  final CoolifyVersion version;
  final (String?, String?) _when;

  @override
  String toString() {
    final (since, until) = _when;
    final needs = since != null && version < CoolifyVersion.parse(since)
        ? 'needs Coolify $since'
        : 'is gone since Coolify $until';
    return '$what $needs. This server runs $version.';
  }
}

enum CoolifyConnectProblem {
  unreachable('Connection failed'),
  invalidToken('Invalid API token'),

  /// The token may not read, or the API is turned off.
  forbidden('No access to the API'),
  notCoolify('No Coolify found'),
  tooOld('Coolify is too old');

  const CoolifyConnectProblem(this.title);

  final String title;
}

/// The headline for a failed connection to the instance.
String connectErrorTitle(Object error) =>
    (error is CoolifyConnectException
            ? error.problem
            : CoolifyConnectProblem.unreachable)
        .title;

/// Why there is no connection to a Coolify server.
class CoolifyConnectException implements Exception {
  const CoolifyConnectException(this.problem, this.message);

  final CoolifyConnectProblem problem;
  final String message;

  @override
  String toString() => message;
}
