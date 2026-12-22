import '../../api/coolify_api.dart';
import 'database_form_page.dart';

/// Images Coolify offers before it creates a PostgreSQL or Redis database:
/// image, name, description. Other engines have one default image.
const databaseImages = <DatabaseServiceType, List<(String, String, String)>>{
  DatabaseServiceType.postgresql: [
    ('postgres:18-alpine', 'PostgreSQL 18', 'Default, no extensions.'),
    ('postgres:17-alpine', 'PostgreSQL 17', 'No extensions.'),
    ('postgres:16-alpine', 'PostgreSQL 16', 'No extensions.'),
    (
      'supabase/postgres:17.11.0.018',
      'Supabase PostgreSQL',
      'PostgreSQL with lots of extensions.',
    ),
    (
      'postgis/postgis:18-3.7-alpine',
      'PostGIS',
      'Extension for geographic objects.',
    ),
    (
      'pgvector/pgvector:pg18',
      'PGVector 18',
      'Extension for vector data types.',
    ),
    (
      'pgvector/pgvector:pg17',
      'PGVector 17',
      'Extension for vector data types.',
    ),
  ],
  DatabaseServiceType.redis: [
    (
      'valkey/valkey:9-alpine',
      'Valkey 9',
      'Open-source fork of Redis, works with all Redis clients.',
    ),
    ('redis:8', 'Redis 8', 'The original in-memory key-value store.'),
  ],
};

/// `POST /databases/<engine>`; resolves to the UUID of the new database. The
/// generated methods drop the answer, so it is read from the response.
Future<String> createDatabase(
  CoolifyApi api,
  DatabaseServiceType type,
  JsonMap body,
) async {
  final databases = api.databases;
  final response = await switch (type) {
    DatabaseServiceType.postgresql =>
      databases.createDatabasePostgresqlWithHttpInfo(
        requestFromMap(
          body,
          CreateDatabasePostgresqlRequest.fromJson,
          (request) => request.toJson(),
        ),
      ),
    DatabaseServiceType.clickhouse =>
      databases.createDatabaseClickhouseWithHttpInfo(
        requestFromMap(
          body,
          CreateDatabaseClickhouseRequest.fromJson,
          (request) => request.toJson(),
        ),
      ),
    DatabaseServiceType.dragonfly =>
      databases.createDatabaseDragonflyWithHttpInfo(
        requestFromMap(
          body,
          CreateDatabaseDragonflyRequest.fromJson,
          (request) => request.toJson(),
        ),
      ),
    DatabaseServiceType.redis => databases.createDatabaseRedisWithHttpInfo(
      requestFromMap(
        body,
        CreateDatabaseRedisRequest.fromJson,
        (request) => request.toJson(),
      ),
    ),
    DatabaseServiceType.keydb => databases.createDatabaseKeydbWithHttpInfo(
      requestFromMap(
        body,
        CreateDatabaseKeydbRequest.fromJson,
        (request) => request.toJson(),
      ),
    ),
    DatabaseServiceType.mariadb => databases.createDatabaseMariadbWithHttpInfo(
      requestFromMap(
        body,
        CreateDatabaseMariadbRequest.fromJson,
        (request) => request.toJson(),
      ),
    ),
    DatabaseServiceType.mysql => databases.createDatabaseMysqlWithHttpInfo(
      requestFromMap(
        body,
        CreateDatabaseMysqlRequest.fromJson,
        (request) => request.toJson(),
      ),
    ),
    DatabaseServiceType.mongodb => databases.createDatabaseMongodbWithHttpInfo(
      requestFromMap(
        body,
        CreateDatabaseMongodbRequest.fromJson,
        (request) => request.toJson(),
      ),
    ),
    DatabaseServiceType.sqlite => databases.createDatabaseSqliteWithHttpInfo(
      requestFromMap(
        body,
        CreateDatabaseSqliteRequest.fromJson,
        (request) => request.toJson(),
      ),
    ),
  };
  return '${decodeJsonObject(response)['uuid'] ?? ''}';
}
