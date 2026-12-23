import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_spec_gaps.dart';

/// Coolify's published `openapi.json`, to check the requests of the app
/// against.
class ApiContract {
  ApiContract(this.spec, {required this.version});

  /// The Coolify release whose spec the tests use. `COOLIFY_SPEC` overrides
  /// it with another tag or a branch such as `next`.
  static const defaultVersion = 'v4.7.12';

  /// Set by `flutter_test_config.dart`; without one nothing is checked.
  static ApiContract? current;

  final Map<String, dynamic> spec;
  final String version;

  static const _repo = 'coollabsio/coolify';

  /// Downloads the spec. That of a release tag never changes and is kept in
  /// `tool/.cache`.
  static Future<ApiContract> load() async {
    var version = Platform.environment['COOLIFY_SPEC'] ?? '';
    if (version.isEmpty) version = defaultVersion;
    final isRelease = RegExp(r'^v\d+\.\d+\.\d+').hasMatch(version);
    final cache = File('tool/.cache/openapi-$version.json');
    if (isRelease && cache.existsSync()) {
      return ApiContract(_decode(cache.readAsStringSync()), version: version);
    }
    final text = await _get(
      'https://raw.githubusercontent.com/$_repo/$version/openapi.json',
    );
    final contract = ApiContract(_decode(text), version: version);
    if (isRelease) {
      cache.parent.createSync(recursive: true);
      // Test files run side by side; none may read a half-written file.
      File('${cache.path}.$pid.${identityHashCode(contract)}')
        ..writeAsStringSync(text)
        ..renameSync(cache.path);
    }
    return contract;
  }

  static Map<String, dynamic> _decode(String text) =>
      jsonDecode(text) as Map<String, dynamic>;

  static Future<String> _get(String url) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);
    try {
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();
      final text = await response.transform(utf8.decoder).join();
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
      }
      return text;
    } finally {
      client.close();
    }
  }

  late final List<ApiOperation> operations = [
    for (final MapEntry(key: path, value: item)
        in (spec['paths'] as Map<String, dynamic>).entries)
      for (final MapEntry(key: method, value: operation)
          in (item as Map<String, dynamic>).entries)
        if (const {'get', 'post', 'put', 'patch', 'delete'}.contains(method))
          ApiOperation(this, method.toUpperCase(), path, operation as Map),
  ];

  /// The operation a request goes to. A literal segment wins over a parameter,
  /// as in Coolify's router.
  ApiOperation? operationOf(http.BaseRequest request) {
    final path = request.url.path.replaceFirst(RegExp('^/api/v1'), '');
    final matching = [
      for (final operation in operations)
        if (operation.method == request.method && operation.matches(path))
          operation,
    ]..sort((a, b) => a.parameterCount.compareTo(b.parameterCount));
    return matching.firstOrNull;
  }

  final List<String> _violations = [];

  /// Notes what is wrong with [request], for [takeViolations].
  void check(http.Request request) => _violations.addAll(problemsOf(request));

  /// What was wrong with the requests since the last call.
  List<String> takeViolations() {
    final violations = [..._violations];
    _violations.clear();
    return violations;
  }

  /// What the spec does not allow about [request], apart from [apiSpecGaps].
  List<String> problemsOf(http.Request request) {
    final operation = operationOf(request);
    if (operation == null) {
      if (unlistedEndpoints.any(request.url.path.endsWith)) return const [];
      return ['${request.method} ${request.url.path}: no such endpoint'];
    }
    return operation.problemsOf(request);
  }

  Map<dynamic, dynamic> resolve(Map<dynamic, dynamic> schema) {
    final ref = schema[r'$ref'];
    if (ref is! String) return schema;
    dynamic node = spec;
    for (final part in ref.substring(2).split('/')) {
      node = (node as Map)[part];
    }
    return resolve(node as Map);
  }
}

class ApiOperation {
  ApiOperation(this._contract, this.method, this.path, this._operation);

  final ApiContract _contract;
  final String method;

  /// As in the spec, such as `/servers/{uuid}`.
  final String path;
  final Map<dynamic, dynamic> _operation;

  String get name => '$method $path';

