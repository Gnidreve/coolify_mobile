import 'dart:async';
import 'dart:convert';

import 'generated/api.dart';
import 'package:http/http.dart' as http;

import 'api_support.dart';
import 'api_token.dart';
import 'environment_variables.dart';
import 'app_models.dart';
import 'connections.dart';
import 'backup_schedules.dart';
import 'backup_storages.dart';
import 'coolify_server.dart';
import 'notification_settings.dart';
import 'resource_owner.dart';
import 'scheduled_tasks.dart';
import 'storages.dart';
import 'tags.dart';

export 'api_support.dart';
export 'api_token.dart';
export 'app_models.dart';
export 'backup_schedules.dart';
export 'backup_storages.dart';
export 'connections.dart';
export 'coolify_server.dart';
export 'environment_variables.dart';
export 'generated/api.dart';
export 'notification_settings.dart';
export 'resource_owner.dart';
export 'scheduled_tasks.dart';
export 'storages.dart';
export 'tags.dart';

const _requestTimeout = Duration(seconds: 15);

/// Entry point for the Coolify API.
///
/// The endpoint classes and models in `generated/` are generated
/// from `openapi.yaml` (see `tool/generate_api.sh`); this class only
/// wires them to one instance and token.
///
/// [connect] asks the server for its version first, so that [server] knows
/// what it can do.
///
///   final coolify = await CoolifyApi.connect(baseUrl: '...', apiToken: '...');
///   final applications = await coolify.applications.listApplications();
class CoolifyApi {
  /// Without asking the server: it counts as [version], or else the newest
  /// known one.
  CoolifyApi({
    required String baseUrl,
    required String apiToken,
    http.Client? httpClient,
    CoolifyVersion? version,
    ApiToken? token,
  }) : _token = token,
       _server = CoolifyServer(version ?? CoolifyServer.newest),
       client = _CoolifyApiClient(
         basePath: '$baseUrl/api/v1',
         authentication: HttpBearerAuth()..accessToken = apiToken,
       ) {
    (client as _CoolifyApiClient).api = this;
    client
      ..client = _TimeoutClient(httpClient ?? client.client)
      // Without it Laravel answers validation errors with a redirect/HTML.
      ..addDefaultHeader('Accept', 'application/json');

    applications = ApplicationsApi(client);
    databases = DatabasesApi(client);
    defaultApi = DefaultApi(client);
    deployments = DeploymentsApi(client);
    destinations = DestinationsApi(client);
    giteaApps = GiteaAppsApi(client);
    githubApps = GitHubAppsApi(client);
    privateKeys = PrivateKeysApi(client);
    notifications = NotificationsApi(client);
    projects = ProjectsApi(client);
    resources = ResourcesApi(client);
    servers = ServersApi(client);
    services = ServicesApi(client);
    teams = TeamsApi(client);
  }

  /// Connects to a server. Throws a [CoolifyConnectException] when it cannot
  /// be reached, refuses the token, is no Coolify or an unsupported one.
  static Future<CoolifyApi> connect({
    required String baseUrl,
    required String apiToken,
    http.Client? httpClient,
  }) async {
    final api = CoolifyApi(
      baseUrl: baseUrl,
      apiToken: apiToken,
      httpClient: httpClient,
    );
    try {
      await api.refreshServer();
    } catch (_) {
      api.client.client.close();
      rethrow;
    }
    return api;
  }

  final ApiClient client;

  /// What the connected Coolify can do.
  CoolifyServer get server => _server;
  CoolifyServer _server;

  /// What the API token may do; null where Coolify does not tell.
  ApiToken? get token => _token;
  ApiToken? _token;

  /// Asks for the version and the permissions again: someone may have updated
  /// the server or edited the token. Fails like [connect] and then leaves both
  /// as they were.
  Future<CoolifyServer> refreshServer() async {
    final token = _fetchToken();
    final server = await _fetchServer();
    _token = await token;
    return _server = server;
  }

