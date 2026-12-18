//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ResourceDnsStatusHostnamesInnerProvidersInner {
  /// Returns a new [ResourceDnsStatusHostnamesInnerProvidersInner] instance.
  ResourceDnsStatusHostnamesInnerProvidersInner({
    this.integrationTokenUuid,
    this.integrationTokenName,
    this.zone,
    this.automaticDns,
    this.proxiedDns,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? integrationTokenUuid;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? integrationTokenName;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? zone;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? automaticDns;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? proxiedDns;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ResourceDnsStatusHostnamesInnerProvidersInner &&
    other.integrationTokenUuid == integrationTokenUuid &&
    other.integrationTokenName == integrationTokenName &&
    other.zone == zone &&
    other.automaticDns == automaticDns &&
    other.proxiedDns == proxiedDns;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (integrationTokenUuid == null ? 0 : integrationTokenUuid!.hashCode) +
    (integrationTokenName == null ? 0 : integrationTokenName!.hashCode) +
    (zone == null ? 0 : zone!.hashCode) +
    (automaticDns == null ? 0 : automaticDns!.hashCode) +
    (proxiedDns == null ? 0 : proxiedDns!.hashCode);

  @override
  String toString() => 'ResourceDnsStatusHostnamesInnerProvidersInner[integrationTokenUuid=$integrationTokenUuid, integrationTokenName=$integrationTokenName, zone=$zone, automaticDns=$automaticDns, proxiedDns=$proxiedDns]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.integrationTokenUuid != null) {
      json[r'integration_token_uuid'] = this.integrationTokenUuid;
    } else {
      json[r'integration_token_uuid'] = null;
    }
    if (this.integrationTokenName != null) {
      json[r'integration_token_name'] = this.integrationTokenName;
    } else {
      json[r'integration_token_name'] = null;
    }
    if (this.zone != null) {
      json[r'zone'] = this.zone;
    } else {
      json[r'zone'] = null;
    }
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
    return json;
  }

  /// Returns a new [ResourceDnsStatusHostnamesInnerProvidersInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ResourceDnsStatusHostnamesInnerProvidersInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ResourceDnsStatusHostnamesInnerProvidersInner[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ResourceDnsStatusHostnamesInnerProvidersInner[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ResourceDnsStatusHostnamesInnerProvidersInner(
        integrationTokenUuid: mapValueOfType<String>(json, r'integration_token_uuid'),
        integrationTokenName: mapValueOfType<String>(json, r'integration_token_name'),
        zone: mapValueOfType<String>(json, r'zone'),
        automaticDns: mapValueOfType<bool>(json, r'automatic_dns'),
        proxiedDns: mapValueOfType<bool>(json, r'proxied_dns'),
      );
    }
    return null;
  }

  static List<ResourceDnsStatusHostnamesInnerProvidersInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ResourceDnsStatusHostnamesInnerProvidersInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResourceDnsStatusHostnamesInnerProvidersInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ResourceDnsStatusHostnamesInnerProvidersInner> mapFromJson(dynamic json) {
    final map = <String, ResourceDnsStatusHostnamesInnerProvidersInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ResourceDnsStatusHostnamesInnerProvidersInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ResourceDnsStatusHostnamesInnerProvidersInner-objects as value to a dart map
  static Map<String, List<ResourceDnsStatusHostnamesInnerProvidersInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ResourceDnsStatusHostnamesInnerProvidersInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ResourceDnsStatusHostnamesInnerProvidersInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

