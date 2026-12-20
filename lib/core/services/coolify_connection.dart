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

  CoolifyApi? _api;
  String? _apiKey;

  /// The API client. Throws a [StateError] while no credentials are saved.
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
    final api = _api;
    if (api != null && _apiKey == key) return api;
    _apiKey = key;
    return _api = CoolifyApi(
      baseUrl: baseUrl,
      apiToken: apiToken,
      httpClient: _httpClientFactory(),
    );
  }

  /// Forgets the shared client and the kept credentials.
  void reset() {
    if (_credentials == null) return;
    _api = null;
    _apiKey = null;
    _credentials.resetCache();
  }
}
