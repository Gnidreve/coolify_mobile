//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ResourceVulnerabilitiesFindingsInner {
  /// Returns a new [ResourceVulnerabilitiesFindingsInner] instance.
  ResourceVulnerabilitiesFindingsInner({
    this.id,
    this.displayId,
    this.aliases = const [],
    this.title,
    this.severity,
    this.package,
    this.version,
    this.packageType,
    this.fixedIn,
    this.state,
    this.ignore,
    this.kev,
    this.epss,
    this.risk,
    this.cvssScore,
    this.advisoryUrl,
    this.imageRef,
    this.ownerUuid,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? id;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? displayId;

  List<String> aliases;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? title;

  ResourceVulnerabilitiesFindingsInnerSeverityEnum? severity;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? package;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? version;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? packageType;

  Object? fixedIn;

  /// fixed: a fix is available upstream.
  ResourceVulnerabilitiesFindingsInnerStateEnum? state;

  Object? ignore;

  /// Listed in the CISA Known Exploited Vulnerabilities catalog.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? kev;

  Object? epss;

  Object? risk;

  Object? cvssScore;

  Object? advisoryUrl;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? imageRef;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? ownerUuid;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ResourceVulnerabilitiesFindingsInner &&
    other.id == id &&
    other.displayId == displayId &&
    _deepEquality.equals(other.aliases, aliases) &&
    other.title == title &&
    other.severity == severity &&
    other.package == package &&
    other.version == version &&
    other.packageType == packageType &&
    other.fixedIn == fixedIn &&
    other.state == state &&
    other.ignore == ignore &&
    other.kev == kev &&
    other.epss == epss &&
    other.risk == risk &&
    other.cvssScore == cvssScore &&
    other.advisoryUrl == advisoryUrl &&
    other.imageRef == imageRef &&
    other.ownerUuid == ownerUuid;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id == null ? 0 : id!.hashCode) +
    (displayId == null ? 0 : displayId!.hashCode) +
    (aliases.hashCode) +
    (title == null ? 0 : title!.hashCode) +
    (severity == null ? 0 : severity!.hashCode) +
    (package == null ? 0 : package!.hashCode) +
    (version == null ? 0 : version!.hashCode) +
    (packageType == null ? 0 : packageType!.hashCode) +
    (fixedIn == null ? 0 : fixedIn!.hashCode) +
    (state == null ? 0 : state!.hashCode) +
    (ignore == null ? 0 : ignore!.hashCode) +
    (kev == null ? 0 : kev!.hashCode) +
    (epss == null ? 0 : epss!.hashCode) +
    (risk == null ? 0 : risk!.hashCode) +
    (cvssScore == null ? 0 : cvssScore!.hashCode) +
    (advisoryUrl == null ? 0 : advisoryUrl!.hashCode) +
    (imageRef == null ? 0 : imageRef!.hashCode) +
    (ownerUuid == null ? 0 : ownerUuid!.hashCode);

  @override
  String toString() => 'ResourceVulnerabilitiesFindingsInner[id=$id, displayId=$displayId, aliases=$aliases, title=$title, severity=$severity, package=$package, version=$version, packageType=$packageType, fixedIn=$fixedIn, state=$state, ignore=$ignore, kev=$kev, epss=$epss, risk=$risk, cvssScore=$cvssScore, advisoryUrl=$advisoryUrl, imageRef=$imageRef, ownerUuid=$ownerUuid]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.id != null) {
      json[r'id'] = this.id;
    } else {
      json[r'id'] = null;
    }
    if (this.displayId != null) {
      json[r'display_id'] = this.displayId;
    } else {
      json[r'display_id'] = null;
    }
      json[r'aliases'] = this.aliases;
    if (this.title != null) {
      json[r'title'] = this.title;
    } else {
      json[r'title'] = null;
    }
    if (this.severity != null) {
      json[r'severity'] = this.severity;
    } else {
      json[r'severity'] = null;
    }
    if (this.package != null) {
      json[r'package'] = this.package;
    } else {
      json[r'package'] = null;
    }
    if (this.version != null) {
      json[r'version'] = this.version;
    } else {
      json[r'version'] = null;
    }
    if (this.packageType != null) {
      json[r'package_type'] = this.packageType;
    } else {
      json[r'package_type'] = null;
    }
    if (this.fixedIn != null) {
      json[r'fixed_in'] = this.fixedIn;
    } else {
      json[r'fixed_in'] = null;
    }
    if (this.state != null) {
      json[r'state'] = this.state;
    } else {
      json[r'state'] = null;
    }
    if (this.ignore != null) {
      json[r'ignore'] = this.ignore;
    } else {
      json[r'ignore'] = null;
    }
    if (this.kev != null) {
      json[r'kev'] = this.kev;
    } else {
      json[r'kev'] = null;
    }
    if (this.epss != null) {
      json[r'epss'] = this.epss;
    } else {
      json[r'epss'] = null;
    }
    if (this.risk != null) {
      json[r'risk'] = this.risk;
    } else {
      json[r'risk'] = null;
    }
    if (this.cvssScore != null) {
      json[r'cvss_score'] = this.cvssScore;
    } else {
      json[r'cvss_score'] = null;
    }
    if (this.advisoryUrl != null) {
      json[r'advisory_url'] = this.advisoryUrl;
    } else {
      json[r'advisory_url'] = null;
    }
    if (this.imageRef != null) {
      json[r'image_ref'] = this.imageRef;
    } else {
      json[r'image_ref'] = null;
    }
    if (this.ownerUuid != null) {
      json[r'owner_uuid'] = this.ownerUuid;
    } else {
      json[r'owner_uuid'] = null;
    }
    return json;
  }

  /// Returns a new [ResourceVulnerabilitiesFindingsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ResourceVulnerabilitiesFindingsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ResourceVulnerabilitiesFindingsInner[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ResourceVulnerabilitiesFindingsInner[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ResourceVulnerabilitiesFindingsInner(
        id: mapValueOfType<String>(json, r'id'),
        displayId: mapValueOfType<String>(json, r'display_id'),
        aliases: json[r'aliases'] is Iterable
            ? (json[r'aliases'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        title: mapValueOfType<String>(json, r'title'),
        severity: ResourceVulnerabilitiesFindingsInnerSeverityEnum.fromJson(json[r'severity']),
        package: mapValueOfType<String>(json, r'package'),
        version: mapValueOfType<String>(json, r'version'),
        packageType: mapValueOfType<String>(json, r'package_type'),
        fixedIn: mapValueOfType<Object>(json, r'fixed_in'),
        state: ResourceVulnerabilitiesFindingsInnerStateEnum.fromJson(json[r'state']),
        ignore: mapValueOfType<Object>(json, r'ignore'),
        kev: mapValueOfType<bool>(json, r'kev'),
        epss: mapValueOfType<Object>(json, r'epss'),
        risk: mapValueOfType<Object>(json, r'risk'),
        cvssScore: mapValueOfType<Object>(json, r'cvss_score'),
        advisoryUrl: mapValueOfType<Object>(json, r'advisory_url'),
        imageRef: mapValueOfType<String>(json, r'image_ref'),
        ownerUuid: mapValueOfType<String>(json, r'owner_uuid'),
      );
    }
    return null;
  }

  static List<ResourceVulnerabilitiesFindingsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ResourceVulnerabilitiesFindingsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResourceVulnerabilitiesFindingsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ResourceVulnerabilitiesFindingsInner> mapFromJson(dynamic json) {
    final map = <String, ResourceVulnerabilitiesFindingsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ResourceVulnerabilitiesFindingsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ResourceVulnerabilitiesFindingsInner-objects as value to a dart map
  static Map<String, List<ResourceVulnerabilitiesFindingsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ResourceVulnerabilitiesFindingsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ResourceVulnerabilitiesFindingsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class ResourceVulnerabilitiesFindingsInnerSeverityEnum {
  /// Instantiate a new enum with the provided [value].
  const ResourceVulnerabilitiesFindingsInnerSeverityEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const critical = ResourceVulnerabilitiesFindingsInnerSeverityEnum._(r'critical');
  static const high = ResourceVulnerabilitiesFindingsInnerSeverityEnum._(r'high');
  static const medium = ResourceVulnerabilitiesFindingsInnerSeverityEnum._(r'medium');
  static const low = ResourceVulnerabilitiesFindingsInnerSeverityEnum._(r'low');
  static const unknown = ResourceVulnerabilitiesFindingsInnerSeverityEnum._(r'unknown');

  /// List of all possible values in this [enum][ResourceVulnerabilitiesFindingsInnerSeverityEnum].
  static const values = <ResourceVulnerabilitiesFindingsInnerSeverityEnum>[
    critical,
    high,
    medium,
    low,
    unknown,
  ];

  static ResourceVulnerabilitiesFindingsInnerSeverityEnum? fromJson(dynamic value) => ResourceVulnerabilitiesFindingsInnerSeverityEnumTypeTransformer().decode(value);

  static List<ResourceVulnerabilitiesFindingsInnerSeverityEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ResourceVulnerabilitiesFindingsInnerSeverityEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResourceVulnerabilitiesFindingsInnerSeverityEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ResourceVulnerabilitiesFindingsInnerSeverityEnum] to String,
/// and [decode] dynamic data back to [ResourceVulnerabilitiesFindingsInnerSeverityEnum].
class ResourceVulnerabilitiesFindingsInnerSeverityEnumTypeTransformer {
  factory ResourceVulnerabilitiesFindingsInnerSeverityEnumTypeTransformer() => _instance ??= const ResourceVulnerabilitiesFindingsInnerSeverityEnumTypeTransformer._();

  const ResourceVulnerabilitiesFindingsInnerSeverityEnumTypeTransformer._();

  String encode(ResourceVulnerabilitiesFindingsInnerSeverityEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ResourceVulnerabilitiesFindingsInnerSeverityEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ResourceVulnerabilitiesFindingsInnerSeverityEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'critical': return ResourceVulnerabilitiesFindingsInnerSeverityEnum.critical;
        case r'high': return ResourceVulnerabilitiesFindingsInnerSeverityEnum.high;
        case r'medium': return ResourceVulnerabilitiesFindingsInnerSeverityEnum.medium;
        case r'low': return ResourceVulnerabilitiesFindingsInnerSeverityEnum.low;
        case r'unknown': return ResourceVulnerabilitiesFindingsInnerSeverityEnum.unknown;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ResourceVulnerabilitiesFindingsInnerSeverityEnumTypeTransformer] instance.
  static ResourceVulnerabilitiesFindingsInnerSeverityEnumTypeTransformer? _instance;
}


/// fixed: a fix is available upstream.
class ResourceVulnerabilitiesFindingsInnerStateEnum {
  /// Instantiate a new enum with the provided [value].
  const ResourceVulnerabilitiesFindingsInnerStateEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const fixed = ResourceVulnerabilitiesFindingsInnerStateEnum._(r'fixed');
  static const noFix = ResourceVulnerabilitiesFindingsInnerStateEnum._(r'no_fix');
  static const ignored = ResourceVulnerabilitiesFindingsInnerStateEnum._(r'ignored');

  /// List of all possible values in this [enum][ResourceVulnerabilitiesFindingsInnerStateEnum].
  static const values = <ResourceVulnerabilitiesFindingsInnerStateEnum>[
    fixed,
    noFix,
    ignored,
  ];

  static ResourceVulnerabilitiesFindingsInnerStateEnum? fromJson(dynamic value) => ResourceVulnerabilitiesFindingsInnerStateEnumTypeTransformer().decode(value);

  static List<ResourceVulnerabilitiesFindingsInnerStateEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ResourceVulnerabilitiesFindingsInnerStateEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResourceVulnerabilitiesFindingsInnerStateEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ResourceVulnerabilitiesFindingsInnerStateEnum] to String,
/// and [decode] dynamic data back to [ResourceVulnerabilitiesFindingsInnerStateEnum].
class ResourceVulnerabilitiesFindingsInnerStateEnumTypeTransformer {
  factory ResourceVulnerabilitiesFindingsInnerStateEnumTypeTransformer() => _instance ??= const ResourceVulnerabilitiesFindingsInnerStateEnumTypeTransformer._();

  const ResourceVulnerabilitiesFindingsInnerStateEnumTypeTransformer._();

  String encode(ResourceVulnerabilitiesFindingsInnerStateEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ResourceVulnerabilitiesFindingsInnerStateEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ResourceVulnerabilitiesFindingsInnerStateEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'fixed': return ResourceVulnerabilitiesFindingsInnerStateEnum.fixed;
        case r'no_fix': return ResourceVulnerabilitiesFindingsInnerStateEnum.noFix;
        case r'ignored': return ResourceVulnerabilitiesFindingsInnerStateEnum.ignored;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ResourceVulnerabilitiesFindingsInnerStateEnumTypeTransformer] instance.
  static ResourceVulnerabilitiesFindingsInnerStateEnumTypeTransformer? _instance;
}


