import 'package:http/http.dart' as http;

import '../../api/coolify_api.dart';
import 'credentials_service.dart';

/// The connection to one Coolify instance: the API client for the saved
/// credentials, shared by every page so the HTTP connections stay open between
/// pages instead of a new TLS handshake for each.
///
/// Pages reach it through `CoolifyScope`; tests give them a [fixed] one.
class CoolifyConnection {
  /// Reads the base URL and token from the secure storage.
  CoolifyConnection({
    CredentialsService? credentials,
    http.Client Function()? httpClientFactory,
  }) : _credentials = credentials ?? CredentialsService.instance,
       _httpClientFactory = httpClientFactory ?? http.Client.new;

  /// A connection that always answers with [api], without any credentials.
  CoolifyConnection.fixed(CoolifyApi api)
    : _credentials = null,
      _httpClientFactory = http.Client.new,
      _api = api;

  final CredentialsService? _credentials;
  final http.Client Function() _httpClientFactory;

  /// The connected client, and what leads to it.
  CoolifyApi? _api;
  Future<CoolifyApi>? _connecting;
  String? _apiKey;

  /// What the connected instance can do. The app shows no page before it is
  /// connected; until then the newest known version counts.
  CoolifyServer get server =>
      _api?.server ?? CoolifyServer(CoolifyServer.newest);

  /// The API client, connected on the first call. Throws a [StateError] while
  /// no credentials are saved and a [CoolifyConnectException] when there is no
  /// connection; the next call then tries again.
  Future<CoolifyApi> client() async {
    final credentials = _credentials;
    if (credentials == null) return _api!;

    final baseUrl = normalizeBaseUrl(await credentials.getBaseUrl());
    final apiToken = normalizeApiToken(await credentials.getApiToken());

    if (baseUrl == null ||
        baseUrl.isEmpty ||
        apiToken == null ||
        apiToken.isEmpty) {
      throw StateError('Missing Coolify credentials.');
    }

    // A login with other credentials gets a new client; requests still
    // running on the old one finish on their own.
    final key = '$baseUrl\n$apiToken';
    if (_connecting case final connecting? when _apiKey == key) {
      return connecting;
    }
    _apiKey = key;
    _api = null;
    final connecting = _connecting = CoolifyApi.connect(
      baseUrl: baseUrl,
      apiToken: apiToken,
      httpClient: _httpClientFactory(),
    );
    try {
      final api = await connecting;
      if (identical(_connecting, connecting)) _api = api;
      return api;
    } catch (_) {
      if (identical(_connecting, connecting)) _connecting = null;
      rethrow;
    }
  }

  /// Looks whether the instance was updated since. Without an answer the known
  /// version stays; the pages say themselves what does not load.
  Future<void> refresh() async {
    try {
      await _api?.refreshServer();
    } on CoolifyConnectException {
      // See above.
    }
  }

  /// Forgets the shared client and the kept credentials.
  void reset() {
    if (_credentials == null) return;
    _api = null;
    _connecting = null;
    _apiKey = null;
    _credentials.resetCache();
  }
}
