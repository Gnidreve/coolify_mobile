//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class UpdateServerImageScanningRequest {
  /// Returns a new [UpdateServerImageScanningRequest] instance.
  UpdateServerImageScanningRequest({
    this.isImageScanEnabled,
    this.imageScanMemoryMb,
    this.imageScanSyftTimeout,
    this.imageScanGrypeTimeout,
    this.imageScanCpus,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isImageScanEnabled;

  /// Memory limit of each scanner step, in MB. A value above the memory of the server is refused. Allowed: 1024, 2048, 4096, 8192.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? imageScanMemoryMb;

  /// Time limit of one Syft run (package list of an image), in seconds. Allowed: 300, 600, 1200, 1800, 3600.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? imageScanSyftTimeout;

  /// Time limit of one Grype run (vulnerability match), in seconds. Allowed: 300, 600, 1200, 1800, 3600.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? imageScanGrypeTimeout;

  /// CPU limit of each scanner step. A value above the CPU count of the server is refused. Allowed: 0.5, 1, 2, 4.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  num? imageScanCpus;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UpdateServerImageScanningRequest &&
    other.isImageScanEnabled == isImageScanEnabled &&
    other.imageScanMemoryMb == imageScanMemoryMb &&
    other.imageScanSyftTimeout == imageScanSyftTimeout &&
    other.imageScanGrypeTimeout == imageScanGrypeTimeout &&
    other.imageScanCpus == imageScanCpus;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (isImageScanEnabled == null ? 0 : isImageScanEnabled!.hashCode) +
    (imageScanMemoryMb == null ? 0 : imageScanMemoryMb!.hashCode) +
    (imageScanSyftTimeout == null ? 0 : imageScanSyftTimeout!.hashCode) +
    (imageScanGrypeTimeout == null ? 0 : imageScanGrypeTimeout!.hashCode) +
    (imageScanCpus == null ? 0 : imageScanCpus!.hashCode);

  @override
  String toString() => 'UpdateServerImageScanningRequest[isImageScanEnabled=$isImageScanEnabled, imageScanMemoryMb=$imageScanMemoryMb, imageScanSyftTimeout=$imageScanSyftTimeout, imageScanGrypeTimeout=$imageScanGrypeTimeout, imageScanCpus=$imageScanCpus]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.isImageScanEnabled != null) {
      json[r'is_image_scan_enabled'] = this.isImageScanEnabled;
    } else {
      json[r'is_image_scan_enabled'] = null;
    }
    if (this.imageScanMemoryMb != null) {
      json[r'image_scan_memory_mb'] = this.imageScanMemoryMb;
    } else {
      json[r'image_scan_memory_mb'] = null;
    }
    if (this.imageScanSyftTimeout != null) {
      json[r'image_scan_syft_timeout'] = this.imageScanSyftTimeout;
    } else {
      json[r'image_scan_syft_timeout'] = null;
    }
    if (this.imageScanGrypeTimeout != null) {
      json[r'image_scan_grype_timeout'] = this.imageScanGrypeTimeout;
    } else {
      json[r'image_scan_grype_timeout'] = null;
    }
    if (this.imageScanCpus != null) {
      json[r'image_scan_cpus'] = this.imageScanCpus;
    } else {
      json[r'image_scan_cpus'] = null;
    }
    return json;
  }

  /// Returns a new [UpdateServerImageScanningRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UpdateServerImageScanningRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "UpdateServerImageScanningRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "UpdateServerImageScanningRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return UpdateServerImageScanningRequest(
        isImageScanEnabled: mapValueOfType<bool>(json, r'is_image_scan_enabled'),
        imageScanMemoryMb: mapValueOfType<int>(json, r'image_scan_memory_mb'),
        imageScanSyftTimeout: mapValueOfType<int>(json, r'image_scan_syft_timeout'),
        imageScanGrypeTimeout: mapValueOfType<int>(json, r'image_scan_grype_timeout'),
        imageScanCpus: num.parse('${json[r'image_scan_cpus']}'),
      );
    }
    return null;
  }

  static List<UpdateServerImageScanningRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UpdateServerImageScanningRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UpdateServerImageScanningRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UpdateServerImageScanningRequest> mapFromJson(dynamic json) {
    final map = <String, UpdateServerImageScanningRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UpdateServerImageScanningRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UpdateServerImageScanningRequest-objects as value to a dart map
  static Map<String, List<UpdateServerImageScanningRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UpdateServerImageScanningRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UpdateServerImageScanningRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

