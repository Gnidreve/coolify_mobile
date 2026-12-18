//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ResourceDnsStatus {
  /// Returns a new [ResourceDnsStatus] instance.
  ResourceDnsStatus({
    this.defaultAddress,
    this.publicAddresses = const [],
    this.hostnames = const [],
  });

  /// Address of a new record when none is given: the first public server address. Null when the server has no public address.
  Object? defaultAddress;

  List<String> publicAddresses;

  List<ResourceDnsStatusHostnamesInner> hostnames;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ResourceDnsStatus &&
    other.defaultAddress == defaultAddress &&
    _deepEquality.equals(other.publicAddresses, publicAddresses) &&
    _deepEquality.equals(other.hostnames, hostnames);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (defaultAddress == null ? 0 : defaultAddress!.hashCode) +
    (publicAddresses.hashCode) +
    (hostnames.hashCode);

  @override
  String toString() => 'ResourceDnsStatus[defaultAddress=$defaultAddress, publicAddresses=$publicAddresses, hostnames=$hostnames]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.defaultAddress != null) {
      json[r'default_address'] = this.defaultAddress;
    } else {
      json[r'default_address'] = null;
    }
      json[r'public_addresses'] = this.publicAddresses;
      json[r'hostnames'] = this.hostnames;
    return json;
  }

  /// Returns a new [ResourceDnsStatus] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ResourceDnsStatus? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ResourceDnsStatus[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ResourceDnsStatus[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ResourceDnsStatus(
        defaultAddress: mapValueOfType<Object>(json, r'default_address'),
        publicAddresses: json[r'public_addresses'] is Iterable
            ? (json[r'public_addresses'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        hostnames: ResourceDnsStatusHostnamesInner.listFromJson(json[r'hostnames']),
      );
    }
    return null;
  }

  static List<ResourceDnsStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ResourceDnsStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResourceDnsStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ResourceDnsStatus> mapFromJson(dynamic json) {
    final map = <String, ResourceDnsStatus>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ResourceDnsStatus.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ResourceDnsStatus-objects as value to a dart map
  static Map<String, List<ResourceDnsStatus>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ResourceDnsStatus>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ResourceDnsStatus.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

