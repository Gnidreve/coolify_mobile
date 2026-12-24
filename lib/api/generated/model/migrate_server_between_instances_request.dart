//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MigrateServerBetweenInstancesRequest {
  /// Returns a new [MigrateServerBetweenInstancesRequest] instance.
  MigrateServerBetweenInstancesRequest({
    required this.targetUrl,
    required this.targetToken,
  });

  String targetUrl;

  /// API token on the target instance (root or write)
  String targetToken;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MigrateServerBetweenInstancesRequest &&
    other.targetUrl == targetUrl &&
    other.targetToken == targetToken;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (targetUrl.hashCode) +
    (targetToken.hashCode);

  @override
  String toString() => 'MigrateServerBetweenInstancesRequest[targetUrl=$targetUrl, targetToken=$targetToken]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'target_url'] = this.targetUrl;
      json[r'target_token'] = this.targetToken;
    return json;
  }

  /// Returns a new [MigrateServerBetweenInstancesRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MigrateServerBetweenInstancesRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MigrateServerBetweenInstancesRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "MigrateServerBetweenInstancesRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return MigrateServerBetweenInstancesRequest(
        targetUrl: mapValueOfType<String>(json, r'target_url')!,
        targetToken: mapValueOfType<String>(json, r'target_token')!,
      );
    }
    return null;
  }

  static List<MigrateServerBetweenInstancesRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MigrateServerBetweenInstancesRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MigrateServerBetweenInstancesRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MigrateServerBetweenInstancesRequest> mapFromJson(dynamic json) {
    final map = <String, MigrateServerBetweenInstancesRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MigrateServerBetweenInstancesRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MigrateServerBetweenInstancesRequest-objects as value to a dart map
  static Map<String, List<MigrateServerBetweenInstancesRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MigrateServerBetweenInstancesRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MigrateServerBetweenInstancesRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'target_url',
    'target_token',
  };
}

