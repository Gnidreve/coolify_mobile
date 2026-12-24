//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ListDnsZones200ResponseInner {
  /// Returns a new [ListDnsZones200ResponseInner] instance.
  ListDnsZones200ResponseInner({
    this.zone,
    this.accountName,
    this.integrationTokenUuid,
    this.integrationTokenName,
    this.managedRecordsCount,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? zone;

  Object? accountName;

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
  int? managedRecordsCount;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ListDnsZones200ResponseInner &&
    other.zone == zone &&
    other.accountName == accountName &&
    other.integrationTokenUuid == integrationTokenUuid &&
    other.integrationTokenName == integrationTokenName &&
    other.managedRecordsCount == managedRecordsCount;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (zone == null ? 0 : zone!.hashCode) +
    (accountName == null ? 0 : accountName!.hashCode) +
    (integrationTokenUuid == null ? 0 : integrationTokenUuid!.hashCode) +
    (integrationTokenName == null ? 0 : integrationTokenName!.hashCode) +
    (managedRecordsCount == null ? 0 : managedRecordsCount!.hashCode);

  @override
  String toString() => 'ListDnsZones200ResponseInner[zone=$zone, accountName=$accountName, integrationTokenUuid=$integrationTokenUuid, integrationTokenName=$integrationTokenName, managedRecordsCount=$managedRecordsCount]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.zone != null) {
      json[r'zone'] = this.zone;
    } else {
      json[r'zone'] = null;
    }
    if (this.accountName != null) {
      json[r'account_name'] = this.accountName;
    } else {
      json[r'account_name'] = null;
    }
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
    if (this.managedRecordsCount != null) {
      json[r'managed_records_count'] = this.managedRecordsCount;
    } else {
      json[r'managed_records_count'] = null;
    }
    return json;
  }

  /// Returns a new [ListDnsZones200ResponseInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ListDnsZones200ResponseInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ListDnsZones200ResponseInner[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ListDnsZones200ResponseInner[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ListDnsZones200ResponseInner(
        zone: mapValueOfType<String>(json, r'zone'),
        accountName: mapValueOfType<Object>(json, r'account_name'),
        integrationTokenUuid: mapValueOfType<String>(json, r'integration_token_uuid'),
        integrationTokenName: mapValueOfType<String>(json, r'integration_token_name'),
        managedRecordsCount: mapValueOfType<int>(json, r'managed_records_count'),
      );
    }
    return null;
  }

  static List<ListDnsZones200ResponseInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ListDnsZones200ResponseInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ListDnsZones200ResponseInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ListDnsZones200ResponseInner> mapFromJson(dynamic json) {
    final map = <String, ListDnsZones200ResponseInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ListDnsZones200ResponseInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ListDnsZones200ResponseInner-objects as value to a dart map
  static Map<String, List<ListDnsZones200ResponseInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ListDnsZones200ResponseInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ListDnsZones200ResponseInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

