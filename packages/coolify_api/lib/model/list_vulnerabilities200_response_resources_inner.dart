//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ListVulnerabilities200ResponseResourcesInner {
  /// Returns a new [ListVulnerabilities200ResponseResourcesInner] instance.
  ListVulnerabilities200ResponseResourcesInner({
    this.uuid,
    this.name,
    this.type,
    this.projectUuid,
    this.environmentUuid,
    this.serverUuid,
    this.images,
    this.security,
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

  ListVulnerabilities200ResponseResourcesInnerTypeEnum? type;

  Object? projectUuid;

  Object? environmentUuid;

  Object? serverUuid;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  ListVulnerabilities200ResponseResourcesInnerImages? images;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  SecurityStatus? security;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ListVulnerabilities200ResponseResourcesInner &&
    other.uuid == uuid &&
    other.name == name &&
    other.type == type &&
    other.projectUuid == projectUuid &&
    other.environmentUuid == environmentUuid &&
    other.serverUuid == serverUuid &&
    other.images == images &&
    other.security == security;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (uuid == null ? 0 : uuid!.hashCode) +
    (name == null ? 0 : name!.hashCode) +
    (type == null ? 0 : type!.hashCode) +
    (projectUuid == null ? 0 : projectUuid!.hashCode) +
    (environmentUuid == null ? 0 : environmentUuid!.hashCode) +
    (serverUuid == null ? 0 : serverUuid!.hashCode) +
    (images == null ? 0 : images!.hashCode) +
    (security == null ? 0 : security!.hashCode);

  @override
  String toString() => 'ListVulnerabilities200ResponseResourcesInner[uuid=$uuid, name=$name, type=$type, projectUuid=$projectUuid, environmentUuid=$environmentUuid, serverUuid=$serverUuid, images=$images, security=$security]';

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
    if (this.type != null) {
      json[r'type'] = this.type;
    } else {
      json[r'type'] = null;
    }
    if (this.projectUuid != null) {
      json[r'project_uuid'] = this.projectUuid;
    } else {
      json[r'project_uuid'] = null;
    }
    if (this.environmentUuid != null) {
      json[r'environment_uuid'] = this.environmentUuid;
    } else {
      json[r'environment_uuid'] = null;
    }
    if (this.serverUuid != null) {
      json[r'server_uuid'] = this.serverUuid;
    } else {
      json[r'server_uuid'] = null;
    }
    if (this.images != null) {
      json[r'images'] = this.images;
    } else {
      json[r'images'] = null;
    }
    if (this.security != null) {
      json[r'security'] = this.security;
    } else {
      json[r'security'] = null;
    }
    return json;
  }

  /// Returns a new [ListVulnerabilities200ResponseResourcesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ListVulnerabilities200ResponseResourcesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ListVulnerabilities200ResponseResourcesInner[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ListVulnerabilities200ResponseResourcesInner[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ListVulnerabilities200ResponseResourcesInner(
        uuid: mapValueOfType<String>(json, r'uuid'),
        name: mapValueOfType<String>(json, r'name'),
        type: ListVulnerabilities200ResponseResourcesInnerTypeEnum.fromJson(json[r'type']),
        projectUuid: mapValueOfType<Object>(json, r'project_uuid'),
        environmentUuid: mapValueOfType<Object>(json, r'environment_uuid'),
        serverUuid: mapValueOfType<Object>(json, r'server_uuid'),
        images: ListVulnerabilities200ResponseResourcesInnerImages.fromJson(json[r'images']),
        security: SecurityStatus.fromJson(json[r'security']),
      );
    }
    return null;
  }

  static List<ListVulnerabilities200ResponseResourcesInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ListVulnerabilities200ResponseResourcesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ListVulnerabilities200ResponseResourcesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ListVulnerabilities200ResponseResourcesInner> mapFromJson(dynamic json) {
    final map = <String, ListVulnerabilities200ResponseResourcesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ListVulnerabilities200ResponseResourcesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ListVulnerabilities200ResponseResourcesInner-objects as value to a dart map
  static Map<String, List<ListVulnerabilities200ResponseResourcesInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ListVulnerabilities200ResponseResourcesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ListVulnerabilities200ResponseResourcesInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class ListVulnerabilities200ResponseResourcesInnerTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const ListVulnerabilities200ResponseResourcesInnerTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const application = ListVulnerabilities200ResponseResourcesInnerTypeEnum._(r'application');
  static const service = ListVulnerabilities200ResponseResourcesInnerTypeEnum._(r'service');
  static const database = ListVulnerabilities200ResponseResourcesInnerTypeEnum._(r'database');

  /// List of all possible values in this [enum][ListVulnerabilities200ResponseResourcesInnerTypeEnum].
  static const values = <ListVulnerabilities200ResponseResourcesInnerTypeEnum>[
    application,
    service,
    database,
  ];

  static ListVulnerabilities200ResponseResourcesInnerTypeEnum? fromJson(dynamic value) => ListVulnerabilities200ResponseResourcesInnerTypeEnumTypeTransformer().decode(value);

  static List<ListVulnerabilities200ResponseResourcesInnerTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ListVulnerabilities200ResponseResourcesInnerTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ListVulnerabilities200ResponseResourcesInnerTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ListVulnerabilities200ResponseResourcesInnerTypeEnum] to String,
/// and [decode] dynamic data back to [ListVulnerabilities200ResponseResourcesInnerTypeEnum].
class ListVulnerabilities200ResponseResourcesInnerTypeEnumTypeTransformer {
  factory ListVulnerabilities200ResponseResourcesInnerTypeEnumTypeTransformer() => _instance ??= const ListVulnerabilities200ResponseResourcesInnerTypeEnumTypeTransformer._();

  const ListVulnerabilities200ResponseResourcesInnerTypeEnumTypeTransformer._();

  String encode(ListVulnerabilities200ResponseResourcesInnerTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ListVulnerabilities200ResponseResourcesInnerTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ListVulnerabilities200ResponseResourcesInnerTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'application': return ListVulnerabilities200ResponseResourcesInnerTypeEnum.application;
        case r'service': return ListVulnerabilities200ResponseResourcesInnerTypeEnum.service;
        case r'database': return ListVulnerabilities200ResponseResourcesInnerTypeEnum.database;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ListVulnerabilities200ResponseResourcesInnerTypeEnumTypeTransformer] instance.
  static ListVulnerabilities200ResponseResourcesInnerTypeEnumTypeTransformer? _instance;
}


