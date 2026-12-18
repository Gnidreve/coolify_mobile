import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../api/coolify_api.dart';
import 'credentials_service.dart';

/// One API client for the whole app. Sharing its HTTP client keeps the
/// connections to the instance open between pages, instead of a new TLS
/// handshake for every page that loads.
class CoolifyClientService {
  const CoolifyClientService._();

  /// Makes the HTTP client of the shared API client. `main` sets one with a
  /// connection pool; the default honours `http.runWithClient` in tests.
  static http.Client Function() httpClientFactory = http.Client.new;

  static CoolifyApi? _api;
  static String? _apiKey;

  static Future<CoolifyApi> createClient() async {
    final credentials = CredentialsService.instance;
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
      httpClient: httpClientFactory(),
    );
  }

  /// Forgets the shared client and the kept credentials.
  @visibleForTesting
  static void reset() {
    _api = null;
    _apiKey = null;
    CredentialsService.instance.resetCache();
  }
}
