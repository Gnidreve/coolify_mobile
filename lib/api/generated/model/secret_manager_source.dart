//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SecretManagerSource {
  /// Returns a new [SecretManagerSource] instance.
  SecretManagerSource({
    this.linked,
    this.integrationTokenUuid,
    this.provider,
    this.settings,
    this.availableTokens = const [],
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? linked;

  Object? integrationTokenUuid;

  SecretManagerSourceProviderEnum? provider;

  /// Doppler: project, config. Infisical: project_id, environment, secret_path. Vault: mount, path.
  Object? settings;

  List<SecretManagerSourceAvailableTokensInner> availableTokens;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SecretManagerSource &&
    other.linked == linked &&
    other.integrationTokenUuid == integrationTokenUuid &&
    other.provider == provider &&
    other.settings == settings &&
    _deepEquality.equals(other.availableTokens, availableTokens);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (linked == null ? 0 : linked!.hashCode) +
    (integrationTokenUuid == null ? 0 : integrationTokenUuid!.hashCode) +
    (provider == null ? 0 : provider!.hashCode) +
    (settings == null ? 0 : settings!.hashCode) +
    (availableTokens.hashCode);

  @override
  String toString() => 'SecretManagerSource[linked=$linked, integrationTokenUuid=$integrationTokenUuid, provider=$provider, settings=$settings, availableTokens=$availableTokens]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.linked != null) {
      json[r'linked'] = this.linked;
    } else {
      json[r'linked'] = null;
    }
    if (this.integrationTokenUuid != null) {
      json[r'integration_token_uuid'] = this.integrationTokenUuid;
    } else {
      json[r'integration_token_uuid'] = null;
    }
    if (this.provider != null) {
      json[r'provider'] = this.provider;
    } else {
      json[r'provider'] = null;
    }
    if (this.settings != null) {
      json[r'settings'] = this.settings;
    } else {
      json[r'settings'] = null;
    }
      json[r'available_tokens'] = this.availableTokens;
    return json;
  }

  /// Returns a new [SecretManagerSource] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SecretManagerSource? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SecretManagerSource[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "SecretManagerSource[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return SecretManagerSource(
        linked: mapValueOfType<bool>(json, r'linked'),
        integrationTokenUuid: mapValueOfType<Object>(json, r'integration_token_uuid'),
        provider: SecretManagerSourceProviderEnum.fromJson(json[r'provider']),
        settings: mapValueOfType<Object>(json, r'settings'),
        availableTokens: SecretManagerSourceAvailableTokensInner.listFromJson(json[r'available_tokens']),
      );
    }
    return null;
  }

  static List<SecretManagerSource> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SecretManagerSource>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SecretManagerSource.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SecretManagerSource> mapFromJson(dynamic json) {
    final map = <String, SecretManagerSource>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SecretManagerSource.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SecretManagerSource-objects as value to a dart map
  static Map<String, List<SecretManagerSource>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SecretManagerSource>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SecretManagerSource.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class SecretManagerSourceProviderEnum {
  /// Instantiate a new enum with the provided [value].
  const SecretManagerSourceProviderEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const doppler = SecretManagerSourceProviderEnum._(r'doppler');
  static const infisical = SecretManagerSourceProviderEnum._(r'infisical');
  static const vault = SecretManagerSourceProviderEnum._(r'vault');

  /// List of all possible values in this [enum][SecretManagerSourceProviderEnum].
  static const values = <SecretManagerSourceProviderEnum>[
    doppler,
    infisical,
    vault,
  ];

  static SecretManagerSourceProviderEnum? fromJson(dynamic value) => SecretManagerSourceProviderEnumTypeTransformer().decode(value);

  static List<SecretManagerSourceProviderEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SecretManagerSourceProviderEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SecretManagerSourceProviderEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SecretManagerSourceProviderEnum] to String,
/// and [decode] dynamic data back to [SecretManagerSourceProviderEnum].
class SecretManagerSourceProviderEnumTypeTransformer {
  factory SecretManagerSourceProviderEnumTypeTransformer() => _instance ??= const SecretManagerSourceProviderEnumTypeTransformer._();

  const SecretManagerSourceProviderEnumTypeTransformer._();

  String encode(SecretManagerSourceProviderEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a SecretManagerSourceProviderEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SecretManagerSourceProviderEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'doppler': return SecretManagerSourceProviderEnum.doppler;
        case r'infisical': return SecretManagerSourceProviderEnum.infisical;
        case r'vault': return SecretManagerSourceProviderEnum.vault;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [SecretManagerSourceProviderEnumTypeTransformer] instance.
  static SecretManagerSourceProviderEnumTypeTransformer? _instance;
}


