//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ReplaceDnsRecordRequest {
  /// Returns a new [ReplaceDnsRecordRequest] instance.
  ReplaceDnsRecordRequest({
    required this.hostname,
    this.integrationTokenUuid,
    required this.recordId,
    required this.current,
    this.address,
  });

  /// A saved domain of the resource.
  String hostname;

  /// Cloudflare token to use. Required when several tokens manage the zone of the hostname.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? integrationTokenUuid;

  /// conflict.record_id from the 409 response of the create request.
  String recordId;

  /// conflict.current from the 409 response. The record is replaced only when it still has this value.
  String current;

  /// A public address of the server. Default: default_address of the DNS status.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? address;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReplaceDnsRecordRequest &&
    other.hostname == hostname &&
    other.integrationTokenUuid == integrationTokenUuid &&
    other.recordId == recordId &&
    other.current == current &&
    other.address == address;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (hostname.hashCode) +
    (integrationTokenUuid == null ? 0 : integrationTokenUuid!.hashCode) +
    (recordId.hashCode) +
    (current.hashCode) +
    (address == null ? 0 : address!.hashCode);

  @override
  String toString() => 'ReplaceDnsRecordRequest[hostname=$hostname, integrationTokenUuid=$integrationTokenUuid, recordId=$recordId, current=$current, address=$address]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'hostname'] = this.hostname;
    if (this.integrationTokenUuid != null) {
      json[r'integration_token_uuid'] = this.integrationTokenUuid;
    } else {
      json[r'integration_token_uuid'] = null;
    }
      json[r'record_id'] = this.recordId;
      json[r'current'] = this.current;
    if (this.address != null) {
      json[r'address'] = this.address;
    } else {
      json[r'address'] = null;
    }
    return json;
  }

  /// Returns a new [ReplaceDnsRecordRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReplaceDnsRecordRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ReplaceDnsRecordRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ReplaceDnsRecordRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ReplaceDnsRecordRequest(
        hostname: mapValueOfType<String>(json, r'hostname')!,
        integrationTokenUuid: mapValueOfType<String>(json, r'integration_token_uuid'),
        recordId: mapValueOfType<String>(json, r'record_id')!,
        current: mapValueOfType<String>(json, r'current')!,
        address: mapValueOfType<String>(json, r'address'),
      );
    }
    return null;
  }

  static List<ReplaceDnsRecordRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReplaceDnsRecordRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReplaceDnsRecordRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReplaceDnsRecordRequest> mapFromJson(dynamic json) {
    final map = <String, ReplaceDnsRecordRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReplaceDnsRecordRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReplaceDnsRecordRequest-objects as value to a dart map
  static Map<String, List<ReplaceDnsRecordRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReplaceDnsRecordRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReplaceDnsRecordRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'hostname',
    'record_id',
    'current',
  };
}

