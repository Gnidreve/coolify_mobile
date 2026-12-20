import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../api/coolify_api.dart';
import 'coolify_connection.dart';

/// The connection of the running app, for code that is not given one by the
/// widget tree yet. New code asks `CoolifyScope` instead.
class CoolifyClientService {
  const CoolifyClientService._();

  /// Makes the HTTP client of the shared API client. `main` sets one with a
  /// connection pool; the default honours `http.runWithClient` in tests.
  static http.Client Function() httpClientFactory = http.Client.new;

  static final CoolifyConnection shared = CoolifyConnection(
    httpClientFactory: () => httpClientFactory(),
  );

  static Future<CoolifyApi> createClient() => shared.client();

  /// Forgets the shared client and the kept credentials.
  @visibleForTesting
  static void reset() => shared.reset();
}
