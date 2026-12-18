//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ImportServerTransferBundleRequest {
  /// Returns a new [ImportServerTransferBundleRequest] instance.
  ImportServerTransferBundleRequest({
    this.bundle = const {},
    this.dryRun = false,
    this.preserveUuids = true,
    this.adoptMode = true,
  });

  /// Transfer bundle
  Map<String, Object> bundle;

  bool dryRun;

  bool preserveUuids;

  /// Import without forcing redeploy; keep statuses for adoption
  bool adoptMode;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ImportServerTransferBundleRequest &&
    _deepEquality.equals(other.bundle, bundle) &&
    other.dryRun == dryRun &&
    other.preserveUuids == preserveUuids &&
    other.adoptMode == adoptMode;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (bundle.hashCode) +
    (dryRun.hashCode) +
    (preserveUuids.hashCode) +
    (adoptMode.hashCode);

  @override
  String toString() => 'ImportServerTransferBundleRequest[bundle=$bundle, dryRun=$dryRun, preserveUuids=$preserveUuids, adoptMode=$adoptMode]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'bundle'] = this.bundle;
      json[r'dry_run'] = this.dryRun;
      json[r'preserve_uuids'] = this.preserveUuids;
      json[r'adopt_mode'] = this.adoptMode;
    return json;
  }

  /// Returns a new [ImportServerTransferBundleRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ImportServerTransferBundleRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ImportServerTransferBundleRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ImportServerTransferBundleRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ImportServerTransferBundleRequest(
        bundle: mapCastOfType<String, Object>(json, r'bundle') ?? const {},
        dryRun: mapValueOfType<bool>(json, r'dry_run') ?? false,
        preserveUuids: mapValueOfType<bool>(json, r'preserve_uuids') ?? true,
        adoptMode: mapValueOfType<bool>(json, r'adopt_mode') ?? true,
      );
    }
    return null;
  }

  static List<ImportServerTransferBundleRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ImportServerTransferBundleRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ImportServerTransferBundleRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ImportServerTransferBundleRequest> mapFromJson(dynamic json) {
    final map = <String, ImportServerTransferBundleRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ImportServerTransferBundleRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ImportServerTransferBundleRequest-objects as value to a dart map
  static Map<String, List<ImportServerTransferBundleRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ImportServerTransferBundleRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ImportServerTransferBundleRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

