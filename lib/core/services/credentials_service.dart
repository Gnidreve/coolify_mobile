import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract final class CredentialsKeys {
  static const String baseUrl = 'coolify_base_url';
  static const String apiToken = 'coolify_api_token';
}

class CredentialsService {
  CredentialsService._();

  static final CredentialsService instance = CredentialsService._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // Reading the encrypted storage takes a noticeable moment on Android, and
  // every page needs both values: they are read once and kept.
  Future<({String? baseUrl, String? apiToken})>? _cached;

  Future<({String? baseUrl, String? apiToken})> _read() =>
      _cached ??= () async {
        final values = await Future.wait([
          _storage.read(key: CredentialsKeys.baseUrl),
          _storage.read(key: CredentialsKeys.apiToken),
        ]);
        return (
          baseUrl: normalizeBaseUrl(values[0]),
          apiToken: normalizeApiToken(values[1]),
        );
      }();

  /// Forgets the kept values, e.g. when tests change the storage directly.
  void resetCache() => _cached = null;

  Future<String?> getBaseUrl() async {
    try {
      return (await _read()).baseUrl;
    } catch (_) {
      _cached = null;
      rethrow;
    }
  }

  Future<String?> getApiToken() async {
    try {
      return (await _read()).apiToken;
    } catch (_) {
      _cached = null;
      rethrow;
    }
  }

  Future<void> setBaseUrl(String value) async {
    _cached = null;
    await _storage.write(
      key: CredentialsKeys.baseUrl,
      value: normalizeBaseUrl(value),
    );
    _cached = null;
  }

  Future<void> setApiToken(String value) async {
    _cached = null;
    await _storage.write(
      key: CredentialsKeys.apiToken,
      value: normalizeApiToken(value),
    );
    _cached = null;
  }

  Future<void> setCredentials({
    required String baseUrl,
    required String apiToken,
  }) async {
    await Future.wait([setBaseUrl(baseUrl), setApiToken(apiToken)]);
  }

  Future<bool> hasCredentials() async {
    final url = await getBaseUrl();
    final token = await getApiToken();
    return url != null && url.isNotEmpty && token != null && token.isNotEmpty;
  }

  Future<void> clear() async {
    _cached = null;
    await _storage.deleteAll();
    _cached = null;
  }
}

String? normalizeBaseUrl(String? value) {
  final normalized = _normalizeCredential(value);
  if (normalized == null || normalized.isEmpty) {
    return null;
  }

  return normalized.replaceAll(RegExp(r'/$'), '');
}

String? normalizeApiToken(String? value) {
  final normalized = _normalizeCredential(value);
  if (normalized == null || normalized.isEmpty) {
    return null;
  }

  return normalized;
}

String? _normalizeCredential(String? value) {
  if (value == null) {
    return null;
  }

  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  if ((trimmed.startsWith('"') && trimmed.endsWith('"')) ||
      (trimmed.startsWith("'") && trimmed.endsWith("'"))) {
    return trimmed.substring(1, trimmed.length - 1).trim();
  }

  return trimmed;
}
