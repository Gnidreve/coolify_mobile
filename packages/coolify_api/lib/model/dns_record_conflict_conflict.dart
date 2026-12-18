//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DnsRecordConflictConflict {
  /// Returns a new [DnsRecordConflictConflict] instance.
  DnsRecordConflictConflict({
    this.recordId,
    this.current,
    this.proposed,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? recordId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? current;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? proposed;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DnsRecordConflictConflict &&
    other.recordId == recordId &&
    other.current == current &&
    other.proposed == proposed;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (recordId == null ? 0 : recordId!.hashCode) +
    (current == null ? 0 : current!.hashCode) +
    (proposed == null ? 0 : proposed!.hashCode);

  @override
  String toString() => 'DnsRecordConflictConflict[recordId=$recordId, current=$current, proposed=$proposed]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.recordId != null) {
      json[r'record_id'] = this.recordId;
    } else {
      json[r'record_id'] = null;
    }
    if (this.current != null) {
      json[r'current'] = this.current;
    } else {
      json[r'current'] = null;
    }
    if (this.proposed != null) {
      json[r'proposed'] = this.proposed;
    } else {
      json[r'proposed'] = null;
    }
    return json;
  }

  /// Returns a new [DnsRecordConflictConflict] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DnsRecordConflictConflict? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DnsRecordConflictConflict[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "DnsRecordConflictConflict[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return DnsRecordConflictConflict(
        recordId: mapValueOfType<String>(json, r'record_id'),
        current: mapValueOfType<String>(json, r'current'),
        proposed: mapValueOfType<String>(json, r'proposed'),
      );
    }
    return null;
  }

  static List<DnsRecordConflictConflict> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DnsRecordConflictConflict>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DnsRecordConflictConflict.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DnsRecordConflictConflict> mapFromJson(dynamic json) {
    final map = <String, DnsRecordConflictConflict>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DnsRecordConflictConflict.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DnsRecordConflictConflict-objects as value to a dart map
  static Map<String, List<DnsRecordConflictConflict>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DnsRecordConflictConflict>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DnsRecordConflictConflict.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

