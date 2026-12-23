import 'api_support.dart';

/// The ways to mount something into a container, as Coolify names them.
enum StorageKind {
  volume('Volume'),
  file('File'),
  hostFile('Host file'),
  directory('Directory');

  const StorageKind(this.label);

  final String label;

  /// What Coolify calls the mount of one.
  String get mountLabel => '$label mount';
}

/// A mount as the API answers it.
class StorageMount {
  const StorageMount(this.raw, {required this.isVolume});

  final JsonMap raw;

  /// The API keeps volumes and files apart, with different fields.
  final bool isVolume;

  /// What the API calls the two.
  String get type => isVolume ? 'persistent' : 'file';

  StorageKind get kind => isVolume
      ? StorageKind.volume
      : raw['is_directory'] == true
      ? StorageKind.directory
      : raw['is_host_file'] == true
      ? StorageKind.hostFile
      : StorageKind.file;

  String get uuid => '${raw['uuid'] ?? ''}';
  String get mountPath => '${raw['mount_path'] ?? ''}';

  /// The volume's name, or the path on the server.
  String get source => '${raw[isVolume ? 'name' : 'fs_path'] ?? ''}';

  /// Preview deployments get a copy of their own.
  bool get hasPreviewSuffix => raw['is_preview_suffix_enabled'] == true;

  /// The container of a service it belongs to.
  String get containerUuid => '${raw['resource_uuid'] ?? ''}';

  /// Null when the token may not read it (`read:sensitive`).
  String? get content =>
      raw.containsKey('content') ? '${raw['content'] ?? ''}' : null;

  /// Coolify then has a placeholder instead of the content.
  bool get isBinary => raw['is_binary'] == true;
  bool get isTooLarge => raw['is_too_large'] == true;

  /// Overwritten from the repository with every deployment.
  bool get isFromGit => raw['is_based_on_git'] == true;
}
