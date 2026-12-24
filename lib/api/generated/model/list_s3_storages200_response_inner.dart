//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ListS3Storages200ResponseInner {
  /// Returns a new [ListS3Storages200ResponseInner] instance.
  ListS3Storages200ResponseInner({
    this.uuid,
    this.type,
    this.name,
    this.description,
    this.endpoint,
    this.bucket,
    this.region,
    this.usePathStyleEndpoint,
    this.skipTlsVerification,
    this.privateKeyUuid,
    this.sftpHostKey,
    this.isUsable,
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
  String? uuid;

  ListS3Storages200ResponseInnerTypeEnum? type;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? name;

  String? description;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? endpoint;

  /// S3 only. Null for the other types.
  String? bucket;

  /// S3 only. The other types have a placeholder value.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? region;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? usePathStyleEndpoint;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? skipTlsVerification;

  /// SFTP only: the UUID of the private key used to log in. Null with a password login.
  String? privateKeyUuid;

  /// SFTP only: the pinned host key of the server, as \"<key type> <base64>\". Saved by the first successful connection test.
  String? sftpHostKey;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isUsable;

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
  bool operator ==(Object other) => identical(this, other) || other is ListS3Storages200ResponseInner &&
    other.uuid == uuid &&
    other.type == type &&
    other.name == name &&
    other.description == description &&
    other.endpoint == endpoint &&
    other.bucket == bucket &&
    other.region == region &&
    other.usePathStyleEndpoint == usePathStyleEndpoint &&
    other.skipTlsVerification == skipTlsVerification &&
    other.privateKeyUuid == privateKeyUuid &&
    other.sftpHostKey == sftpHostKey &&
    other.isUsable == isUsable &&
    other.teamId == teamId &&
    other.createdAt == createdAt &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (uuid == null ? 0 : uuid!.hashCode) +
    (type == null ? 0 : type!.hashCode) +
    (name == null ? 0 : name!.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (endpoint == null ? 0 : endpoint!.hashCode) +
    (bucket == null ? 0 : bucket!.hashCode) +
    (region == null ? 0 : region!.hashCode) +
    (usePathStyleEndpoint == null ? 0 : usePathStyleEndpoint!.hashCode) +
    (skipTlsVerification == null ? 0 : skipTlsVerification!.hashCode) +
    (privateKeyUuid == null ? 0 : privateKeyUuid!.hashCode) +
    (sftpHostKey == null ? 0 : sftpHostKey!.hashCode) +
    (isUsable == null ? 0 : isUsable!.hashCode) +
    (teamId == null ? 0 : teamId!.hashCode) +
    (createdAt == null ? 0 : createdAt!.hashCode) +
    (updatedAt == null ? 0 : updatedAt!.hashCode);

  @override
  String toString() => 'ListS3Storages200ResponseInner[uuid=$uuid, type=$type, name=$name, description=$description, endpoint=$endpoint, bucket=$bucket, region=$region, usePathStyleEndpoint=$usePathStyleEndpoint, skipTlsVerification=$skipTlsVerification, privateKeyUuid=$privateKeyUuid, sftpHostKey=$sftpHostKey, isUsable=$isUsable, teamId=$teamId, createdAt=$createdAt, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.uuid != null) {
      json[r'uuid'] = this.uuid;
    } else {
      json[r'uuid'] = null;
    }
    if (this.type != null) {
      json[r'type'] = this.type;
    } else {
      json[r'type'] = null;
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
    if (this.endpoint != null) {
      json[r'endpoint'] = this.endpoint;
    } else {
      json[r'endpoint'] = null;
    }
    if (this.bucket != null) {
      json[r'bucket'] = this.bucket;
    } else {
      json[r'bucket'] = null;
    }
    if (this.region != null) {
      json[r'region'] = this.region;
    } else {
      json[r'region'] = null;
    }
    if (this.usePathStyleEndpoint != null) {
      json[r'use_path_style_endpoint'] = this.usePathStyleEndpoint;
    } else {
      json[r'use_path_style_endpoint'] = null;
    }
    if (this.skipTlsVerification != null) {
      json[r'skip_tls_verification'] = this.skipTlsVerification;
    } else {
      json[r'skip_tls_verification'] = null;
    }
    if (this.privateKeyUuid != null) {
      json[r'private_key_uuid'] = this.privateKeyUuid;
    } else {
      json[r'private_key_uuid'] = null;
    }
    if (this.sftpHostKey != null) {
      json[r'sftp_host_key'] = this.sftpHostKey;
    } else {
      json[r'sftp_host_key'] = null;
    }
    if (this.isUsable != null) {
      json[r'is_usable'] = this.isUsable;
    } else {
      json[r'is_usable'] = null;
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

  /// Returns a new [ListS3Storages200ResponseInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ListS3Storages200ResponseInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ListS3Storages200ResponseInner[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ListS3Storages200ResponseInner[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ListS3Storages200ResponseInner(
        uuid: mapValueOfType<String>(json, r'uuid'),
        type: ListS3Storages200ResponseInnerTypeEnum.fromJson(json[r'type']),
        name: mapValueOfType<String>(json, r'name'),
        description: mapValueOfType<String>(json, r'description'),
        endpoint: mapValueOfType<String>(json, r'endpoint'),
        bucket: mapValueOfType<String>(json, r'bucket'),
        region: mapValueOfType<String>(json, r'region'),
        usePathStyleEndpoint: mapValueOfType<bool>(json, r'use_path_style_endpoint'),
        skipTlsVerification: mapValueOfType<bool>(json, r'skip_tls_verification'),
        privateKeyUuid: mapValueOfType<String>(json, r'private_key_uuid'),
        sftpHostKey: mapValueOfType<String>(json, r'sftp_host_key'),
        isUsable: mapValueOfType<bool>(json, r'is_usable'),
        teamId: mapValueOfType<int>(json, r'team_id'),
        createdAt: mapValueOfType<String>(json, r'created_at'),
        updatedAt: mapValueOfType<String>(json, r'updated_at'),
      );
    }
    return null;
  }

  static List<ListS3Storages200ResponseInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ListS3Storages200ResponseInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ListS3Storages200ResponseInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ListS3Storages200ResponseInner> mapFromJson(dynamic json) {
    final map = <String, ListS3Storages200ResponseInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ListS3Storages200ResponseInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ListS3Storages200ResponseInner-objects as value to a dart map
  static Map<String, List<ListS3Storages200ResponseInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ListS3Storages200ResponseInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ListS3Storages200ResponseInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class ListS3Storages200ResponseInnerTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const ListS3Storages200ResponseInnerTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const s3 = ListS3Storages200ResponseInnerTypeEnum._(r's3');
  static const sftp = ListS3Storages200ResponseInnerTypeEnum._(r'sftp');
  static const ftps = ListS3Storages200ResponseInnerTypeEnum._(r'ftps');
  static const webdav = ListS3Storages200ResponseInnerTypeEnum._(r'webdav');

  /// List of all possible values in this [enum][ListS3Storages200ResponseInnerTypeEnum].
  static const values = <ListS3Storages200ResponseInnerTypeEnum>[
    s3,
    sftp,
    ftps,
    webdav,
  ];

  static ListS3Storages200ResponseInnerTypeEnum? fromJson(dynamic value) => ListS3Storages200ResponseInnerTypeEnumTypeTransformer().decode(value);

  static List<ListS3Storages200ResponseInnerTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ListS3Storages200ResponseInnerTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ListS3Storages200ResponseInnerTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ListS3Storages200ResponseInnerTypeEnum] to String,
/// and [decode] dynamic data back to [ListS3Storages200ResponseInnerTypeEnum].
class ListS3Storages200ResponseInnerTypeEnumTypeTransformer {
  factory ListS3Storages200ResponseInnerTypeEnumTypeTransformer() => _instance ??= const ListS3Storages200ResponseInnerTypeEnumTypeTransformer._();

  const ListS3Storages200ResponseInnerTypeEnumTypeTransformer._();

  String encode(ListS3Storages200ResponseInnerTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ListS3Storages200ResponseInnerTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ListS3Storages200ResponseInnerTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r's3': return ListS3Storages200ResponseInnerTypeEnum.s3;
        case r'sftp': return ListS3Storages200ResponseInnerTypeEnum.sftp;
        case r'ftps': return ListS3Storages200ResponseInnerTypeEnum.ftps;
        case r'webdav': return ListS3Storages200ResponseInnerTypeEnum.webdav;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ListS3Storages200ResponseInnerTypeEnumTypeTransformer] instance.
  static ListS3Storages200ResponseInnerTypeEnumTypeTransformer? _instance;
}