  /// Never fails: only some versions of Coolify have the endpoint, and the app
  /// works without the answer.
  Future<ApiToken?> _fetchToken() async {
    final http.Response response;
    try {
      response = await client.invokeAPI(
        '/token',
        'GET',
        [],
        null,
        {},
        {},
        null,
      );
    } catch (_) {
      return _token;
    }
    if (response.statusCode >= 429) return _token;
    return response.statusCode == 200 ? ApiToken.tryParse(response.body) : null;
  }

  Future<CoolifyServer> _fetchServer() async {
    final http.Response response;
    try {
      response = await client.invokeAPI(
        '/version',
        'GET',
        [],
        null,
        {},
        {},
        null,
      );
    } catch (error) {
      throw CoolifyConnectException(
        CoolifyConnectProblem.unreachable,
        error is ApiException && error.innerException is TimeoutException ||
                error is TimeoutException
            ? 'The server did not answer in time.'
            : 'The server cannot be reached. Check the URL and your network.',
      );
    }
    final status = response.statusCode;
    if (status == 401) {
      throw const CoolifyConnectException(
        CoolifyConnectProblem.invalidToken,
        'The server refuses the API token.',
      );
    }
    if (status == 403) {
      throw CoolifyConnectException(
        CoolifyConnectProblem.forbidden,
        apiErrorMessage(ApiException(status, response.body)),
      );
    }
    if (status >= 500) {
      throw CoolifyConnectException(
        CoolifyConnectProblem.unreachable,
        'The server answers with an error ($status).',
      );
    }
    final version = status == 200
        ? CoolifyVersion.tryParse(response.body.replaceAll('"', ''))
        : null;
    if (version == null) {
      throw const CoolifyConnectException(
        CoolifyConnectProblem.notCoolify,
        'There is no Coolify at this URL.',
      );
    }
    final server = CoolifyServer(version);
    if (server.isTooOld) {
      throw CoolifyConnectException(
        CoolifyConnectProblem.tooOld,
        'This server runs Coolify $version. At least '
        '${CoolifyServer.oldest} is needed; update the server first.',
      );
    }
    return server;
  }

  late final ApplicationsApi applications;
  late final DatabasesApi databases;
  late final DefaultApi defaultApi;
  late final DeploymentsApi deployments;
  late final DestinationsApi destinations;
  late final GiteaAppsApi giteaApps;
  late final GitHubAppsApi githubApps;
  late final PrivateKeysApi privateKeys;
  late final NotificationsApi notifications;
  late final ProjectsApi projects;
  late final ResourcesApi resources;
  late final ServersApi servers;
  late final ServicesApi services;
  late final TeamsApi teams;

  /// `GET /databases`. The spec types the response as a string, so it is
  /// decoded by hand.
  Future<List<DatabaseResource>> listDatabases() async {
    final response = await databases.listDatabasesWithHttpInfo();
    return decodeJsonList(response).map(DatabaseResource.fromJson).toList();
  }

  /// `GET /databases/{uuid}`; see [listDatabases].
  Future<DatabaseResource> getDatabase(String uuid) async {
    final response = await databases.getDatabaseByUuidWithHttpInfo(uuid);
    return DatabaseResource.fromJson(decodeJsonObject(response));
  }

  /// `GET /applications/{uuid}` with every key the server sends.
  Future<ApplicationDetails> getApplicationDetails(String uuid) async {
    final response = await applications.getApplicationByUuidWithHttpInfo(uuid);
    return ApplicationDetails(decodeJsonObject(response));
  }

  /// `GET /services/{uuid}` with its containers and status.
  Future<ServiceDetails> getServiceDetails(String uuid) async {
    final response = await services.getServiceByUuidWithHttpInfo(uuid);
    return ServiceDetails(decodeJsonObject(response));
  }

