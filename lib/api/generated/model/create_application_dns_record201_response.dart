//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CreateApplicationDnsRecord201Response {
  /// Returns a new [CreateApplicationDnsRecord201Response] instance.
  CreateApplicationDnsRecord201Response({
    this.record,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  ManagedDnsRecord? record;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateApplicationDnsRecord201Response &&
    other.record == record;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (record == null ? 0 : record!.hashCode);

  @override
  String toString() => 'CreateApplicationDnsRecord201Response[record=$record]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.record != null) {
      json[r'record'] = this.record;
    } else {
      json[r'record'] = null;
    }
    return json;
  }

  /// Returns a new [CreateApplicationDnsRecord201Response] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateApplicationDnsRecord201Response? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CreateApplicationDnsRecord201Response[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "CreateApplicationDnsRecord201Response[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return CreateApplicationDnsRecord201Response(
        record: ManagedDnsRecord.fromJson(json[r'record']),
      );
    }
    return null;
  }

  static List<CreateApplicationDnsRecord201Response> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateApplicationDnsRecord201Response>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateApplicationDnsRecord201Response.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateApplicationDnsRecord201Response> mapFromJson(dynamic json) {
    final map = <String, CreateApplicationDnsRecord201Response>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateApplicationDnsRecord201Response.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateApplicationDnsRecord201Response-objects as value to a dart map
  static Map<String, List<CreateApplicationDnsRecord201Response>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateApplicationDnsRecord201Response>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateApplicationDnsRecord201Response.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

