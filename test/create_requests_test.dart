import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The forms send every field as a map and `requestFromMap` throws if the
  // generated model would drop one, so these guard the new request types.
  test('Gitea app application accepts what the shared git form sends', () {
    final request = requestFromMap(
      {
        'project_uuid': 'p',
        'environment_uuid': 'e',
        'server_uuid': 's',
        'destination_uuid': 'd',
        'name': 'app',
        'gitea_app_uuid': 'g',
        'git_repository': 'owner/repo',
        'git_branch': 'main',
        'build_pack': 'nixpacks',
        'instant_deploy': false,
        'use_build_server': false,
        'connect_to_docker_network': false,
        'force_domain_override': false,
        'is_container_label_escape_enabled': false,
        'is_static': false,
        'is_spa': false,
        'is_force_https_enabled': false,
      },
      CreatePrivateGiteaAppApplicationRequest.fromJson,
      (request) => request.toJson(),
    );
    expect(request.giteaAppUuid, 'g');
  });

  test('SQLite database takes sqlite_databases but has no public port', () {
    final request = requestFromMap(
      {
        'server_uuid': 's',
        'project_uuid': 'p',
        'sqlite_databases': 'app.db,cache.db',
        'instant_deploy': false,
      },
      CreateDatabaseSqliteRequest.fromJson,
      (request) => request.toJson(),
    );
    expect(request.sqliteDatabases, 'app.db,cache.db');

    expect(
      () => requestFromMap(
        {'server_uuid': 's', 'project_uuid': 'p', 'public_port': 5432},
        CreateDatabaseSqliteRequest.fromJson,
        (request) => request.toJson(),
      ),
      throwsArgumentError,
    );
  });
}