  /// `PATCH /applications/{uuid}` from a UI-assembled map; rejects fields the
  /// API does not accept instead of silently dropping them. A `null` value
  /// clears the field.
  Future<void> updateApplication(String uuid, JsonMap body) async {
    await applications.updateApplicationByUuid(
      uuid,
      requestFromMap(
        body,
        UpdateApplicationByUuidRequest.fromJson,
        (request) => request.toJson(),
        explicitNulls: true,
        unlisted: _unlistedApplicationFields,
      ),
    );
  }

  /// In Coolify's `update_by_uuid`, but not in the spec; see API_GAPS.md.
  static const _unlistedApplicationFields = {
    'custom_network_aliases',
    'custom_nginx_configuration',
  };

  /// The environment variables of [scope]; for an application also those of
  /// its preview deployments.
  Future<List<EnvVariable>> listEnvVariables(VariableScope scope) async =>
      decodeJsonList(
        await _send('GET', scope.path),
      ).map(EnvVariable.new).toList();

  // Sent by hand: the spec leaves out `comment`, `is_buildtime` and
  // `is_runtime`, so the generated requests cannot carry them.
  Future<void> createEnvVariable(VariableScope scope, JsonMap body) async =>
      decodeJsonObject(await _send('POST', scope.path, body));

  /// Sends only [changes]. Coolify finds the variable of a resource by its
  /// name, so only a shared one can get another `key`.
  Future<void> updateEnvVariable(
    VariableScope scope,
    EnvVariable variable,
    JsonMap changes,
  ) async => decodeJsonObject(
    scope.isShared
        ? await _send('PATCH', '${scope.path}/${variable.id}', changes)
        : await _send('PATCH', scope.path, {
            'key': variable.key,
            if (variable.isPreview) 'is_preview': true,
            ...changes,
          }),
  );

  Future<void> deleteEnvVariable(
    VariableScope scope,
    EnvVariable variable,
  ) async => decodeJsonObject(
    await _send(
      'DELETE',
      '${scope.path}/${scope.isShared ? variable.id : variable.uuid}',
    ),
  );

  /// The tags of the team, by name.
  Future<List<ResourceTag>> listTags() async =>
      decodeJsonList(await _send('GET', '/tags')).map(ResourceTag.new).toList();

  Future<void> createTag(String name) async =>
      decodeJsonObject(await _send('POST', '/tags', {'name': name}));

  Future<void> renameTag(String uuid, String name) async =>
      decodeJsonObject(await _send('PATCH', '/tags/$uuid', {'name': name}));

  /// Also takes it off every resource.
  Future<void> deleteTag(String uuid) async =>
      decodeJsonObject(await _send('DELETE', '/tags/$uuid'));

  Future<List<ResourceTag>> listResourceTags(ResourceOwner owner) async =>
      decodeJsonList(
        await _owned(owner, 'GET', 'tags'),
      ).map(ResourceTag.new).toList();

  /// Creates the tags of [names] that the team does not have yet.
  Future<void> addResourceTags(ResourceOwner owner, List<String> names) async =>
      decodeJsonList(await _owned(owner, 'POST', 'tags', {'tag_names': names}));

  /// The tag itself stays.
  Future<void> removeResourceTag(ResourceOwner owner, String uuid) async =>
      decodeJsonObject(await _owned(owner, 'DELETE', 'tags/$uuid'));

  /// The applications and services with the tag. Coolify only filters
  /// applications by tag, so every service is asked for its own.
  Future<List<TaggedResource>> listTaggedResources(ResourceTag tag) async {
    final applicationsCall = applications.listApplications(tag: tag.name);
    final servicesCall = resources.listResources().then(
      (all) => Future.wait([
        for (final service in all ?? const <ListResources200ResponseInner>[])
          if (service.type == 'service')
            listResourceTags((
              kind: OwnerKind.service,
              uuid: service.uuid ?? '',
            )).then(
              (tags) =>
                  tags.any((other) => other.uuid == tag.uuid) ? service : null,
            ),
      ]),
    );
    // Fails with the first error and keeps the other from going unhandled.
    await Future.wait<Object?>([applicationsCall, servicesCall]);
    return [
      for (final application in await applicationsCall ?? const <Application>[])
        (
          kind: OwnerKind.application,
          uuid: application.uuidOrEmpty,
          name: application.displayName,
          status: application.statusOrEmpty,
        ),
      for (final service in (await servicesCall).nonNulls)
        (
          kind: OwnerKind.service,
          uuid: service.uuid ?? '',
          name: service.name ?? 'Unnamed service',
          status: service.status ?? '',
        ),
    ];
  }

