//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ResourceVulnerabilities {
  /// Returns a new [ResourceVulnerabilities] instance.
  ResourceVulnerabilities({
    this.uuid,
    this.type,
    this.offReason,
    this.security,
    this.images = const [],
    this.findings = const [],
    this.pagination,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? uuid;

  ResourceVulnerabilitiesTypeEnum? type;

  /// Why the resource is not scanned. Null when it is scanned.
  ResourceVulnerabilitiesOffReasonEnum? offReason;

  SecurityStatus? security;

  List<ResourceVulnerabilitiesImagesInner> images;

  List<ResourceVulnerabilitiesFindingsInner> findings;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  ResourceVulnerabilitiesPagination? pagination;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ResourceVulnerabilities &&
    other.uuid == uuid &&
    other.type == type &&
    other.offReason == offReason &&
    other.security == security &&
    _deepEquality.equals(other.images, images) &&
    _deepEquality.equals(other.findings, findings) &&
    other.pagination == pagination;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (uuid == null ? 0 : uuid!.hashCode) +
    (type == null ? 0 : type!.hashCode) +
    (offReason == null ? 0 : offReason!.hashCode) +
    (security == null ? 0 : security!.hashCode) +
    (images.hashCode) +
    (findings.hashCode) +
    (pagination == null ? 0 : pagination!.hashCode);

  @override
  String toString() => 'ResourceVulnerabilities[uuid=$uuid, type=$type, offReason=$offReason, security=$security, images=$images, findings=$findings, pagination=$pagination]';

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
    if (this.offReason != null) {
      json[r'off_reason'] = this.offReason;
    } else {
      json[r'off_reason'] = null;
    }
    if (this.security != null) {
      json[r'security'] = this.security;
    } else {
      json[r'security'] = null;
    }
      json[r'images'] = this.images;
      json[r'findings'] = this.findings;
    if (this.pagination != null) {
      json[r'pagination'] = this.pagination;
    } else {
      json[r'pagination'] = null;
    }
    return json;
  }

  /// Returns a new [ResourceVulnerabilities] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ResourceVulnerabilities? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ResourceVulnerabilities[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ResourceVulnerabilities[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ResourceVulnerabilities(
        uuid: mapValueOfType<String>(json, r'uuid'),
        type: ResourceVulnerabilitiesTypeEnum.fromJson(json[r'type']),
        offReason: ResourceVulnerabilitiesOffReasonEnum.fromJson(json[r'off_reason']),
        security: SecurityStatus.fromJson(json[r'security']),
        images: ResourceVulnerabilitiesImagesInner.listFromJson(json[r'images']),
        findings: ResourceVulnerabilitiesFindingsInner.listFromJson(json[r'findings']),
        pagination: ResourceVulnerabilitiesPagination.fromJson(json[r'pagination']),
      );
    }
    return null;
  }

  static List<ResourceVulnerabilities> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ResourceVulnerabilities>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResourceVulnerabilities.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ResourceVulnerabilities> mapFromJson(dynamic json) {
    final map = <String, ResourceVulnerabilities>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ResourceVulnerabilities.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ResourceVulnerabilities-objects as value to a dart map
  static Map<String, List<ResourceVulnerabilities>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ResourceVulnerabilities>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ResourceVulnerabilities.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class ResourceVulnerabilitiesTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const ResourceVulnerabilitiesTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const application = ResourceVulnerabilitiesTypeEnum._(r'application');
  static const service = ResourceVulnerabilitiesTypeEnum._(r'service');
  static const database = ResourceVulnerabilitiesTypeEnum._(r'database');

  /// List of all possible values in this [enum][ResourceVulnerabilitiesTypeEnum].
  static const values = <ResourceVulnerabilitiesTypeEnum>[
    application,
    service,
    database,
  ];

  static ResourceVulnerabilitiesTypeEnum? fromJson(dynamic value) => ResourceVulnerabilitiesTypeEnumTypeTransformer().decode(value);

  static List<ResourceVulnerabilitiesTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ResourceVulnerabilitiesTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResourceVulnerabilitiesTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ResourceVulnerabilitiesTypeEnum] to String,
/// and [decode] dynamic data back to [ResourceVulnerabilitiesTypeEnum].
class ResourceVulnerabilitiesTypeEnumTypeTransformer {
  factory ResourceVulnerabilitiesTypeEnumTypeTransformer() => _instance ??= const ResourceVulnerabilitiesTypeEnumTypeTransformer._();

  const ResourceVulnerabilitiesTypeEnumTypeTransformer._();

  String encode(ResourceVulnerabilitiesTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ResourceVulnerabilitiesTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ResourceVulnerabilitiesTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'application': return ResourceVulnerabilitiesTypeEnum.application;
        case r'service': return ResourceVulnerabilitiesTypeEnum.service;
        case r'database': return ResourceVulnerabilitiesTypeEnum.database;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ResourceVulnerabilitiesTypeEnumTypeTransformer] instance.
  static ResourceVulnerabilitiesTypeEnumTypeTransformer? _instance;
}


/// Why the resource is not scanned. Null when it is scanned.
class ResourceVulnerabilitiesOffReasonEnum {
  /// Instantiate a new enum with the provided [value].
  const ResourceVulnerabilitiesOffReasonEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const server = ResourceVulnerabilitiesOffReasonEnum._(r'server');
  static const application = ResourceVulnerabilitiesOffReasonEnum._(r'application');

  /// List of all possible values in this [enum][ResourceVulnerabilitiesOffReasonEnum].
  static const values = <ResourceVulnerabilitiesOffReasonEnum>[
    server,
    application,
  ];

  static ResourceVulnerabilitiesOffReasonEnum? fromJson(dynamic value) => ResourceVulnerabilitiesOffReasonEnumTypeTransformer().decode(value);

  static List<ResourceVulnerabilitiesOffReasonEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ResourceVulnerabilitiesOffReasonEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResourceVulnerabilitiesOffReasonEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ResourceVulnerabilitiesOffReasonEnum] to String,
/// and [decode] dynamic data back to [ResourceVulnerabilitiesOffReasonEnum].
class ResourceVulnerabilitiesOffReasonEnumTypeTransformer {
  factory ResourceVulnerabilitiesOffReasonEnumTypeTransformer() => _instance ??= const ResourceVulnerabilitiesOffReasonEnumTypeTransformer._();

  const ResourceVulnerabilitiesOffReasonEnumTypeTransformer._();

  String encode(ResourceVulnerabilitiesOffReasonEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ResourceVulnerabilitiesOffReasonEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ResourceVulnerabilitiesOffReasonEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'server': return ResourceVulnerabilitiesOffReasonEnum.server;
        case r'application': return ResourceVulnerabilitiesOffReasonEnum.application;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ResourceVulnerabilitiesOffReasonEnumTypeTransformer] instance.
  static ResourceVulnerabilitiesOffReasonEnumTypeTransformer? _instance;
}


