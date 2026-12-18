import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// A fetched favicon. SVGs need a different decoder than bitmaps.
class Favicon {
  const Favicon(this.bytes, {required this.isSvg});

  final Uint8List bytes;
  final bool isSvg;
}

/// The Coolify API has no favicon field, so the app fetches the icon of an
/// application's own domain: first the `<link rel="icon">` of the page, then
/// `/favicon.ico`. Results (including misses) are cached for the session.
class FaviconService {
  FaviconService({http.Client? client}) : _client = client ?? http.Client();

  static final FaviconService instance = FaviconService();

  static const _timeout = Duration(seconds: 5);
  static const _maxHtmlBytes = 512 * 1024;
  static const _maxIconBytes = 256 * 1024;

  final http.Client _client;
  final Map<String, Future<Favicon?>> _cache = {};

  /// Resolves the favicon for a Coolify `fqdn` value (comma separated, with
  /// or without scheme). Never throws, a miss is `null`.
  Future<Favicon?> fetch(String fqdn) {
    final page = pageUriFromFqdn(fqdn);
    if (page == null) return Future.value(null);
    return _cache.putIfAbsent(page.origin, () => _load(page));
  }

  Future<Favicon?> _load(Uri page) async {
    final candidates = <Uri>[];
    try {
      final response = await _client.get(page).timeout(_timeout);
      final contentType = response.headers['content-type'] ?? '';
      if (response.statusCode == 200 &&
          contentType.contains('html') &&
          response.bodyBytes.length <= _maxHtmlBytes) {
        candidates.addAll(iconUrisFromHtml(response.body, page));
      }
    } catch (_) {
      // Fall through to /favicon.ico.
    }
    candidates.add(page.resolve('/favicon.ico'));

    for (final uri in candidates.toSet()) {
      final icon = await _download(uri);
      if (icon != null) return icon;
    }
    return null;
  }

  Future<Favicon?> _download(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) return null;
      final bytes = response.bodyBytes;
      if (bytes.isEmpty || bytes.length > _maxIconBytes) return null;
      final contentType = response.headers['content-type'] ?? '';
      final isSvg =
          contentType.contains('svg') ||
          uri.path.toLowerCase().endsWith('.svg');
      if (!isSvg && !contentType.startsWith('image/')) return null;
      return Favicon(bytes, isSvg: isSvg);
    } catch (_) {
      return null;
    }
  }
}

/// `https://app.example.com` for `app.example.com,https://other.com`.
Uri? pageUriFromFqdn(String fqdn) {
  final first = fqdn
      .split(',')
      .map((part) => part.trim())
      .firstWhere((part) => part.isNotEmpty, orElse: () => '');
  if (first.isEmpty) return null;
  final withScheme = first.contains('://') ? first : 'https://$first';
  final uri = Uri.tryParse(withScheme);
  if (uri == null || uri.host.isEmpty) return null;
  if (uri.scheme != 'http' && uri.scheme != 'https') return null;
  return Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
  );
}

final _linkTag = RegExp(r'<link\b[^>]*>', caseSensitive: false);
final _attribute = RegExp(r'''([a-zA-Z-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')''');

/// Icon URLs declared in [html], best candidate first (apple-touch-icon and
/// SVGs before small bitmaps are not ranked: the page order is kept, with
/// `rel="icon"` entries ahead of `apple-touch-icon`).
List<Uri> iconUrisFromHtml(String html, Uri base) {
  final icons = <Uri>[];
  final touch = <Uri>[];
  for (final tag in _linkTag.allMatches(html)) {
    final attributes = <String, String>{};
    for (final match in _attribute.allMatches(tag.group(0)!)) {
      attributes[match.group(1)!.toLowerCase()] =
          match.group(2) ?? match.group(3) ?? '';
    }
    final rel = (attributes['rel'] ?? '').toLowerCase().split(RegExp(r'\s+'));
    final href = attributes['href'];
    if (href == null || href.trim().isEmpty) continue;
    final uri = base.resolve(href.trim());
    if (uri.scheme != 'http' && uri.scheme != 'https') continue;
    if (rel.contains('icon')) {
      icons.add(uri);
    } else if (rel.contains('apple-touch-icon')) {
      touch.add(uri);
    }
  }
  return [...icons, ...touch];
}
