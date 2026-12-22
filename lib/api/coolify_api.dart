import 'dart:async';
import 'dart:convert';

import 'package:coolify_api/api.dart';
import 'package:http/http.dart' as http;

import 'api_support.dart';
import 'environment_variables.dart';
import 'app_models.dart';
import 'notification_settings.dart';

export 'environment_variables.dart';
export 'package:coolify_api/api.dart';

export 'api_support.dart';
export 'app_models.dart';
export 'notification_settings.dart';

const _requestTimeout = Duration(seconds: 15);

/// Entry point for the Coolify API.
///
/// The endpoint classes and models in `packages/coolify_api` are generated
/// from `docs/openapi.json` (see `tool/generate_api.sh`); this class only
/// wires them to one instance and token.
///
///   final coolify = CoolifyApi(baseUrl: '...', apiToken: '...');
///   final applications = await coolify.applications.listApplications();
class CoolifyApi {
  CoolifyApi({
    required this.baseUrl,
    required this.apiToken,
    http.Client? httpClient,
  }) : client = _CoolifyApiClient(
         basePath: '$baseUrl/api/v1',
         authentication: HttpBearerAuth()..accessToken = apiToken,
       ) {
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

  final String baseUrl;
  final String apiToken;
  final ApiClient client;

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

  /// `GET /health` is plain text ("OK"), so this reads the status code.
  Future<bool> isHealthy() async {
    final response = await defaultApi.healthcheckWithHttpInfo();
    return response.statusCode == 200;
  }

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
  Future<ApplicationDetails> updateApplication(
    String uuid,
    JsonMap body,
  ) async {
    await applications.updateApplicationByUuid(
      uuid,
      requestFromMap(
        body,
        UpdateApplicationByUuidRequest.fromJson,
        (request) => request.toJson(),
        explicitNulls: true,
      ),
    );
    return getApplicationDetails(uuid);
  }

  /// The environment variables of [owner]; for an application also those of
  /// its preview deployments.
  Future<List<EnvVariable>> listEnvVariables(EnvOwner owner) async {
    final response = await _envs(owner, 'GET');
    return decodeJsonList(response).map(EnvVariable.new).toList();
  }

  // Sent by hand: the spec leaves out `comment`, `is_buildtime` and
  // `is_runtime`, so the generated requests cannot carry them.
  Future<void> createEnvVariable(EnvOwner owner, JsonMap body) async =>
      decodeJsonObject(await _envs(owner, 'POST', body: body));

  /// Changes the variable named `key` in [body]; the name itself is fixed.
  Future<void> updateEnvVariable(EnvOwner owner, JsonMap body) async =>
      decodeJsonObject(await _envs(owner, 'PATCH', body: body));

  Future<void> deleteEnvVariable(EnvOwner owner, String uuid) async =>
      decodeJsonObject(await _envs(owner, 'DELETE', suffix: '/$uuid'));

  Future<http.Response> _envs(
    EnvOwner owner,
    String method, {
    JsonMap? body,
    String suffix = '',
  }) => client.invokeAPI(
    '/${owner.kind.path}/${owner.uuid}/envs$suffix',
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