  /// The volumes of [owner], then its files and directories.
  Future<List<StorageMount>> listStorages(ResourceOwner owner) async {
    final json = decodeJsonObject(await _owned(owner, 'GET', 'storages'));
    List<StorageMount> read(String key, {required bool isVolume}) => [
      if (json[key] case final List<dynamic> list)
        for (final item in list)
          if (item is Map) StorageMount(JsonMap.from(item), isVolume: isVolume),
    ];
    return [
      ...read('persistent_storages', isVolume: true),
      ...read('file_storages', isVolume: false),
    ];
  }

  // Sent by hand: the spec leaves out `is_host_file`.
  Future<void> createStorage(ResourceOwner owner, JsonMap body) async =>
      decodeJsonObject(await _owned(owner, 'POST', 'storages', body));

  /// Changes the storage with the `uuid` and `type` in [body].
  Future<void> updateStorage(ResourceOwner owner, JsonMap body) async =>
      decodeJsonObject(await _owned(owner, 'PATCH', 'storages', body));

  Future<void> deleteStorage(ResourceOwner owner, String uuid) async =>
      decodeJsonObject(await _owned(owner, 'DELETE', 'storages/$uuid'));

  /// Only applications and services have scheduled tasks.
  Future<List<CronTask>> listCronTasks(ResourceOwner owner) async {
    final response = await _owned(owner, 'GET', 'scheduled-tasks');
    return decodeJsonList(response).map(CronTask.new).toList();
  }

  Future<CronTask> createCronTask(ResourceOwner owner, JsonMap body) async =>
      CronTask(
        decodeJsonObject(await _owned(owner, 'POST', 'scheduled-tasks', body)),
      );

  Future<CronTask> updateCronTask(
    ResourceOwner owner,
    String uuid,
    JsonMap body,
  ) async => CronTask(
    decodeJsonObject(
      await _owned(owner, 'PATCH', 'scheduled-tasks/$uuid', body),
    ),
  );

  Future<void> deleteCronTask(ResourceOwner owner, String uuid) async =>
      decodeJsonObject(await _owned(owner, 'DELETE', 'scheduled-tasks/$uuid'));

  /// Queues a run; it shows up in [listCronExecutions] once it starts.
  Future<void> executeCronTask(ResourceOwner owner, String uuid) async =>
      decodeJsonObject(
        await _owned(owner, 'POST', 'scheduled-tasks/$uuid/execute'),
      );

  /// Newest first. The API has no paging and sends the output of every run,
  /// which adds up for a task that runs each minute.
  Future<List<CronExecution>> listCronExecutions(
    ResourceOwner owner,
    String uuid,
  ) async {
    final list = await decodeJsonListInBackground(
      await _owned(owner, 'GET', 'scheduled-tasks/$uuid/executions'),
    );
    return list.map(CronExecution.new).toList();
  }

  /// The backup schedules of a database, each with all of its runs. The spec
  /// describes no response.
  Future<List<BackupSchedule>> listBackupSchedules(String database) async {
    final list = await decodeJsonListInBackground(
      await _owned(_databaseOwner(database), 'GET', 'backups'),
    );
    return list.map(BackupSchedule.new).toList();
  }

  /// The UUID of the new schedule.
  Future<String> createBackupSchedule(String database, JsonMap body) async {
    final response = await _owned(
      _databaseOwner(database),
      'POST',
      'backups',
      body,
    );
    return '${decodeJsonObject(response)['uuid']}';
  }

