//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CreateDigitaloceanServer502Response {
  /// Returns a new [CreateDigitaloceanServer502Response] instance.
  CreateDigitaloceanServer502Response({
    this.message,
    this.providerStatus,
    this.providerErrorCode,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? message;

  /// The HTTP status from the cloud provider API.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? providerStatus;

  /// The error code from the cloud provider API, if it has one.
  Object? providerErrorCode;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateDigitaloceanServer502Response &&
    other.message == message &&
    other.providerStatus == providerStatus &&
    other.providerErrorCode == providerErrorCode;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (message == null ? 0 : message!.hashCode) +
    (providerStatus == null ? 0 : providerStatus!.hashCode) +
    (providerErrorCode == null ? 0 : providerErrorCode!.hashCode);

  @override
  String toString() => 'CreateDigitaloceanServer502Response[message=$message, providerStatus=$providerStatus, providerErrorCode=$providerErrorCode]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.message != null) {
      json[r'message'] = this.message;
    } else {
      json[r'message'] = null;
    }
    if (this.providerStatus != null) {
      json[r'provider_status'] = this.providerStatus;
    } else {
      json[r'provider_status'] = null;
    }
    if (this.providerErrorCode != null) {
      json[r'provider_error_code'] = this.providerErrorCode;
    } else {
      json[r'provider_error_code'] = null;
    }
    return json;
  }

  /// Returns a new [CreateDigitaloceanServer502Response] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateDigitaloceanServer502Response? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CreateDigitaloceanServer502Response[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "CreateDigitaloceanServer502Response[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return CreateDigitaloceanServer502Response(
        message: mapValueOfType<String>(json, r'message'),
        providerStatus: mapValueOfType<int>(json, r'provider_status'),
        providerErrorCode: mapValueOfType<Object>(json, r'provider_error_code'),
      );
    }
    return null;
  }

  static List<CreateDigitaloceanServer502Response> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateDigitaloceanServer502Response>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateDigitaloceanServer502Response.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateDigitaloceanServer502Response> mapFromJson(dynamic json) {
    final map = <String, CreateDigitaloceanServer502Response>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateDigitaloceanServer502Response.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateDigitaloceanServer502Response-objects as value to a dart map
  static Map<String, List<CreateDigitaloceanServer502Response>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateDigitaloceanServer502Response>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateDigitaloceanServer502Response.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

