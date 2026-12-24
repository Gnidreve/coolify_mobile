import 'api_support.dart';

/// The protocol of a [BackupStorage].
enum BackupStorageType {
  s3('S3'),
  sftp('SFTP'),
  ftps('FTPS'),
  webdav('WebDAV');

  const BackupStorageType(this.label);

  final String label;

  /// Set up with a host, a port and a directory instead of a URL.
  bool get isServer => this == sftp || this == ftps;
}

/// Where Coolify stores backups outside of its servers. The API calls all of
/// them "S3 storages", also the ones that speak another protocol.
class BackupStorage {
  const BackupStorage(this.raw);

  final JsonMap raw;

  String get uuid => '${raw['uuid'] ?? ''}';
  String get name => '${raw['name'] ?? ''}';
  String get description => '${raw['description'] ?? ''}'.trim();
  String get endpoint => '${raw['endpoint'] ?? ''}';
  String get privateKeyUuid => '${raw['private_key_uuid'] ?? ''}';

  /// Whether the last check of the connection worked.
  bool get isUsable => raw['is_usable'] == true;

  /// False when the token may not read it (`read:sensitive`).
  bool get hasKey => raw.containsKey('key');

  BackupStorageType get type =>
      BackupStorageType.values.asNameMap()['${raw['type']}'] ??
      BackupStorageType.s3;

  /// As Coolify describes a storage without a description of its own.
  String get kind => type == BackupStorageType.s3
      ? 'S3-compatible storage'
      : '${type.label} storage';
}

/// The URL of an SFTP or FTPS server, built as Coolify's own form does.
String serverEndpoint(
  BackupStorageType type, {
  required String host,
  String port = '',
  String directory = '',
}) {
  var name = host.trim();
  if (name.contains(':') && !name.startsWith('[')) name = '[$name]';
  final path = directory
      .trim()
      .split('/')
      .where((segment) => segment.isNotEmpty)
      .map(Uri.encodeComponent)
      .join('/');
  return '${type.name}://$name'
      '${port.trim().isEmpty ? '' : ':${port.trim()}'}'
      '${path.isEmpty ? '' : '/$path'}';
}

/// The reverse of [serverEndpoint].
({String host, String port, String directory}) splitServerEndpoint(
  String endpoint,
) {
  final uri = Uri.tryParse(endpoint);
  if (uri == null) return (host: endpoint, port: '', directory: '');
  return (
    host: uri.host,
    port: uri.hasPort ? '${uri.port}' : '',
    directory: uri.pathSegments.where((s) => s.isNotEmpty).join('/'),
  );
}
