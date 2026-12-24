//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class UpdateIntegrationTokenByUuidRequest {
  /// Returns a new [UpdateIntegrationTokenByUuidRequest] instance.
  UpdateIntegrationTokenByUuidRequest({
    this.name,
    this.token,
    this.capabilities = const [],
    this.automaticDns,
    this.proxiedDns,
    this.metadata = const {},
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? name;

  /// New secret. Required when base_url, client_id (Infisical), or namespace (Vault) changes.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? token;

  /// Allowed items: dns, tunnel, secrets.
  List<String> capabilities;

  /// Cloudflare only.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? automaticDns;

  /// Cloudflare only.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? proxiedDns;

  /// Secret managers only. Fields to change: base_url, client_id, namespace, timeout. An empty value removes a field.
  Map<String, Object> metadata;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UpdateIntegrationTokenByUuidRequest &&
    other.name == name &&
    other.token == token &&
    _deepEquality.equals(other.capabilities, capabilities) &&
    other.automaticDns == automaticDns &&
    other.proxiedDns == proxiedDns &&
    _deepEquality.equals(other.metadata, metadata);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name == null ? 0 : name!.hashCode) +
    (token == null ? 0 : token!.hashCode) +
    (capabilities.hashCode) +
    (automaticDns == null ? 0 : automaticDns!.hashCode) +
    (proxiedDns == null ? 0 : proxiedDns!.hashCode) +
    (metadata.hashCode);

  @override
  String toString() => 'UpdateIntegrationTokenByUuidRequest[name=$name, token=$token, capabilities=$capabilities, automaticDns=$automaticDns, proxiedDns=$proxiedDns, metadata=$metadata]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.name != null) {
      json[r'name'] = this.name;
    } else {
      json[r'name'] = null;
    }
    if (this.token != null) {
      json[r'token'] = this.token;
    } else {
      json[r'token'] = null;
    }
      json[r'capabilities'] = this.capabilities;
    if (this.automaticDns != null) {
      json[r'automatic_dns'] = this.automaticDns;
    } else {
      json[r'automatic_dns'] = null;
    }
    if (this.proxiedDns != null) {
      json[r'proxied_dns'] = this.proxiedDns;
    } else {
      json[r'proxied_dns'] = null;
    }
      json[r'metadata'] = this.metadata;
    return json;
  }

  /// Returns a new [UpdateIntegrationTokenByUuidRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UpdateIntegrationTokenByUuidRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "UpdateIntegrationTokenByUuidRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "UpdateIntegrationTokenByUuidRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return UpdateIntegrationTokenByUuidRequest(
        name: mapValueOfType<String>(json, r'name'),
        token: mapValueOfType<String>(json, r'token'),
        capabilities: json[r'capabilities'] is Iterable
            ? (json[r'capabilities'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        automaticDns: mapValueOfType<bool>(json, r'automatic_dns'),
        proxiedDns: mapValueOfType<bool>(json, r'proxied_dns'),
        metadata: mapCastOfType<String, Object>(json, r'metadata') ?? const {},
      );
    }
    return null;
  }

  static List<UpdateIntegrationTokenByUuidRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UpdateIntegrationTokenByUuidRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UpdateIntegrationTokenByUuidRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UpdateIntegrationTokenByUuidRequest> mapFromJson(dynamic json) {
    final map = <String, UpdateIntegrationTokenByUuidRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UpdateIntegrationTokenByUuidRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UpdateIntegrationTokenByUuidRequest-objects as value to a dart map
  static Map<String, List<UpdateIntegrationTokenByUuidRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UpdateIntegrationTokenByUuidRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UpdateIntegrationTokenByUuidRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

