import 'api_support.dart';

/// What an environment variable belongs to.
enum EnvOwnerKind {
  application('applications'),
  database('databases'),
  service('services');

  const EnvOwnerKind(this.path);

  final String path;
}

typedef EnvOwner = ({EnvOwnerKind kind, String uuid});

/// An environment variable as the API answers it. Read by hand: a missing
/// value and an empty one are not the same, which the generated model hides.
class EnvVariable {
  const EnvVariable(this.raw);

  final JsonMap raw;

  String get uuid => '${raw['uuid'] ?? ''}';
  String get key => '${raw['key'] ?? ''}';
  String get comment => '${raw['comment'] ?? ''}';

  /// Null when the API does not tell it, see [isLocked].
  String? get value =>
      !isLocked && raw.containsKey('value') ? '${raw['value'] ?? ''}' : null;

  /// Locked for good: the value can be replaced but never read again.
  bool get isLocked => raw['is_shown_once'] == true;
  bool get isPreview => raw['is_preview'] == true;
  bool get isLiteral => raw['is_literal'] == true;
  bool get isMultiline => raw['is_multiline'] == true;
  bool get isBuildtime => raw['is_buildtime'] == true;
  bool get isRuntime => raw['is_runtime'] == true;

  /// Required by the compose file and still empty.
  bool get isMissing => raw['is_really_required'] == true;

  /// Written by Coolify from the domains; it does not let anyone edit these.
  bool get isManaged =>
      const ['SERVICE_FQDN', 'SERVICE_URL', 'SERVICE_NAME'].any(key.startsWith);
}
