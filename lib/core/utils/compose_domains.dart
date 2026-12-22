/// The domains per service of a Docker Compose application.
///
/// Coolify answers `{"web": {"domain": "…"}}`, usually as a string, and takes
/// `[{"name": "web", "domain": "…"}]`. What it takes replaces everything it
/// has, and names that are not in the compose file are dropped without an
/// error, so every edit has to carry all services along under their real name.
library;

import 'dart:convert';

import 'package:yaml/yaml.dart';

typedef ComposeEntry = Map<String, Object?>;

/// Images Coolify takes for a database; those services get no domain.
const _databaseImages = {
  'mariadb', 'mongodb', 'redis', 'mysql', 'mysql-server', 'postgis', //
  'postgres', 'postgresql', 'mongo', 'memcached', 'couchdb', 'neo4j',
  'influxdb', 'clickhouse-server', 'timescaledb', 'timescaledb-ha', 'pgvector',
};

/// The services in [composeFile] with their image, or null when it cannot be
/// read.
Map<String, String?>? _services(Object? composeFile) {
  if (composeFile is! String || composeFile.trim().isEmpty) return null;
  try {
    final document = loadYaml(composeFile);
    final services = document is Map ? document['services'] : null;
    if (services is! Map) return null;
    return {
      for (final MapEntry(:key, :value) in services.entries)
        '$key': value is Map ? value['image']?.toString() : null,
    };
  } on YamlException {
    return null;
  }
}

bool _isDatabase(String? image) =>
    image != null &&
    _databaseImages.contains(image.split(':').first.split('/').last);

String _normalized(String name) => name.replaceAll(RegExp('[-.]'), '_');

/// The domains in [raw], an application as the API answers it, in the form the
/// API takes.
List<ComposeEntry> readComposeDomains(Map<String, dynamic> raw) {
  var domains = raw['docker_compose_domains'];
  if (domains is String) domains = _decode(domains);
  if (domains is List) {
    return [
      for (final item in domains)
        if (item is Map) ComposeEntry.from(item),
    ];
  }
  if (domains is! Map) return [];

  final names = _services(raw['docker_compose_raw'])?.keys ?? const [];
  // Older versions stored `my-app` as `my_app`, which the API drops.
  String realName(String key) {
    if (names.contains(key)) return key;
    final matches = names.where((n) => _normalized(n) == _normalized(key));
    return matches.length == 1 ? matches.first : key;
  }

  final entries = <String, ComposeEntry>{};
  for (final MapEntry(:key, :value) in domains.entries) {
    final name = realName('$key');
    final domain = '${(value is Map ? value['domain'] : value) ?? ''}';
    final redirect = value is Map ? value['redirect'] : null;
    final known = entries[name];
    if (known != null && (domain.isEmpty || known['domain'] != '')) continue;
    entries[name] = {'name': name, 'domain': domain, 'redirect': ?redirect};
  }
  return entries.values.toList();
}

Object? _decode(String text) {
  try {
    return jsonDecode(text);
  } on FormatException {
    return null;
  }
}

/// Every service in the compose file; empty when it cannot be read.
List<String> composeServiceNames(Map<String, dynamic> raw) => [
  ...?_services(raw['docker_compose_raw'])?.keys,
];

/// The services that can have a domain, then others that already have one.
List<String> composeServicesOf(Map<String, dynamic> raw) => {
  for (final MapEntry(:key, :value)
      in (_services(raw['docker_compose_raw']) ?? const {}).entries)
    if (!_isDatabase(value)) key,
  for (final entry in readComposeDomains(raw)) '${entry['name']}',
}.toList();

/// Why [composeServicesOf] may be missing services, or null.
String? composeServicesHint(Map<String, dynamic> raw) {
  if (!raw.containsKey('docker_compose_raw')) {
    return 'The API token has no read:sensitive permission, so only services '
        'that already have a domain are listed.';
  }
  if ('${raw['docker_compose_raw'] ?? ''}'.trim().isEmpty) {
    return 'Coolify has not loaded the compose file yet. Deploy once or '
        'reload it in Coolify, then set the domains.';
  }
  if (_services(raw['docker_compose_raw']) == null) {
    return 'The compose file could not be read.';
  }
  return null;
}

/// The comma separated domains of [service] in [entries].
String composeDomainOf(List<ComposeEntry> entries, String service) =>
    '${entries.where((e) => e['name'] == service).firstOrNull?['domain'] ?? ''}';

/// [entries] with [domain] for [service]. A service that loses its domain
/// stays in the list: an empty list would change nothing.
List<ComposeEntry> withComposeDomain(
  List<ComposeEntry> entries,
  String service,
  String domain,
) => [
  for (final entry in entries)
    entry['name'] == service ? {...entry, 'domain': domain} : entry,
  if (domain.isNotEmpty && !entries.any((e) => e['name'] == service))
    {'name': service, 'domain': domain},
];
