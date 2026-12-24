//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class IntegrationToken {
  /// Returns a new [IntegrationToken] instance.
  IntegrationToken({
    this.uuid,
    this.name,
    this.provider,
    this.capabilities = const [],
    this.automaticDns,
    this.proxiedDns,
    this.dnsZonesCount,
    this.zonesSyncedAt,
    this.createdAt,
    this.updatedAt,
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
  String? name;

  IntegrationTokenProviderEnum? provider;

  /// Allowed items: dns, tunnel, secrets.
  List<String> capabilities;

  /// Cloudflare only. Create DNS records when a domain is added.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? automaticDns;

  /// Cloudflare only. Create new records proxied (orange cloud).
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? proxiedDns;

  /// Cloudflare only.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? dnsZonesCount;

  /// Cloudflare only.
  Object? zonesSyncedAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? createdAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is IntegrationToken &&
    other.uuid == uuid &&
    other.name == name &&
    other.provider == provider &&
    _deepEquality.equals(other.capabilities, capabilities) &&
    other.automaticDns == automaticDns &&
    other.proxiedDns == proxiedDns &&
    other.dnsZonesCount == dnsZonesCount &&
    other.zonesSyncedAt == zonesSyncedAt &&
    other.createdAt == createdAt &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (uuid == null ? 0 : uuid!.hashCode) +
    (name == null ? 0 : name!.hashCode) +
    (provider == null ? 0 : provider!.hashCode) +
    (capabilities.hashCode) +
    (automaticDns == null ? 0 : automaticDns!.hashCode) +
    (proxiedDns == null ? 0 : proxiedDns!.hashCode) +
    (dnsZonesCount == null ? 0 : dnsZonesCount!.hashCode) +
    (zonesSyncedAt == null ? 0 : zonesSyncedAt!.hashCode) +
    (createdAt == null ? 0 : createdAt!.hashCode) +
    (updatedAt == null ? 0 : updatedAt!.hashCode);

  @override
  String toString() => 'IntegrationToken[uuid=$uuid, name=$name, provider=$provider, capabilities=$capabilities, automaticDns=$automaticDns, proxiedDns=$proxiedDns, dnsZonesCount=$dnsZonesCount, zonesSyncedAt=$zonesSyncedAt, createdAt=$createdAt, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.uuid != null) {
      json[r'uuid'] = this.uuid;
    } else {
      json[r'uuid'] = null;
    }
    if (this.name != null) {
      json[r'name'] = this.name;
    } else {
      json[r'name'] = null;
    }
    if (this.provider != null) {
      json[r'provider'] = this.provider;
    } else {
      json[r'provider'] = null;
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
    if (this.dnsZonesCount != null) {
      json[r'dns_zones_count'] = this.dnsZonesCount;
    } else {
      json[r'dns_zones_count'] = null;
    }
    if (this.zonesSyncedAt != null) {
      json[r'zones_synced_at'] = this.zonesSyncedAt;
    } else {
      json[r'zones_synced_at'] = null;
    }
    if (this.createdAt != null) {
      json[r'created_at'] = this.createdAt;
    } else {
      json[r'created_at'] = null;
    }
    if (this.updatedAt != null) {
      json[r'updated_at'] = this.updatedAt;
    } else {
      json[r'updated_at'] = null;
    }
    return json;
  }

  /// Returns a new [IntegrationToken] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static IntegrationToken? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "IntegrationToken[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "IntegrationToken[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return IntegrationToken(
        uuid: mapValueOfType<String>(json, r'uuid'),
        name: mapValueOfType<String>(json, r'name'),
        provider: IntegrationTokenProviderEnum.fromJson(json[r'provider']),
        capabilities: json[r'capabilities'] is Iterable
            ? (json[r'capabilities'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        automaticDns: mapValueOfType<bool>(json, r'automatic_dns'),
        proxiedDns: mapValueOfType<bool>(json, r'proxied_dns'),
        dnsZonesCount: mapValueOfType<int>(json, r'dns_zones_count'),
        zonesSyncedAt: mapValueOfType<Object>(json, r'zones_synced_at'),
        createdAt: mapValueOfType<String>(json, r'created_at'),
        updatedAt: mapValueOfType<String>(json, r'updated_at'),
      );
    }
    return null;
  }

  static List<IntegrationToken> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <IntegrationToken>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = IntegrationToken.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, IntegrationToken> mapFromJson(dynamic json) {
    final map = <String, IntegrationToken>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = IntegrationToken.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of IntegrationToken-objects as value to a dart map
  static Map<String, List<IntegrationToken>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<IntegrationToken>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = IntegrationToken.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class IntegrationTokenProviderEnum {
  /// Instantiate a new enum with the provided [value].
  const IntegrationTokenProviderEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const cloudflare = IntegrationTokenProviderEnum._(r'cloudflare');
  static const doppler = IntegrationTokenProviderEnum._(r'doppler');
  static const infisical = IntegrationTokenProviderEnum._(r'infisical');
  static const vault = IntegrationTokenProviderEnum._(r'vault');

  /// List of all possible values in this [enum][IntegrationTokenProviderEnum].
  static const values = <IntegrationTokenProviderEnum>[
    cloudflare,
    doppler,
    infisical,
    vault,
  ];

  static IntegrationTokenProviderEnum? fromJson(dynamic value) => IntegrationTokenProviderEnumTypeTransformer().decode(value);

  static List<IntegrationTokenProviderEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <IntegrationTokenProviderEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = IntegrationTokenProviderEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [IntegrationTokenProviderEnum] to String,
/// and [decode] dynamic data back to [IntegrationTokenProviderEnum].
class IntegrationTokenProviderEnumTypeTransformer {
  factory IntegrationTokenProviderEnumTypeTransformer() => _instance ??= const IntegrationTokenProviderEnumTypeTransformer._();

  const IntegrationTokenProviderEnumTypeTransformer._();

  String encode(IntegrationTokenProviderEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a IntegrationTokenProviderEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  IntegrationTokenProviderEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'cloudflare': return IntegrationTokenProviderEnum.cloudflare;
        case r'doppler': return IntegrationTokenProviderEnum.doppler;
        case r'infisical': return IntegrationTokenProviderEnum.infisical;
        case r'vault': return IntegrationTokenProviderEnum.vault;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [IntegrationTokenProviderEnumTypeTransformer] instance.
  static IntegrationTokenProviderEnumTypeTransformer? _instance;
}


