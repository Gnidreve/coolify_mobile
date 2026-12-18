//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PrivateKey {
  /// Returns a new [PrivateKey] instance.
  PrivateKey({
    this.id,
    this.uuid,
    this.name,
    this.description,
    this.privateKey,
    this.publicKey,
    this.fingerprint,
    this.keyType,
    this.keyBits,
    this.isWeak,
    this.isGitRelated,
    this.teamId,
    this.createdAt,
    this.updatedAt,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? id;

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

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? description;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? privateKey;

  /// The public key of the private key.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? publicKey;

  /// The fingerprint of the private key.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? fingerprint;

  /// The type of the key. Null when the key cannot be loaded.
  PrivateKeyKeyTypeEnum? keyType;

  /// The size of the key in bits. Null when the key cannot be loaded.
  int? keyBits;

  /// True for RSA keys with fewer than 3072 bits and for DSA keys. Rotate these keys.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isWeak;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isGitRelated;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? teamId;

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
  bool operator ==(Object other) => identical(this, other) || other is PrivateKey &&
    other.id == id &&
    other.uuid == uuid &&
    other.name == name &&
    other.description == description &&
    other.privateKey == privateKey &&
    other.publicKey == publicKey &&
    other.fingerprint == fingerprint &&
    other.keyType == keyType &&
    other.keyBits == keyBits &&
    other.isWeak == isWeak &&
    other.isGitRelated == isGitRelated &&
    other.teamId == teamId &&
    other.createdAt == createdAt &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id == null ? 0 : id!.hashCode) +
    (uuid == null ? 0 : uuid!.hashCode) +
    (name == null ? 0 : name!.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (privateKey == null ? 0 : privateKey!.hashCode) +
    (publicKey == null ? 0 : publicKey!.hashCode) +
    (fingerprint == null ? 0 : fingerprint!.hashCode) +
    (keyType == null ? 0 : keyType!.hashCode) +
    (keyBits == null ? 0 : keyBits!.hashCode) +
    (isWeak == null ? 0 : isWeak!.hashCode) +
    (isGitRelated == null ? 0 : isGitRelated!.hashCode) +
    (teamId == null ? 0 : teamId!.hashCode) +
    (createdAt == null ? 0 : createdAt!.hashCode) +
    (updatedAt == null ? 0 : updatedAt!.hashCode);

  @override
  String toString() => 'PrivateKey[id=$id, uuid=$uuid, name=$name, description=$description, privateKey=$privateKey, publicKey=$publicKey, fingerprint=$fingerprint, keyType=$keyType, keyBits=$keyBits, isWeak=$isWeak, isGitRelated=$isGitRelated, teamId=$teamId, createdAt=$createdAt, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.id != null) {
      json[r'id'] = this.id;
    } else {
      json[r'id'] = null;
    }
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
    if (this.description != null) {
      json[r'description'] = this.description;
    } else {
      json[r'description'] = null;
    }
    if (this.privateKey != null) {
      json[r'private_key'] = this.privateKey;
    } else {
      json[r'private_key'] = null;
    }
    if (this.publicKey != null) {
      json[r'public_key'] = this.publicKey;
    } else {
      json[r'public_key'] = null;
    }
    if (this.fingerprint != null) {
      json[r'fingerprint'] = this.fingerprint;
    } else {
      json[r'fingerprint'] = null;
    }
    if (this.keyType != null) {
      json[r'key_type'] = this.keyType;
    } else {
      json[r'key_type'] = null;
    }
    if (this.keyBits != null) {
      json[r'key_bits'] = this.keyBits;
    } else {
      json[r'key_bits'] = null;
    }
    if (this.isWeak != null) {
      json[r'is_weak'] = this.isWeak;
    } else {
      json[r'is_weak'] = null;
    }
    if (this.isGitRelated != null) {
      json[r'is_git_related'] = this.isGitRelated;
    } else {
      json[r'is_git_related'] = null;
    }
    if (this.teamId != null) {
      json[r'team_id'] = this.teamId;
    } else {
      json[r'team_id'] = null;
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

  /// Returns a new [PrivateKey] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PrivateKey? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PrivateKey[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "PrivateKey[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return PrivateKey(
        id: mapValueOfType<int>(json, r'id'),
        uuid: mapValueOfType<String>(json, r'uuid'),
        name: mapValueOfType<String>(json, r'name'),
        description: mapValueOfType<String>(json, r'description'),
        privateKey: mapValueOfType<String>(json, r'private_key'),
        publicKey: mapValueOfType<String>(json, r'public_key'),
        fingerprint: mapValueOfType<String>(json, r'fingerprint'),
        keyType: PrivateKeyKeyTypeEnum.fromJson(json[r'key_type']),
        keyBits: mapValueOfType<int>(json, r'key_bits'),
        isWeak: mapValueOfType<bool>(json, r'is_weak'),
        isGitRelated: mapValueOfType<bool>(json, r'is_git_related'),
        teamId: mapValueOfType<int>(json, r'team_id'),
        createdAt: mapValueOfType<String>(json, r'created_at'),
        updatedAt: mapValueOfType<String>(json, r'updated_at'),
      );
    }
    return null;
  }

  static List<PrivateKey> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PrivateKey>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PrivateKey.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PrivateKey> mapFromJson(dynamic json) {
    final map = <String, PrivateKey>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PrivateKey.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PrivateKey-objects as value to a dart map
  static Map<String, List<PrivateKey>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PrivateKey>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PrivateKey.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

/// The type of the key. Null when the key cannot be loaded.
class PrivateKeyKeyTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const PrivateKeyKeyTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const ed25519 = PrivateKeyKeyTypeEnum._(r'ed25519');
  static const ecdsa = PrivateKeyKeyTypeEnum._(r'ecdsa');
  static const rsa = PrivateKeyKeyTypeEnum._(r'rsa');
  static const dsa = PrivateKeyKeyTypeEnum._(r'dsa');

  /// List of all possible values in this [enum][PrivateKeyKeyTypeEnum].
  static const values = <PrivateKeyKeyTypeEnum>[
    ed25519,
    ecdsa,
    rsa,
    dsa,
  ];

  static PrivateKeyKeyTypeEnum? fromJson(dynamic value) => PrivateKeyKeyTypeEnumTypeTransformer().decode(value);

  static List<PrivateKeyKeyTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PrivateKeyKeyTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PrivateKeyKeyTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PrivateKeyKeyTypeEnum] to String,
/// and [decode] dynamic data back to [PrivateKeyKeyTypeEnum].
class PrivateKeyKeyTypeEnumTypeTransformer {
  factory PrivateKeyKeyTypeEnumTypeTransformer() => _instance ??= const PrivateKeyKeyTypeEnumTypeTransformer._();

  const PrivateKeyKeyTypeEnumTypeTransformer._();

  String encode(PrivateKeyKeyTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PrivateKeyKeyTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PrivateKeyKeyTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'ed25519': return PrivateKeyKeyTypeEnum.ed25519;
        case r'ecdsa': return PrivateKeyKeyTypeEnum.ecdsa;
        case r'rsa': return PrivateKeyKeyTypeEnum.rsa;
        case r'dsa': return PrivateKeyKeyTypeEnum.dsa;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PrivateKeyKeyTypeEnumTypeTransformer] instance.
  static PrivateKeyKeyTypeEnumTypeTransformer? _instance;
}


