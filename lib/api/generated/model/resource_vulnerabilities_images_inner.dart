//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ResourceVulnerabilitiesImagesInner {
  /// Returns a new [ResourceVulnerabilitiesImagesInner] instance.
  ResourceVulnerabilitiesImagesInner({
    this.scanUuid,
    this.ownerUuid,
    this.imageRef,
    this.scanStatus,
    this.errorCode,
    this.scannedAt,
    this.truncated,
    this.securityStatus,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? scanUuid;

  /// The application, database, or service application or database that runs the image.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? ownerUuid;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? imageRef;

  ResourceVulnerabilitiesImagesInnerScanStatusEnum? scanStatus;

  Object? errorCode;

  Object? scannedAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? truncated;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? securityStatus;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ResourceVulnerabilitiesImagesInner &&
    other.scanUuid == scanUuid &&
    other.ownerUuid == ownerUuid &&
    other.imageRef == imageRef &&
    other.scanStatus == scanStatus &&
    other.errorCode == errorCode &&
    other.scannedAt == scannedAt &&
    other.truncated == truncated &&
    other.securityStatus == securityStatus;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (scanUuid == null ? 0 : scanUuid!.hashCode) +
    (ownerUuid == null ? 0 : ownerUuid!.hashCode) +
    (imageRef == null ? 0 : imageRef!.hashCode) +
    (scanStatus == null ? 0 : scanStatus!.hashCode) +
    (errorCode == null ? 0 : errorCode!.hashCode) +
    (scannedAt == null ? 0 : scannedAt!.hashCode) +
    (truncated == null ? 0 : truncated!.hashCode) +
    (securityStatus == null ? 0 : securityStatus!.hashCode);

  @override
  String toString() => 'ResourceVulnerabilitiesImagesInner[scanUuid=$scanUuid, ownerUuid=$ownerUuid, imageRef=$imageRef, scanStatus=$scanStatus, errorCode=$errorCode, scannedAt=$scannedAt, truncated=$truncated, securityStatus=$securityStatus]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.scanUuid != null) {
      json[r'scan_uuid'] = this.scanUuid;
    } else {
      json[r'scan_uuid'] = null;
    }
    if (this.ownerUuid != null) {
      json[r'owner_uuid'] = this.ownerUuid;
    } else {
      json[r'owner_uuid'] = null;
    }
    if (this.imageRef != null) {
      json[r'image_ref'] = this.imageRef;
    } else {
      json[r'image_ref'] = null;
    }
    if (this.scanStatus != null) {
      json[r'scan_status'] = this.scanStatus;
    } else {
      json[r'scan_status'] = null;
    }
    if (this.errorCode != null) {
      json[r'error_code'] = this.errorCode;
    } else {
      json[r'error_code'] = null;
    }
    if (this.scannedAt != null) {
      json[r'scanned_at'] = this.scannedAt;
    } else {
      json[r'scanned_at'] = null;
    }
    if (this.truncated != null) {
      json[r'truncated'] = this.truncated;
    } else {
      json[r'truncated'] = null;
    }
    if (this.securityStatus != null) {
      json[r'security_status'] = this.securityStatus;
    } else {
      json[r'security_status'] = null;
    }
    return json;
  }

  /// Returns a new [ResourceVulnerabilitiesImagesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ResourceVulnerabilitiesImagesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ResourceVulnerabilitiesImagesInner[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ResourceVulnerabilitiesImagesInner[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ResourceVulnerabilitiesImagesInner(
        scanUuid: mapValueOfType<String>(json, r'scan_uuid'),
        ownerUuid: mapValueOfType<String>(json, r'owner_uuid'),
        imageRef: mapValueOfType<String>(json, r'image_ref'),
        scanStatus: ResourceVulnerabilitiesImagesInnerScanStatusEnum.fromJson(json[r'scan_status']),
        errorCode: mapValueOfType<Object>(json, r'error_code'),
        scannedAt: mapValueOfType<Object>(json, r'scanned_at'),
        truncated: mapValueOfType<bool>(json, r'truncated'),
        securityStatus: mapValueOfType<String>(json, r'security_status'),
      );
    }
    return null;
  }

  static List<ResourceVulnerabilitiesImagesInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ResourceVulnerabilitiesImagesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResourceVulnerabilitiesImagesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ResourceVulnerabilitiesImagesInner> mapFromJson(dynamic json) {
    final map = <String, ResourceVulnerabilitiesImagesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ResourceVulnerabilitiesImagesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ResourceVulnerabilitiesImagesInner-objects as value to a dart map
  static Map<String, List<ResourceVulnerabilitiesImagesInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ResourceVulnerabilitiesImagesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ResourceVulnerabilitiesImagesInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class ResourceVulnerabilitiesImagesInnerScanStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const ResourceVulnerabilitiesImagesInnerScanStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const queued = ResourceVulnerabilitiesImagesInnerScanStatusEnum._(r'queued');
  static const running = ResourceVulnerabilitiesImagesInnerScanStatusEnum._(r'running');
  static const completed = ResourceVulnerabilitiesImagesInnerScanStatusEnum._(r'completed');
  static const failed = ResourceVulnerabilitiesImagesInnerScanStatusEnum._(r'failed');

  /// List of all possible values in this [enum][ResourceVulnerabilitiesImagesInnerScanStatusEnum].
  static const values = <ResourceVulnerabilitiesImagesInnerScanStatusEnum>[
    queued,
    running,
    completed,
    failed,
  ];

  static ResourceVulnerabilitiesImagesInnerScanStatusEnum? fromJson(dynamic value) => ResourceVulnerabilitiesImagesInnerScanStatusEnumTypeTransformer().decode(value);

  static List<ResourceVulnerabilitiesImagesInnerScanStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ResourceVulnerabilitiesImagesInnerScanStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResourceVulnerabilitiesImagesInnerScanStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ResourceVulnerabilitiesImagesInnerScanStatusEnum] to String,
/// and [decode] dynamic data back to [ResourceVulnerabilitiesImagesInnerScanStatusEnum].
class ResourceVulnerabilitiesImagesInnerScanStatusEnumTypeTransformer {
  factory ResourceVulnerabilitiesImagesInnerScanStatusEnumTypeTransformer() => _instance ??= const ResourceVulnerabilitiesImagesInnerScanStatusEnumTypeTransformer._();

  const ResourceVulnerabilitiesImagesInnerScanStatusEnumTypeTransformer._();

  String encode(ResourceVulnerabilitiesImagesInnerScanStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ResourceVulnerabilitiesImagesInnerScanStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ResourceVulnerabilitiesImagesInnerScanStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'queued': return ResourceVulnerabilitiesImagesInnerScanStatusEnum.queued;
        case r'running': return ResourceVulnerabilitiesImagesInnerScanStatusEnum.running;
        case r'completed': return ResourceVulnerabilitiesImagesInnerScanStatusEnum.completed;
        case r'failed': return ResourceVulnerabilitiesImagesInnerScanStatusEnum.failed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ResourceVulnerabilitiesImagesInnerScanStatusEnumTypeTransformer] instance.
  static ResourceVulnerabilitiesImagesInnerScanStatusEnumTypeTransformer? _instance;
}