  /// `backup_now` in [body] starts a run right away.
  Future<void> updateBackupSchedule(
    String database,
    String uuid,
    JsonMap body,
  ) async => decodeJsonObject(
    await _owned(_databaseOwner(database), 'PATCH', 'backups/$uuid', body),
  );

  /// Also deletes the archives on the server, those on S3 only with
  /// [deleteS3].
  Future<void> deleteBackupSchedule(
    String database,
    String uuid, {
    required bool deleteS3,
  }) async => decodeJsonObject(
    await _owned(
      _databaseOwner(database),
      'DELETE',
      'backups/$uuid?delete_s3=$deleteS3',
    ),
  );

  /// Deletes one run; for the archives see [deleteBackupSchedule].
  Future<void> deleteBackupExecution(
    String database,
    String schedule,
    String uuid, {
    required bool deleteS3,
  }) async => decodeJsonObject(
    await _owned(
      _databaseOwner(database),
      'DELETE',
      'backups/$schedule/executions/$uuid?delete_s3=$deleteS3',
    ),
  );

  static ResourceOwner _databaseOwner(String uuid) =>
      (kind: OwnerKind.database, uuid: uuid);

  // Sent by hand: the generated requests send every field that is not set as
  // `null`, and Coolify refuses fields of another storage type.
  Future<List<BackupStorage>> listBackupStorages() async => decodeJsonList(
    await _backupStorages('GET'),
  ).map(BackupStorage.new).toList();

  Future<BackupStorage> getBackupStorage(String uuid) async =>
      BackupStorage(decodeJsonObject(await _backupStorages('GET', '/$uuid')));

  /// The UUID of the new storage.
  Future<String> createBackupStorage(JsonMap body) async =>
      '${decodeJsonObject(await _backupStorages('POST', '', body))['uuid']}';

  Future<void> updateBackupStorage(String uuid, JsonMap body) async =>
      decodeJsonObject(await _backupStorages('PATCH', '/$uuid', body));

  Future<void> deleteBackupStorage(String uuid) async =>
      decodeJsonObject(await _backupStorages('DELETE', '/$uuid'));

  /// Lets Coolify connect to the storage, which also marks it as usable or
  /// not. Returns why it did not work, or null when it did.
  Future<String?> validateBackupStorage(String uuid) async {
    final json = decodeJsonObject(
      await _backupStorages('POST', '/$uuid/validate'),
    );
    return json['valid'] == true ? null : '${json['message'] ?? ''}';
  }

  Future<http.Response> _backupStorages(
    String method, [
    String path = '',
    JsonMap? body,
  ]) => _send(method, '/s3-storages$path', body);

  // Sent by hand like the storages: a field that is not set stays out.
  Future<void> createDestination(String server, JsonMap body) async =>
      decodeJsonObject(
        await _send('POST', '/servers/$server/destinations', body),
      );

  /// The network of a destination cannot be changed.
  Future<void> renameDestination(String uuid, String name) async =>
      decodeJsonObject(
        await _send('PATCH', '/destinations/$uuid', {'name': name}),
      );

  Future<void> deleteDestination(String uuid) async =>
      decodeJsonObject(await _send('DELETE', '/destinations/$uuid'));

  /// Coolify reads them from the Docker configuration on the server.
  Future<RegistryLogins> listRegistryLogins(String server) async =>
      RegistryLogins(decodeJsonObject(await _registries(server, 'GET')));

  /// Replaces an earlier login to the same registry.
  Future<void> logInToRegistry(
    String server, {
    required String registry,
    required String username,
    required String password,
  }) async => decodeJsonObject(
    await _registries(server, 'POST', '', {
      'registry': registry,
      'username': username,
      'password': password,
    }),
  );

  /// Fails when the saved login does not work any more.
  Future<void> checkRegistryLogin(String server, String registry) async =>
      decodeJsonObject(
        await _registries(
          server,
          'POST',
          '/${Uri.encodeComponent(registry)}/check',
        ),
      );

