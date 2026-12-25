import 'dart:async';
import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/coolify_scope.dart';
import 'package:coolify_mobile/core/services/coolify_connection.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'api_contract.dart';

/// Answers one request of a [FakeCoolify]. [FakeCoolify.json] builds the usual
/// reply.
typedef FakeRoute = FutureOr<http.Response> Function(http.Request request);

/// A Coolify instance for tests and screenshots, on the HTTP level.
///
/// Routes are written the way the API documents them (`GET /servers/*`,
/// `*` stands for one path segment). Everything that reaches it is recorded,
/// so a test can assert on the exact request body the app sent. Every request
/// is also checked against Coolify's published spec; see [ApiContract].
///
///   final coolify = FakeCoolify({
///     'GET /servers': (_) => FakeCoolify.json([{'uuid': 's1'}]),
///   });
///   await tester.pumpWidget(coolify.scope(const ServersPage()));
class FakeCoolify {
  /// [fallback] answers what no route does, instead of a 404; screenshots use
  /// it for pages whose data does not matter.
  FakeCoolify([
    Map<String, FakeRoute> routes = const {},
    this.fallback,
    this.checksContract = true,
    this.version,
    this.abilities,
  ]) : _routes = {...routes};

  /// The Coolify it runs, such as `4.4.0`; the newest known one without it.
  final String? version;

  /// The permissions of the token, such as `read`; without them Coolify does
  /// not tell, like every release so far.
  final List<String>? abilities;

  /// Off for a test that sends what the app never would.
  final bool checksContract;

  final FakeRoute? fallback;

  static const baseUrl = 'https://coolify.test';

  final Map<String, FakeRoute> _routes;

  /// Every request that arrived, oldest first.
  final List<http.Request> requests = [];

  /// The requests that change something (everything but `GET`).
  List<http.Request> get writes => [
    for (final request in requests)
      if (request.method != 'GET') request,
  ];

  /// The requests no route answered; those got a 404.
  final List<http.Request> unhandled = [];

  late final http.Client httpClient = MockClient(_handle);

  late final CoolifyApi api = CoolifyApi(
    baseUrl: baseUrl,
    apiToken: 'token',
    httpClient: httpClient,
    version: version == null ? null : CoolifyVersion.parse(version!),
    token: abilities == null
        ? null
        : ApiToken({'name': 'Phone', 'abilities': abilities}),
  );

  late final CoolifyConnection connection = CoolifyConnection.fixed(api);

  /// Answers [route] from now on, replacing an earlier answer for it.
  void on(String route, FakeRoute answer) => _routes[route] = answer;

  /// Wraps [child] so the pages below talk to this instance.
  Widget scope(Widget child) =>
      CoolifyScope(connection: connection, child: child);

  /// The requests that matched [route], oldest first.
  List<http.Request> sent(String route) => [
    for (final request in requests)
      if (_matches(route, request)) request,
  ];

  /// The JSON body of the last request that matched [route].
  Map<String, dynamic> lastBody(String route) {
    final matching = sent(route);
    if (matching.isEmpty) {
      throw StateError('Nothing was sent to $route.');
    }
    return jsonDecode(matching.last.body) as Map<String, dynamic>;
  }

  static http.Response json(Object? body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    final current = ApiContract.current;
    if (checksContract && current != null) {
      if (version case final version?) {
        current.checkAgainst(ApiContract.release(version), request);
      } else {
        current
          ..check(request)
          ..checkReleases(request);
      }
    }
    for (final entry in _routes.entries) {
      if (_matches(entry.key, request)) return entry.value(request);
    }
    final fallback = this.fallback;
    if (fallback != null) return fallback(request);
    unhandled.add(request);
    return http.Response('not found', 404);
  }

  static bool _matches(String route, http.Request request) {
    final space = route.indexOf(' ');
    final method = route.substring(0, space);
    if (method != '*' && method != request.method) return false;

    const prefix = '/api/v1';
    final path = request.url.path;
    final actual =
        (path.startsWith(prefix) ? path.substring(prefix.length) : path).split(
          '/',
        );
    final wanted = route.substring(space + 1).split('/');
    if (actual.length != wanted.length) return false;
    for (var i = 0; i < wanted.length; i++) {
      if (wanted[i] != '*' && wanted[i] != actual[i]) return false;
    }
    return true;
  }
}
