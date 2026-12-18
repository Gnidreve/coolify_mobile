import 'dart:async';

import 'package:http/http.dart' as http;

import 'credentials_service.dart';
import 'favicon_service.dart';

/// The Coolify API has no icon for services, but the instance serves the
/// template logos as static files at `/svgs/<name>.svg`. They are public, so
/// the request carries no API token. A service's `service_type` is the
/// template name. Results, including misses, are cached for the session.
class ServiceLogoService {
  ServiceLogoService({http.Client? client, Future<String?> Function()? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? _storedBaseUrl;

  static final ServiceLogoService instance = ServiceLogoService();

  static const _timeout = Duration(seconds: 5);
  static const _maxBytes = 256 * 1024;

  static Future<String?> _storedBaseUrl() async =>
      normalizeBaseUrl(await CredentialsService.instance.getBaseUrl());

  final http.Client _client;
  final Future<String?> Function() _baseUrl;
  final Map<String, Future<Favicon?>> _cache = {};

  /// Logo for a template such as `authentik` or `nextcloud-with-postgres`.
  /// Never throws, a miss is `null`.
  Future<Favicon?> fetch(String? serviceType) {
    final type = (serviceType ?? '').trim().toLowerCase();
    if (type.isEmpty) return Future.value(null);
    return _cache.putIfAbsent(type, () => _load(type));
  }

  Future<Favicon?> _load(String type) async {
    final base = await _baseUrl();
    if (base == null || base.isEmpty) return null;

    for (final name in logoNameCandidates(type)) {
      try {
        final response = await _client
            .get(Uri.parse('$base/svgs/$name.svg'))
            .timeout(_timeout);
        if (response.statusCode != 200) continue;
        final bytes = response.bodyBytes;
        if (bytes.isEmpty || bytes.length > _maxBytes) continue;
        // A catch-all page would answer 200 with HTML, so check the body.
        final head = response.body.trimLeft();
        if (!head.startsWith('<svg') && !head.startsWith('<?xml')) continue;
        return Favicon(bytes, isSvg: true);
      } catch (_) {
        continue;
      }
    }
    return null;
  }
}

/// File names to try for a template, most specific first:
/// `nextcloud-with-postgres` -> `nextcloud-with-postgres`, `nextcloud`.
List<String> logoNameCandidates(String serviceType) {
  final candidates = <String>[serviceType];
  final index = serviceType.indexOf('-with-');
  if (index > 0) candidates.add(serviceType.substring(0, index));
  return candidates;
}