  Future<void> logOutFromRegistry(String server, String registry) async =>
      decodeJsonObject(
        await _registries(
          server,
          'DELETE',
          '/${Uri.encodeComponent(registry)}',
        ),
      );

  Future<http.Response> _registries(
    String server,
    String method, [
    String path = '',
    JsonMap? body,
  ]) => _send(method, '/servers/$server/registries$path', body);

  Future<List<ProviderToken>> listIntegrationTokens() async =>
      decodeJsonList(await _tokens('GET')).map(ProviderToken.new).toList();

  Future<void> createIntegrationToken(JsonMap body) async =>
      decodeJsonObject(await _tokens('POST', '', body));

  Future<void> updateIntegrationToken(String uuid, JsonMap body) async =>
      decodeJsonObject(await _tokens('PATCH', '/$uuid', body));

  Future<void> deleteIntegrationToken(String uuid) async =>
      decodeJsonObject(await _tokens('DELETE', '/$uuid'));

  /// Reads the domains of a Cloudflare token again.
  Future<void> syncIntegrationTokenZones(String uuid) async =>
      decodeJsonObject(await _tokens('POST', '/$uuid/sync-zones'));

  Future<http.Response> _tokens(
    String method, [
    String path = '',
    JsonMap? body,
  ]) => _send(method, '/security/integration-tokens$path', body);

  /// The Git sources of every provider, without the public ones that Coolify
  /// brings along.
  Future<List<GitSource>> listSources() async {
    final lists = await Future.wait([
      for (final provider in GitProvider.values)
        // Older versions do not know every provider.
        if (server.whyNot('GET', '/${provider.path}', const []) == null)
          _send('GET', '/${provider.path}').then(
            (response) => [
              for (final raw in decodeJsonList(response))
                GitSource(provider, raw),
            ],
          ),
    ]);
    return [
      for (final list in lists)
        for (final source in list)
          if (!source.isPublic) source,
    ];
  }

  Future<void> updateSource(GitSource source, JsonMap body) async =>
      decodeJsonObject(
        await _send('PATCH', '/${source.provider.path}/${source.id}', body),
      );

  Future<void> deleteSource(GitSource source) async => decodeJsonObject(
    await _send('DELETE', '/${source.provider.path}/${source.id}'),
  );

  /// The team of the API token.
  Future<TeamDetails> getTeam() async =>
      TeamDetails(decodeJsonObject(await _send('GET', '/team')));

  Future<void> updateTeam(JsonMap body) async =>
      decodeJsonObject(await _send('PATCH', '/team', body));

  Future<List<TeamMember>> listTeamMembers() async => decodeJsonList(
    await _send('GET', '/team/members'),
  ).map(TeamMember.new).toList();

  Future<http.Response> _owned(
    ResourceOwner owner,
    String method,
    String path, [
    JsonMap? body,
  ]) => _send(method, '/${owner.kind.path}/${owner.uuid}/$path', body);

  Future<http.Response> _send(String method, String path, [JsonMap? body]) =>
      client.invokeAPI(
        path,
        method,
        <QueryParam>[],
        body,
        <String, String>{},
        <String, String>{},
        body == null ? null : 'application/json',
      );

  /// `GET /notifications/<channel>`. The spec describes no response, so the
  /// settings come back as raw JSON. Secrets are not included.
  Future<JsonMap> getNotificationSettings(NotificationChannel channel) async {
    final response = await client.invokeAPI(
      '/notifications/${channel.id}',
      'GET',
      <QueryParam>[],
      null,
      <String, String>{},
      <String, String>{},
      null,
    );
    final json = decodeJsonObject(response);
    final data = json['data'];
    return data is Map ? JsonMap.from(data) : json;
  }

  /// `PATCH /notifications/<channel>` with only the changed fields. The
  /// generated method takes no body, so the request is sent directly.
  Future<void> updateNotificationSettings(
    NotificationChannel channel,
    JsonMap changes,
  ) async {
    final response = await client.invokeAPI(
      '/notifications/${channel.id}',
      'PATCH',
      <QueryParam>[],
      changes,
      <String, String>{},
      <String, String>{},
      'application/json',
    );
    if (response.statusCode >= 400) {
      throw ApiException(response.statusCode, utf8.decode(response.bodyBytes));
    }
  }

