//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class VolumeBackupExecutionListExecutionsInner {
  /// Returns a new [VolumeBackupExecutionListExecutionsInner] instance.
  VolumeBackupExecutionListExecutionsInner({
    required this.uuid,
    required this.status,
    required this.size,
    required this.filename,
    required this.s3Uploaded,
    required this.localStorageDeleted,
    required this.s3StorageDeleted,
    required this.createdAt,
    required this.finishedAt,
    this.message,
  });

  String uuid;

  VolumeBackupExecutionListExecutionsInnerStatusEnum status;

  Object? size;

  Object? filename;

  Object? s3Uploaded;

  bool localStorageDeleted;

  bool s3StorageDeleted;

  DateTime createdAt;

  Object? finishedAt;

  /// Only with read:sensitive or root.
  Object? message;

  @override
  bool operator ==(Object other) => identical(this, other) || other is VolumeBackupExecutionListExecutionsInner &&
    other.uuid == uuid &&
    other.status == status &&
    other.size == size &&
    other.filename == filename &&
    other.s3Uploaded == s3Uploaded &&
    other.localStorageDeleted == localStorageDeleted &&
    other.s3StorageDeleted == s3StorageDeleted &&
    other.createdAt == createdAt &&
    other.finishedAt == finishedAt &&
    other.message == message;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (uuid.hashCode) +
    (status.hashCode) +
    (size == null ? 0 : size!.hashCode) +
    (filename == null ? 0 : filename!.hashCode) +
    (s3Uploaded == null ? 0 : s3Uploaded!.hashCode) +
    (localStorageDeleted.hashCode) +
    (s3StorageDeleted.hashCode) +
    (createdAt.hashCode) +
    (finishedAt == null ? 0 : finishedAt!.hashCode) +
    (message == null ? 0 : message!.hashCode);

  @override
  String toString() => 'VolumeBackupExecutionListExecutionsInner[uuid=$uuid, status=$status, size=$size, filename=$filename, s3Uploaded=$s3Uploaded, localStorageDeleted=$localStorageDeleted, s3StorageDeleted=$s3StorageDeleted, createdAt=$createdAt, finishedAt=$finishedAt, message=$message]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'uuid'] = this.uuid;
      json[r'status'] = this.status;
    if (this.size != null) {
      json[r'size'] = this.size;
    } else {
      json[r'size'] = null;
    }
    if (this.filename != null) {
      json[r'filename'] = this.filename;
    } else {
      json[r'filename'] = null;
    }
    if (this.s3Uploaded != null) {
      json[r's3_uploaded'] = this.s3Uploaded;
    } else {
      json[r's3_uploaded'] = null;
    }
      json[r'local_storage_deleted'] = this.localStorageDeleted;
      json[r's3_storage_deleted'] = this.s3StorageDeleted;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
    if (this.finishedAt != null) {
      json[r'finished_at'] = this.finishedAt;
    } else {
      json[r'finished_at'] = null;
    }
    if (this.message != null) {
      json[r'message'] = this.message;
    } else {
      json[r'message'] = null;
    }
    return json;
  }

  /// Returns a new [VolumeBackupExecutionListExecutionsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static VolumeBackupExecutionListExecutionsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "VolumeBackupExecutionListExecutionsInner[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "VolumeBackupExecutionListExecutionsInner[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return VolumeBackupExecutionListExecutionsInner(
        uuid: mapValueOfType<String>(json, r'uuid')!,
        status: VolumeBackupExecutionListExecutionsInnerStatusEnum.fromJson(json[r'status'])!,
        size: mapValueOfType<Object>(json, r'size'),
        filename: mapValueOfType<Object>(json, r'filename'),
        s3Uploaded: mapValueOfType<Object>(json, r's3_uploaded'),
        localStorageDeleted: mapValueOfType<bool>(json, r'local_storage_deleted')!,
        s3StorageDeleted: mapValueOfType<bool>(json, r's3_storage_deleted')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        finishedAt: mapValueOfType<Object>(json, r'finished_at'),
        message: mapValueOfType<Object>(json, r'message'),
      );
    }
    return null;
  }

  static List<VolumeBackupExecutionListExecutionsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <VolumeBackupExecutionListExecutionsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VolumeBackupExecutionListExecutionsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VolumeBackupExecutionListExecutionsInner> mapFromJson(dynamic json) {
    final map = <String, VolumeBackupExecutionListExecutionsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = VolumeBackupExecutionListExecutionsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VolumeBackupExecutionListExecutionsInner-objects as value to a dart map
  static Map<String, List<VolumeBackupExecutionListExecutionsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<VolumeBackupExecutionListExecutionsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VolumeBackupExecutionListExecutionsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'uuid',
    'status',
    'size',
    'filename',
    's3_uploaded',
    'local_storage_deleted',
    's3_storage_deleted',
    'created_at',
    'finished_at',
  };
}


class VolumeBackupExecutionListExecutionsInnerStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const VolumeBackupExecutionListExecutionsInnerStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const running = VolumeBackupExecutionListExecutionsInnerStatusEnum._(r'running');
  static const success = VolumeBackupExecutionListExecutionsInnerStatusEnum._(r'success');
  static const failed = VolumeBackupExecutionListExecutionsInnerStatusEnum._(r'failed');

  /// List of all possible values in this [enum][VolumeBackupExecutionListExecutionsInnerStatusEnum].
  static const values = <VolumeBackupExecutionListExecutionsInnerStatusEnum>[
    running,
    success,
    failed,
  ];

  static VolumeBackupExecutionListExecutionsInnerStatusEnum? fromJson(dynamic value) => VolumeBackupExecutionListExecutionsInnerStatusEnumTypeTransformer().decode(value);

  static List<VolumeBackupExecutionListExecutionsInnerStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <VolumeBackupExecutionListExecutionsInnerStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VolumeBackupExecutionListExecutionsInnerStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [VolumeBackupExecutionListExecutionsInnerStatusEnum] to String,
/// and [decode] dynamic data back to [VolumeBackupExecutionListExecutionsInnerStatusEnum].
class VolumeBackupExecutionListExecutionsInnerStatusEnumTypeTransformer {
  factory VolumeBackupExecutionListExecutionsInnerStatusEnumTypeTransformer() => _instance ??= const VolumeBackupExecutionListExecutionsInnerStatusEnumTypeTransformer._();

  const VolumeBackupExecutionListExecutionsInnerStatusEnumTypeTransformer._();

  String encode(VolumeBackupExecutionListExecutionsInnerStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a VolumeBackupExecutionListExecutionsInnerStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  VolumeBackupExecutionListExecutionsInnerStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'running': return VolumeBackupExecutionListExecutionsInnerStatusEnum.running;
        case r'success': return VolumeBackupExecutionListExecutionsInnerStatusEnum.success;
        case r'failed': return VolumeBackupExecutionListExecutionsInnerStatusEnum.failed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [VolumeBackupExecutionListExecutionsInnerStatusEnumTypeTransformer] instance.
  static VolumeBackupExecutionListExecutionsInnerStatusEnumTypeTransformer? _instance;
}