  late final List<String> _segments = path.split('/');
  late final int parameterCount = _segments.where(_isParameter).length;

  static bool _isParameter(String segment) => segment.startsWith('{');

  bool matches(String actual) {
    final segments = actual.split('/');
    if (segments.length != _segments.length) return false;
    for (final (i, wanted) in _segments.indexed) {
      if (!_isParameter(wanted) && wanted != segments[i]) return false;
    }
    return true;
  }

  /// The JSON schema of the body, or null when the spec knows none.
  Map<dynamic, dynamic>? get bodySchema {
    final content = (_operation['requestBody'] as Map?)?['content'] as Map?;
    final schema = (content?['application/json'] as Map?)?['schema'] as Map?;
    return schema == null ? null : _contract.resolve(schema);
  }

  Set<String> get bodyFields => {
    ...?(bodySchema?['properties'] as Map?)?.keys.cast<String>(),
  };

  Set<String> get queryParameters => {
    for (final parameter in _operation['parameters'] as List? ?? const [])
      if (_contract.resolve(parameter as Map) case final resolved
          when resolved['in'] == 'query')
        resolved['name'] as String,
  };

  List<String> problemsOf(http.Request request) {
    final problems = <String>[
      for (final name in request.url.queryParameters.keys)
        if (!queryParameters.contains(name)) '$name: unknown query parameter',
    ];
    final Object? body = request.body.isEmpty ? null : jsonDecode(request.body);
    if (bodySchema case final schema?) {
      if (body != null) {
        _check(body, schema, '', problems);
      } else if ((_operation['requestBody'] as Map)['required'] == true) {
        problems.add('the body is missing');
      }
    } else if (body is Map) {
      problems.addAll(body.keys.map((field) => '$field: unknown field'));
    }
    final gaps = apiSpecGaps[name] ?? const {};
    return [
      for (final problem in problems)
        if (!gaps.contains(problem)) '$name: $problem',
    ];
  }

  void _check(
    Object? value,
    Map<dynamic, dynamic> unresolved,
    String at,
    List<String> problems,
  ) {
    final schema = _contract.resolve(unresolved);
    void problem(String text) => problems.add(at.isEmpty ? text : '$at: $text');

    final types = switch (schema['type']) {
      final List<dynamic> types => types.cast<String>(),
      final String type => [type],
      _ => const <String>[],
    };
    if (value == null) {
      if (types.isNotEmpty &&
          !types.contains('null') &&
          schema['nullable'] != true) {
        problem('must not be null');
      }
      return;
    }
    if (types.isNotEmpty && !types.any((type) => _isA(value, type))) {
      problem('is ${value.runtimeType}, not ${types.join(' or ')}');
      return;
    }
    final values = schema['enum'];
    if (values is List && !values.contains(value)) {
      problem('"$value" is not one of ${values.join(', ')}');
    }
    if (value is num) {
      if (schema['minimum'] case final num minimum when value < minimum) {
        problem('$value is below $minimum');
      }
      if (schema['maximum'] case final num maximum when value > maximum) {
        problem('$value is above $maximum');
      }
    }
    if (value is List && schema['items'] is Map) {
      for (final (i, item) in value.indexed) {
        _check(item, schema['items'] as Map, '$at[$i]', problems);
      }
    }
    if (value is Map) {
      final prefix = at.isEmpty ? '' : '$at.';
      for (final name in schema['required'] as List? ?? const []) {
        if (!value.containsKey(name)) {
          problems.add('$prefix$name: required, but missing');
        }
      }
      // Without properties the object is free-form. With some, Coolify
      // refuses every other field, also where the spec does not say so.
      if (schema['properties'] case final Map<dynamic, dynamic> properties) {
        for (final MapEntry(:key, value: child) in value.entries) {
          final property = properties[key];
          if (property is Map) {
            _check(child, property, '$prefix$key', problems);
          } else {
            problems.add('$prefix$key: unknown field');
          }
        }
      }
    }
  }

  static bool _isA(Object value, String type) => switch (type) {
    'string' => value is String,
    'integer' => value is int,
    'number' => value is num,
    'boolean' => value is bool,
    'array' => value is List,
    'object' => value is Map,
    _ => true,
  };
}
