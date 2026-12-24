//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PatchServiceApplicationByServiceAndAppUuidRequest {
  /// Returns a new [PatchServiceApplicationByServiceAndAppUuidRequest] instance.
  PatchServiceApplicationByServiceAndAppUuidRequest({
    this.url,
    this.noindexDomains = const [],
    this.humanName,
    this.description,
    this.image,
    this.excludeFromStatus,
    this.isLogDrainEnabled,
    this.isGzipEnabled,
    this.traefikCertificateResolver,
    this.isStripprefixEnabled,
    this.isForceHttpsEnabled,
    this.isPermanentRedirectEnabled,
    this.redirect,
    this.maxRestartCount,
  });

  /// Comma-separated list of URLs (e.g. \"http://app.example.com:8080,https://app2.example.com\"). Stored as fqdn.
  Object? url;

  /// The subset of the service application domains served with an X-Robots-Tag: noindex, nofollow response header, keeping them out of search engines. Entries that are not among the domains are ignored.
  List<String> noindexDomains;

  Object? humanName;

  Object? description;

  Object? image;

  Object? excludeFromStatus;

  Object? isLogDrainEnabled;

  Object? isGzipEnabled;

  /// Traefik certificate resolver for this service application. Null uses the server setting, \"none\" uses no resolver.
  Object? traefikCertificateResolver;

  Object? isStripprefixEnabled;

  Object? isForceHttpsEnabled;

  /// Use permanent redirects (301/308) instead of temporary (302/307) for the HTTP to HTTPS and www redirects. Defaults to false.
  Object? isPermanentRedirectEnabled;

  /// How to handle www and non-www domains. \"www\" redirects non-www to www, \"non-www\" redirects www to non-www. Both need a www and a non-www domain in url.
  PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum? redirect;

  /// Maximum Docker restart count before Coolify stops the container. Set to 0 to disable the limit.
  ///
  /// Minimum value: 0
  Object? maxRestartCount;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PatchServiceApplicationByServiceAndAppUuidRequest &&
    other.url == url &&
    _deepEquality.equals(other.noindexDomains, noindexDomains) &&
    other.humanName == humanName &&
    other.description == description &&
    other.image == image &&
    other.excludeFromStatus == excludeFromStatus &&
    other.isLogDrainEnabled == isLogDrainEnabled &&
    other.isGzipEnabled == isGzipEnabled &&
    other.traefikCertificateResolver == traefikCertificateResolver &&
    other.isStripprefixEnabled == isStripprefixEnabled &&
    other.isForceHttpsEnabled == isForceHttpsEnabled &&
    other.isPermanentRedirectEnabled == isPermanentRedirectEnabled &&
    other.redirect == redirect &&
    other.maxRestartCount == maxRestartCount;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (url == null ? 0 : url!.hashCode) +
    (noindexDomains.hashCode) +
    (humanName == null ? 0 : humanName!.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (image == null ? 0 : image!.hashCode) +
    (excludeFromStatus == null ? 0 : excludeFromStatus!.hashCode) +
    (isLogDrainEnabled == null ? 0 : isLogDrainEnabled!.hashCode) +
    (isGzipEnabled == null ? 0 : isGzipEnabled!.hashCode) +
    (traefikCertificateResolver == null ? 0 : traefikCertificateResolver!.hashCode) +
    (isStripprefixEnabled == null ? 0 : isStripprefixEnabled!.hashCode) +
    (isForceHttpsEnabled == null ? 0 : isForceHttpsEnabled!.hashCode) +
    (isPermanentRedirectEnabled == null ? 0 : isPermanentRedirectEnabled!.hashCode) +
    (redirect == null ? 0 : redirect!.hashCode) +
    (maxRestartCount == null ? 0 : maxRestartCount!.hashCode);

  @override
  String toString() => 'PatchServiceApplicationByServiceAndAppUuidRequest[url=$url, noindexDomains=$noindexDomains, humanName=$humanName, description=$description, image=$image, excludeFromStatus=$excludeFromStatus, isLogDrainEnabled=$isLogDrainEnabled, isGzipEnabled=$isGzipEnabled, traefikCertificateResolver=$traefikCertificateResolver, isStripprefixEnabled=$isStripprefixEnabled, isForceHttpsEnabled=$isForceHttpsEnabled, isPermanentRedirectEnabled=$isPermanentRedirectEnabled, redirect=$redirect, maxRestartCount=$maxRestartCount]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.url != null) {
      json[r'url'] = this.url;
    } else {
      json[r'url'] = null;
    }
      json[r'noindex_domains'] = this.noindexDomains;
    if (this.humanName != null) {
      json[r'human_name'] = this.humanName;
    } else {
      json[r'human_name'] = null;
    }
    if (this.description != null) {
      json[r'description'] = this.description;
    } else {
      json[r'description'] = null;
    }
    if (this.image != null) {
      json[r'image'] = this.image;
    } else {
      json[r'image'] = null;
    }
    if (this.excludeFromStatus != null) {
      json[r'exclude_from_status'] = this.excludeFromStatus;
    } else {
      json[r'exclude_from_status'] = null;
    }
    if (this.isLogDrainEnabled != null) {
      json[r'is_log_drain_enabled'] = this.isLogDrainEnabled;
    } else {
      json[r'is_log_drain_enabled'] = null;
    }
    if (this.isGzipEnabled != null) {
      json[r'is_gzip_enabled'] = this.isGzipEnabled;
    } else {
      json[r'is_gzip_enabled'] = null;
    }
    if (this.traefikCertificateResolver != null) {
      json[r'traefik_certificate_resolver'] = this.traefikCertificateResolver;
    } else {
      json[r'traefik_certificate_resolver'] = null;
    }
    if (this.isStripprefixEnabled != null) {
      json[r'is_stripprefix_enabled'] = this.isStripprefixEnabled;
    } else {
      json[r'is_stripprefix_enabled'] = null;
    }
    if (this.isForceHttpsEnabled != null) {
      json[r'is_force_https_enabled'] = this.isForceHttpsEnabled;
    } else {
      json[r'is_force_https_enabled'] = null;
    }
    if (this.isPermanentRedirectEnabled != null) {
      json[r'is_permanent_redirect_enabled'] = this.isPermanentRedirectEnabled;
    } else {
      json[r'is_permanent_redirect_enabled'] = null;
    }
    if (this.redirect != null) {
      json[r'redirect'] = this.redirect;
    } else {
      json[r'redirect'] = null;
    }
    if (this.maxRestartCount != null) {
      json[r'max_restart_count'] = this.maxRestartCount;
    } else {
      json[r'max_restart_count'] = null;
    }
    return json;
  }

  /// Returns a new [PatchServiceApplicationByServiceAndAppUuidRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PatchServiceApplicationByServiceAndAppUuidRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PatchServiceApplicationByServiceAndAppUuidRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "PatchServiceApplicationByServiceAndAppUuidRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return PatchServiceApplicationByServiceAndAppUuidRequest(
        url: mapValueOfType<Object>(json, r'url'),
        noindexDomains: json[r'noindex_domains'] is Iterable
            ? (json[r'noindex_domains'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        humanName: mapValueOfType<Object>(json, r'human_name'),
        description: mapValueOfType<Object>(json, r'description'),
        image: mapValueOfType<Object>(json, r'image'),
        excludeFromStatus: mapValueOfType<Object>(json, r'exclude_from_status'),
        isLogDrainEnabled: mapValueOfType<Object>(json, r'is_log_drain_enabled'),
        isGzipEnabled: mapValueOfType<Object>(json, r'is_gzip_enabled'),
        traefikCertificateResolver: mapValueOfType<Object>(json, r'traefik_certificate_resolver'),
        isStripprefixEnabled: mapValueOfType<Object>(json, r'is_stripprefix_enabled'),
        isForceHttpsEnabled: mapValueOfType<Object>(json, r'is_force_https_enabled'),
        isPermanentRedirectEnabled: mapValueOfType<Object>(json, r'is_permanent_redirect_enabled'),
        redirect: PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum.fromJson(json[r'redirect']),
        maxRestartCount: mapValueOfType<Object>(json, r'max_restart_count'),
      );
    }
    return null;
  }

  static List<PatchServiceApplicationByServiceAndAppUuidRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PatchServiceApplicationByServiceAndAppUuidRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PatchServiceApplicationByServiceAndAppUuidRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PatchServiceApplicationByServiceAndAppUuidRequest> mapFromJson(dynamic json) {
    final map = <String, PatchServiceApplicationByServiceAndAppUuidRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PatchServiceApplicationByServiceAndAppUuidRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PatchServiceApplicationByServiceAndAppUuidRequest-objects as value to a dart map
  static Map<String, List<PatchServiceApplicationByServiceAndAppUuidRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PatchServiceApplicationByServiceAndAppUuidRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PatchServiceApplicationByServiceAndAppUuidRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

/// How to handle www and non-www domains. \"www\" redirects non-www to www, \"non-www\" redirects www to non-www. Both need a www and a non-www domain in url.
class PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum {
  /// Instantiate a new enum with the provided [value].
  const PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const both = PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum._(r'both');
  static const www = PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum._(r'www');
  static const nonWww = PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum._(r'non-www');

  /// List of all possible values in this [enum][PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum].
  static const values = <PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum>[
    both,
    www,
    nonWww,
  ];

  static PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum? fromJson(dynamic value) => PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnumTypeTransformer().decode(value);

  static List<PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum] to String,
/// and [decode] dynamic data back to [PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum].
class PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnumTypeTransformer {
  factory PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnumTypeTransformer() => _instance ??= const PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnumTypeTransformer._();

  const PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnumTypeTransformer._();

  String encode(PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'both': return PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum.both;
        case r'www': return PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum.www;
        case r'non-www': return PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnum.nonWww;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnumTypeTransformer] instance.
  static PatchServiceApplicationByServiceAndAppUuidRequestRedirectEnumTypeTransformer? _instance;
}


