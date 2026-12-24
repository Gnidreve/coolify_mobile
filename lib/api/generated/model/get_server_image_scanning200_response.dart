//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GetServerImageScanning200Response {
  /// Returns a new [GetServerImageScanning200Response] instance.
  GetServerImageScanning200Response({
    this.isImageScanEnabled,
    this.imageScanMemoryMb,
    this.imageScanSyftTimeout,
    this.imageScanGrypeTimeout,
    this.imageScanCpus,
    this.scannerState,
    this.scannerFailedStep,
    this.scannerBuiltAt,
    this.scannerDiskUsedBytes,
  });

  /// Whether the server scans the images of its resources.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isImageScanEnabled;

  /// Memory limit of each scanner step, in MB. Allowed: 1024, 2048, 4096, 8192.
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

  /// CPU limit of each scanner step. Allowed: 0.5, 1, 2, 4.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  num? imageScanCpus;

  /// State of the scanner on the server. Null when unknown.
  GetServerImageScanning200ResponseScannerStateEnum? scannerState;

  /// The step that failed when scanner_state is failed.
  Object? scannerFailedStep;

  /// Time of the vulnerability database on the server.
  Object? scannerBuiltAt;

  /// Disk space that the scanner uses on the server.
  Object? scannerDiskUsedBytes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GetServerImageScanning200Response &&
    other.isImageScanEnabled == isImageScanEnabled &&
    other.imageScanMemoryMb == imageScanMemoryMb &&
    other.imageScanSyftTimeout == imageScanSyftTimeout &&
    other.imageScanGrypeTimeout == imageScanGrypeTimeout &&
    other.imageScanCpus == imageScanCpus &&
    other.scannerState == scannerState &&
    other.scannerFailedStep == scannerFailedStep &&
    other.scannerBuiltAt == scannerBuiltAt &&
    other.scannerDiskUsedBytes == scannerDiskUsedBytes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (isImageScanEnabled == null ? 0 : isImageScanEnabled!.hashCode) +
    (imageScanMemoryMb == null ? 0 : imageScanMemoryMb!.hashCode) +
    (imageScanSyftTimeout == null ? 0 : imageScanSyftTimeout!.hashCode) +
    (imageScanGrypeTimeout == null ? 0 : imageScanGrypeTimeout!.hashCode) +
    (imageScanCpus == null ? 0 : imageScanCpus!.hashCode) +
    (scannerState == null ? 0 : scannerState!.hashCode) +
    (scannerFailedStep == null ? 0 : scannerFailedStep!.hashCode) +
    (scannerBuiltAt == null ? 0 : scannerBuiltAt!.hashCode) +
    (scannerDiskUsedBytes == null ? 0 : scannerDiskUsedBytes!.hashCode);

  @override
  String toString() => 'GetServerImageScanning200Response[isImageScanEnabled=$isImageScanEnabled, imageScanMemoryMb=$imageScanMemoryMb, imageScanSyftTimeout=$imageScanSyftTimeout, imageScanGrypeTimeout=$imageScanGrypeTimeout, imageScanCpus=$imageScanCpus, scannerState=$scannerState, scannerFailedStep=$scannerFailedStep, scannerBuiltAt=$scannerBuiltAt, scannerDiskUsedBytes=$scannerDiskUsedBytes]';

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
    if (this.scannerState != null) {
      json[r'scanner_state'] = this.scannerState;
    } else {
      json[r'scanner_state'] = null;
    }
    if (this.scannerFailedStep != null) {
      json[r'scanner_failed_step'] = this.scannerFailedStep;
    } else {
      json[r'scanner_failed_step'] = null;
    }
    if (this.scannerBuiltAt != null) {
      json[r'scanner_built_at'] = this.scannerBuiltAt;
    } else {
      json[r'scanner_built_at'] = null;
    }
    if (this.scannerDiskUsedBytes != null) {
      json[r'scanner_disk_used_bytes'] = this.scannerDiskUsedBytes;
    } else {
      json[r'scanner_disk_used_bytes'] = null;
    }
    return json;
  }

  /// Returns a new [GetServerImageScanning200Response] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GetServerImageScanning200Response? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GetServerImageScanning200Response[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "GetServerImageScanning200Response[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return GetServerImageScanning200Response(
        isImageScanEnabled: mapValueOfType<bool>(json, r'is_image_scan_enabled'),
        imageScanMemoryMb: mapValueOfType<int>(json, r'image_scan_memory_mb'),
        imageScanSyftTimeout: mapValueOfType<int>(json, r'image_scan_syft_timeout'),
        imageScanGrypeTimeout: mapValueOfType<int>(json, r'image_scan_grype_timeout'),
        imageScanCpus: num.parse('${json[r'image_scan_cpus']}'),
        scannerState: GetServerImageScanning200ResponseScannerStateEnum.fromJson(json[r'scanner_state']),
        scannerFailedStep: mapValueOfType<Object>(json, r'scanner_failed_step'),
        scannerBuiltAt: mapValueOfType<Object>(json, r'scanner_built_at'),
        scannerDiskUsedBytes: mapValueOfType<Object>(json, r'scanner_disk_used_bytes'),
      );
    }
    return null;
  }

  static List<GetServerImageScanning200Response> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GetServerImageScanning200Response>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GetServerImageScanning200Response.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GetServerImageScanning200Response> mapFromJson(dynamic json) {
    final map = <String, GetServerImageScanning200Response>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GetServerImageScanning200Response.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GetServerImageScanning200Response-objects as value to a dart map
  static Map<String, List<GetServerImageScanning200Response>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GetServerImageScanning200Response>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GetServerImageScanning200Response.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

/// State of the scanner on the server. Null when unknown.
class GetServerImageScanning200ResponseScannerStateEnum {
  /// Instantiate a new enum with the provided [value].
  const GetServerImageScanning200ResponseScannerStateEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pulling = GetServerImageScanning200ResponseScannerStateEnum._(r'pulling');
  static const updatingDatabase = GetServerImageScanning200ResponseScannerStateEnum._(r'updating_database');
  static const ready = GetServerImageScanning200ResponseScannerStateEnum._(r'ready');
  static const failed = GetServerImageScanning200ResponseScannerStateEnum._(r'failed');

  /// List of all possible values in this [enum][GetServerImageScanning200ResponseScannerStateEnum].
  static const values = <GetServerImageScanning200ResponseScannerStateEnum>[
    pulling,
    updatingDatabase,
    ready,
    failed,
  ];

  static GetServerImageScanning200ResponseScannerStateEnum? fromJson(dynamic value) => GetServerImageScanning200ResponseScannerStateEnumTypeTransformer().decode(value);

  static List<GetServerImageScanning200ResponseScannerStateEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GetServerImageScanning200ResponseScannerStateEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GetServerImageScanning200ResponseScannerStateEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [GetServerImageScanning200ResponseScannerStateEnum] to String,
/// and [decode] dynamic data back to [GetServerImageScanning200ResponseScannerStateEnum].
class GetServerImageScanning200ResponseScannerStateEnumTypeTransformer {
  factory GetServerImageScanning200ResponseScannerStateEnumTypeTransformer() => _instance ??= const GetServerImageScanning200ResponseScannerStateEnumTypeTransformer._();

  const GetServerImageScanning200ResponseScannerStateEnumTypeTransformer._();

  String encode(GetServerImageScanning200ResponseScannerStateEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a GetServerImageScanning200ResponseScannerStateEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  GetServerImageScanning200ResponseScannerStateEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pulling': return GetServerImageScanning200ResponseScannerStateEnum.pulling;
        case r'updating_database': return GetServerImageScanning200ResponseScannerStateEnum.updatingDatabase;
        case r'ready': return GetServerImageScanning200ResponseScannerStateEnum.ready;
        case r'failed': return GetServerImageScanning200ResponseScannerStateEnum.failed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [GetServerImageScanning200ResponseScannerStateEnumTypeTransformer] instance.
  static GetServerImageScanning200ResponseScannerStateEnumTypeTransformer? _instance;
}