  /// `GET /servers/{uuid}` as raw JSON: the form needs `private_key_uuid`,
  /// which the spec's `Server` schema does not list.
  Future<JsonMap> getServerJson(String uuid) async {
    final response = await servers.getServerByUuidWithHttpInfo(uuid);
    return decodeJsonObject(response);
  }

  /// `GET /deployments`: the queued and running deployments of all
  /// applications, without their logs.
  Future<List<ApplicationDeploymentQueue>> listActiveDeployments() async {
    final decoded = await decodeJsonListInBackground(
      await deployments.listDeploymentsWithHttpInfo(),
      dropKeys: const {'logs'},
      keyed: true,
    );
    return decoded
        .map(ApplicationDeploymentQueue.fromJson)
        .whereType<ApplicationDeploymentQueue>()
        .toList();
  }

  /// `GET /deployments/applications/{uuid}`. The response is wrapped
  /// (`{count, deployments}`) in a way the spec does not describe.
  Future<List<ApplicationDeploymentQueue>> listApplicationDeployments(
    String applicationUuid, {
    int? skip,
    int? take,
  }) async {
    final response = await deployments.listDeploymentsByAppUuidWithHttpInfo(
      applicationUuid,
      skip: skip,
      take: take,
    );
    // With `read:sensitive` every deployment carries its full log, which can
    // make the list megabytes large. The lists do not show logs: decode off
    // the UI thread and drop them.
    final decoded = await decodeJsonListInBackground(
      response,
      wrapperKey: 'deployments',
      dropKeys: const {'logs'},
    );
    return decoded
        .map(ApplicationDeploymentQueue.fromJson)
        .whereType<ApplicationDeploymentQueue>()
        .toList();
  }
}

/// Makes the generated client send what the app intends instead of what the
/// generated `toJson` makes of it (see [intendedBodies]).
class _CoolifyApiClient extends ApiClient {
  _CoolifyApiClient({required super.basePath, super.authentication});

  late final CoolifyApi api;

  /// Refuses what the connected version would not understand: it could answer
  /// with an error that explains nothing, or ignore a field without a word.
  @override
  Future<http.Response> invokeAPI(
    String path,
    String method,
    List<QueryParam> queryParams,
    Object? body,
    Map<String, String> headerParams,
    Map<String, String> formParams,
    String? contentType,
  ) {
    final fields = switch (body) {
      null || String() || http.BaseRequest() => null,
      _ => jsonDecode(serialize(body)),
    };
    final problem = api.server.whyNot(method, path.split('?').first, [
      if (fields is Map) ...fields.keys.cast<String>(),
      // Some paths are built with their query.
      for (final name in Uri.parse(path).queryParameters.keys) '?$name',
      for (final parameter in queryParams) '?${parameter.name}',
    ]);
    if (problem != null) return Future.error(problem);
    return super.invokeAPI(
      path,
      method,
      queryParams,
      body,
      headerParams,
      formParams,
      contentType,
    );
  }

  @override
  // ignore: deprecated_member_use
  String serialize(Object? value) {
    if (value == null) return '';
    final intended = intendedBodies[value];
    if (intended != null) return jsonEncode(intended);
    if (value is! Map && value is! List && value is! String) {
      // A model built by hand: unset fields must not be sent as null.
      return jsonEncode(withoutNulls((value as dynamic).toJson()));
    }
    // ignore: deprecated_member_use
    return super.serialize(value);
  }
}

/// Adds the request timeout the generated client does not have.
class _TimeoutClient extends http.BaseClient {
  _TimeoutClient(this._inner);

  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) => _inner
      .send(request)
      .timeout(
        _requestTimeout,
        onTimeout: () => throw TimeoutException('The request timed out.'),
      );

  @override
  void close() => _inner.close();
}
