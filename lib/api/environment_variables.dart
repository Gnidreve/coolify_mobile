import 'api_support.dart';
import 'resource_owner.dart';

/// Where environment variables live: on one resource, or shared by everything
/// in a team, project, environment or on a server.
class VariableScope {
  VariableScope.resource(ResourceOwner owner)
    : path = '/${owner.kind.path}/${owner.uuid}/envs',
      sharedBy = null,
      hasStages = owner.kind == OwnerKind.application;

  const VariableScope._shared(this.path, String this.sharedBy)
    : hasStages = false;

  static const team = VariableScope._shared('/team/envs', 'team');

  const VariableScope.project(String uuid)
    : this._shared('/projects/$uuid/envs', 'project');

  const VariableScope.environment(String project, String uuid)
    : this._shared('/projects/$project/environments/$uuid/envs', 'environment');

  const VariableScope.server(String uuid)
    : this._shared('/servers/$uuid/envs', 'server');

  final String path;

  /// `team`, `project`, `environment` or `server`; null for a resource.
  final String? sharedBy;

  /// Whether they are for the build, for the container or for both, and
  /// separate for preview deployments. Only applications have that.
  final bool hasStages;

  bool get isShared => sharedBy != null;

  /// How the variables of a resource refer to the shared one named [key].
  String reference(String key) => '{{$sharedBy.$key}}';

  /// Written by Coolify, which does not let anyone edit these: from the
  /// domains of a resource, or about a server.
  bool manages(String key) => switch (sharedBy) {
    null => const [
      'SERVICE_FQDN',
      'SERVICE_URL',
      'SERVICE_NAME',
    ].any(key.startsWith),
    'server' => const [
      'COOLIFY_SERVER_UUID',
      'COOLIFY_SERVER_NAME',
    ].contains(key),
    _ => false,
  };
}

/// An environment variable as the API answers it. Read by hand: a missing
/// value and an empty one are not the same, which the generated model hides.
class EnvVariable {
  const EnvVariable(this.raw);

  final JsonMap raw;

  String get uuid => '${raw['uuid'] ?? ''}';

  /// What a shared variable has instead of a [uuid].
  String get id => '${raw['id'] ?? ''}';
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
}
