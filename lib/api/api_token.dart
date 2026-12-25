import 'dart:convert';

import 'api_support.dart';

/// What Coolify lets an API token do, under Coolify's own names.
enum TokenPermission {
  read('read', 'View resources and settings'),
  readSensitive('read:sensitive', 'View logs, passwords and other secrets'),
  write('write', 'Create and change'),
  writeSensitive('write:sensitive', 'Change secrets'),
  deploy('deploy', 'Deploy, start, stop and restart'),
  delete('delete', 'Remove resources and settings');

  const TokenPermission(this.value, this.description);

  final String value;
  final String description;
}

/// The API token of the connection, as `GET /token` describes it.
class ApiToken {
  const ApiToken(this.raw);

  final JsonMap raw;

  /// Null for anything but a token, such as the page of another endpoint.
  static ApiToken? tryParse(String body) {
    try {
      final raw = jsonDecode(body);
      if (raw is JsonMap && raw['abilities'] is List) return ApiToken(raw);
    } on FormatException {
      // See above.
    }
    return null;
  }

  String get name => '${raw['name'] ?? ''}';

  /// It only covers some projects, environments or resources.
  bool get isLimited => raw['scopes'] != null;

  bool can(TokenPermission permission) {
    final abilities = raw['abilities'] as List;
    return abilities.contains('root') ||
        abilities.contains('*') ||
        abilities.contains(permission.value);
  }
}
