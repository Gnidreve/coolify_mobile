//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ManagedDnsRecord {
  /// Returns a new [ManagedDnsRecord] instance.
  ManagedDnsRecord({
    this.uuid,
    this.hostname,
    this.type,
    this.address,
    this.owned,
    this.integrationTokenUuid,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? uuid;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? hostname;

  ManagedDnsRecordTypeEnum? type;

  /// Server IP address that the record points to.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? address;

  /// Coolify created the record, so it can delete it.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? owned;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? integrationTokenUuid;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ManagedDnsRecord &&
    other.uuid == uuid &&
    other.hostname == hostname &&
    other.type == type &&
    other.address == address &&
    other.owned == owned &&
    other.integrationTokenUuid == integrationTokenUuid;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (uuid == null ? 0 : uuid!.hashCode) +
    (hostname == null ? 0 : hostname!.hashCode) +
    (type == null ? 0 : type!.hashCode) +
    (address == null ? 0 : address!.hashCode) +
    (owned == null ? 0 : owned!.hashCode) +
    (integrationTokenUuid == null ? 0 : integrationTokenUuid!.hashCode);

  @override
  String toString() => 'ManagedDnsRecord[uuid=$uuid, hostname=$hostname, type=$type, address=$address, owned=$owned, integrationTokenUuid=$integrationTokenUuid]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.uuid != null) {
      json[r'uuid'] = this.uuid;
    } else {
      json[r'uuid'] = null;
    }
    if (this.hostname != null) {
      json[r'hostname'] = this.hostname;
    } else {
      json[r'hostname'] = null;
    }
    if (this.type != null) {
      json[r'type'] = this.type;
    } else {
      json[r'type'] = null;
    }
    if (this.address != null) {
      json[r'address'] = this.address;
    } else {
      json[r'address'] = null;
    }
    if (this.owned != null) {
      json[r'owned'] = this.owned;
    } else {
      json[r'owned'] = null;
    }
    if (this.integrationTokenUuid != null) {
      json[r'integration_token_uuid'] = this.integrationTokenUuid;
    } else {
      json[r'integration_token_uuid'] = null;
    }
    return json;
  }

  /// Returns a new [ManagedDnsRecord] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ManagedDnsRecord? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ManagedDnsRecord[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ManagedDnsRecord[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ManagedDnsRecord(
        uuid: mapValueOfType<String>(json, r'uuid'),
        hostname: mapValueOfType<String>(json, r'hostname'),
        type: ManagedDnsRecordTypeEnum.fromJson(json[r'type']),
        address: mapValueOfType<String>(json, r'address'),
        owned: mapValueOfType<bool>(json, r'owned'),
        integrationTokenUuid: mapValueOfType<String>(json, r'integration_token_uuid'),
      );
    }
    return null;
  }

  static List<ManagedDnsRecord> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ManagedDnsRecord>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ManagedDnsRecord.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ManagedDnsRecord> mapFromJson(dynamic json) {
    final map = <String, ManagedDnsRecord>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ManagedDnsRecord.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ManagedDnsRecord-objects as value to a dart map
  static Map<String, List<ManagedDnsRecord>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ManagedDnsRecord>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ManagedDnsRecord.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class ManagedDnsRecordTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const ManagedDnsRecordTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const A = ManagedDnsRecordTypeEnum._(r'A');
  static const AAAA = ManagedDnsRecordTypeEnum._(r'AAAA');

  /// List of all possible values in this [enum][ManagedDnsRecordTypeEnum].
  static const values = <ManagedDnsRecordTypeEnum>[
    A,
    AAAA,
  ];

  static ManagedDnsRecordTypeEnum? fromJson(dynamic value) => ManagedDnsRecordTypeEnumTypeTransformer().decode(value);

  static List<ManagedDnsRecordTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ManagedDnsRecordTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ManagedDnsRecordTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ManagedDnsRecordTypeEnum] to String,
/// and [decode] dynamic data back to [ManagedDnsRecordTypeEnum].
class ManagedDnsRecordTypeEnumTypeTransformer {
  factory ManagedDnsRecordTypeEnumTypeTransformer() => _instance ??= const ManagedDnsRecordTypeEnumTypeTransformer._();

  const ManagedDnsRecordTypeEnumTypeTransformer._();

  String encode(ManagedDnsRecordTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ManagedDnsRecordTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ManagedDnsRecordTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'A': return ManagedDnsRecordTypeEnum.A;
        case r'AAAA': return ManagedDnsRecordTypeEnum.AAAA;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ManagedDnsRecordTypeEnumTypeTransformer] instance.
  static ManagedDnsRecordTypeEnumTypeTransformer? _instance;
}


