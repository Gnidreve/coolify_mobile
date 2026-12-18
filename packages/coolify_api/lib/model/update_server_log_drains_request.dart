//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class UpdateServerLogDrainsRequest {
  /// Returns a new [UpdateServerLogDrainsRequest] instance.
  UpdateServerLogDrainsRequest({
    this.isLogdrainNewrelicEnabled,
    this.logdrainNewrelicLicenseKey,
    this.logdrainNewrelicBaseUri,
    this.isLogdrainAxiomEnabled,
    this.logdrainAxiomDatasetName,
    this.logdrainAxiomDomain,
    this.logdrainAxiomApiKey,
    this.isLogdrainCustomEnabled,
    this.logdrainCustomConfig,
    this.logdrainCustomConfigParser,
    this.isLogdrainCloudwatchEnabled,
    this.logdrainCloudwatchRegion,
    this.logdrainCloudwatchGroup,
    this.logdrainCloudwatchStreamPrefix,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isLogdrainNewrelicEnabled;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? logdrainNewrelicLicenseKey;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? logdrainNewrelicBaseUri;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isLogdrainAxiomEnabled;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? logdrainAxiomDatasetName;

  /// Base domain of the Axiom edge deployment. Default: us-east-1.aws.edge.axiom.co. Use eu-central-1.aws.edge.axiom.co for EU datasets.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? logdrainAxiomDomain;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? logdrainAxiomApiKey;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isLogdrainCustomEnabled;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? logdrainCustomConfig;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? logdrainCustomConfigParser;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isLogdrainCloudwatchEnabled;

  Object? logdrainCloudwatchRegion;

  Object? logdrainCloudwatchGroup;

  /// Prepended to the container name to form the log stream name.
  Object? logdrainCloudwatchStreamPrefix;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UpdateServerLogDrainsRequest &&
    other.isLogdrainNewrelicEnabled == isLogdrainNewrelicEnabled &&
    other.logdrainNewrelicLicenseKey == logdrainNewrelicLicenseKey &&
    other.logdrainNewrelicBaseUri == logdrainNewrelicBaseUri &&
    other.isLogdrainAxiomEnabled == isLogdrainAxiomEnabled &&
    other.logdrainAxiomDatasetName == logdrainAxiomDatasetName &&
    other.logdrainAxiomDomain == logdrainAxiomDomain &&
    other.logdrainAxiomApiKey == logdrainAxiomApiKey &&
    other.isLogdrainCustomEnabled == isLogdrainCustomEnabled &&
    other.logdrainCustomConfig == logdrainCustomConfig &&
    other.logdrainCustomConfigParser == logdrainCustomConfigParser &&
    other.isLogdrainCloudwatchEnabled == isLogdrainCloudwatchEnabled &&
    other.logdrainCloudwatchRegion == logdrainCloudwatchRegion &&
    other.logdrainCloudwatchGroup == logdrainCloudwatchGroup &&
    other.logdrainCloudwatchStreamPrefix == logdrainCloudwatchStreamPrefix;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (isLogdrainNewrelicEnabled == null ? 0 : isLogdrainNewrelicEnabled!.hashCode) +
    (logdrainNewrelicLicenseKey == null ? 0 : logdrainNewrelicLicenseKey!.hashCode) +
    (logdrainNewrelicBaseUri == null ? 0 : logdrainNewrelicBaseUri!.hashCode) +
    (isLogdrainAxiomEnabled == null ? 0 : isLogdrainAxiomEnabled!.hashCode) +
    (logdrainAxiomDatasetName == null ? 0 : logdrainAxiomDatasetName!.hashCode) +
    (logdrainAxiomDomain == null ? 0 : logdrainAxiomDomain!.hashCode) +
    (logdrainAxiomApiKey == null ? 0 : logdrainAxiomApiKey!.hashCode) +
    (isLogdrainCustomEnabled == null ? 0 : isLogdrainCustomEnabled!.hashCode) +
    (logdrainCustomConfig == null ? 0 : logdrainCustomConfig!.hashCode) +
    (logdrainCustomConfigParser == null ? 0 : logdrainCustomConfigParser!.hashCode) +
    (isLogdrainCloudwatchEnabled == null ? 0 : isLogdrainCloudwatchEnabled!.hashCode) +
    (logdrainCloudwatchRegion == null ? 0 : logdrainCloudwatchRegion!.hashCode) +
    (logdrainCloudwatchGroup == null ? 0 : logdrainCloudwatchGroup!.hashCode) +
    (logdrainCloudwatchStreamPrefix == null ? 0 : logdrainCloudwatchStreamPrefix!.hashCode);

  @override
  String toString() => 'UpdateServerLogDrainsRequest[isLogdrainNewrelicEnabled=$isLogdrainNewrelicEnabled, logdrainNewrelicLicenseKey=$logdrainNewrelicLicenseKey, logdrainNewrelicBaseUri=$logdrainNewrelicBaseUri, isLogdrainAxiomEnabled=$isLogdrainAxiomEnabled, logdrainAxiomDatasetName=$logdrainAxiomDatasetName, logdrainAxiomDomain=$logdrainAxiomDomain, logdrainAxiomApiKey=$logdrainAxiomApiKey, isLogdrainCustomEnabled=$isLogdrainCustomEnabled, logdrainCustomConfig=$logdrainCustomConfig, logdrainCustomConfigParser=$logdrainCustomConfigParser, isLogdrainCloudwatchEnabled=$isLogdrainCloudwatchEnabled, logdrainCloudwatchRegion=$logdrainCloudwatchRegion, logdrainCloudwatchGroup=$logdrainCloudwatchGroup, logdrainCloudwatchStreamPrefix=$logdrainCloudwatchStreamPrefix]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.isLogdrainNewrelicEnabled != null) {
      json[r'is_logdrain_newrelic_enabled'] = this.isLogdrainNewrelicEnabled;
    } else {
      json[r'is_logdrain_newrelic_enabled'] = null;
    }
    if (this.logdrainNewrelicLicenseKey != null) {
      json[r'logdrain_newrelic_license_key'] = this.logdrainNewrelicLicenseKey;
    } else {
      json[r'logdrain_newrelic_license_key'] = null;
    }
    if (this.logdrainNewrelicBaseUri != null) {
      json[r'logdrain_newrelic_base_uri'] = this.logdrainNewrelicBaseUri;
    } else {
      json[r'logdrain_newrelic_base_uri'] = null;
    }
    if (this.isLogdrainAxiomEnabled != null) {
      json[r'is_logdrain_axiom_enabled'] = this.isLogdrainAxiomEnabled;
    } else {
      json[r'is_logdrain_axiom_enabled'] = null;
    }
    if (this.logdrainAxiomDatasetName != null) {
      json[r'logdrain_axiom_dataset_name'] = this.logdrainAxiomDatasetName;
    } else {
      json[r'logdrain_axiom_dataset_name'] = null;
    }
    if (this.logdrainAxiomDomain != null) {
      json[r'logdrain_axiom_domain'] = this.logdrainAxiomDomain;
    } else {
      json[r'logdrain_axiom_domain'] = null;
    }
    if (this.logdrainAxiomApiKey != null) {
      json[r'logdrain_axiom_api_key'] = this.logdrainAxiomApiKey;
    } else {
      json[r'logdrain_axiom_api_key'] = null;
    }
    if (this.isLogdrainCustomEnabled != null) {
      json[r'is_logdrain_custom_enabled'] = this.isLogdrainCustomEnabled;
    } else {
      json[r'is_logdrain_custom_enabled'] = null;
    }
    if (this.logdrainCustomConfig != null) {
      json[r'logdrain_custom_config'] = this.logdrainCustomConfig;
    } else {
      json[r'logdrain_custom_config'] = null;
    }
    if (this.logdrainCustomConfigParser != null) {
      json[r'logdrain_custom_config_parser'] = this.logdrainCustomConfigParser;
    } else {
      json[r'logdrain_custom_config_parser'] = null;
    }
    if (this.isLogdrainCloudwatchEnabled != null) {
      json[r'is_logdrain_cloudwatch_enabled'] = this.isLogdrainCloudwatchEnabled;
    } else {
      json[r'is_logdrain_cloudwatch_enabled'] = null;
    }
    if (this.logdrainCloudwatchRegion != null) {
      json[r'logdrain_cloudwatch_region'] = this.logdrainCloudwatchRegion;
    } else {
      json[r'logdrain_cloudwatch_region'] = null;
    }
    if (this.logdrainCloudwatchGroup != null) {
      json[r'logdrain_cloudwatch_group'] = this.logdrainCloudwatchGroup;
    } else {
      json[r'logdrain_cloudwatch_group'] = null;
    }
    if (this.logdrainCloudwatchStreamPrefix != null) {
      json[r'logdrain_cloudwatch_stream_prefix'] = this.logdrainCloudwatchStreamPrefix;
    } else {
      json[r'logdrain_cloudwatch_stream_prefix'] = null;
    }
    return json;
  }

  /// Returns a new [UpdateServerLogDrainsRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UpdateServerLogDrainsRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "UpdateServerLogDrainsRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "UpdateServerLogDrainsRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return UpdateServerLogDrainsRequest(
        isLogdrainNewrelicEnabled: mapValueOfType<bool>(json, r'is_logdrain_newrelic_enabled'),
        logdrainNewrelicLicenseKey: mapValueOfType<String>(json, r'logdrain_newrelic_license_key'),
        logdrainNewrelicBaseUri: mapValueOfType<String>(json, r'logdrain_newrelic_base_uri'),
        isLogdrainAxiomEnabled: mapValueOfType<bool>(json, r'is_logdrain_axiom_enabled'),
        logdrainAxiomDatasetName: mapValueOfType<String>(json, r'logdrain_axiom_dataset_name'),
        logdrainAxiomDomain: mapValueOfType<String>(json, r'logdrain_axiom_domain'),
        logdrainAxiomApiKey: mapValueOfType<String>(json, r'logdrain_axiom_api_key'),
        isLogdrainCustomEnabled: mapValueOfType<bool>(json, r'is_logdrain_custom_enabled'),
        logdrainCustomConfig: mapValueOfType<String>(json, r'logdrain_custom_config'),
        logdrainCustomConfigParser: mapValueOfType<String>(json, r'logdrain_custom_config_parser'),
        isLogdrainCloudwatchEnabled: mapValueOfType<bool>(json, r'is_logdrain_cloudwatch_enabled'),
        logdrainCloudwatchRegion: mapValueOfType<Object>(json, r'logdrain_cloudwatch_region'),
        logdrainCloudwatchGroup: mapValueOfType<Object>(json, r'logdrain_cloudwatch_group'),
        logdrainCloudwatchStreamPrefix: mapValueOfType<Object>(json, r'logdrain_cloudwatch_stream_prefix'),
      );
    }
    return null;
  }

  static List<UpdateServerLogDrainsRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UpdateServerLogDrainsRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UpdateServerLogDrainsRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UpdateServerLogDrainsRequest> mapFromJson(dynamic json) {
    final map = <String, UpdateServerLogDrainsRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UpdateServerLogDrainsRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UpdateServerLogDrainsRequest-objects as value to a dart map
  static Map<String, List<UpdateServerLogDrainsRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UpdateServerLogDrainsRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UpdateServerLogDrainsRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

