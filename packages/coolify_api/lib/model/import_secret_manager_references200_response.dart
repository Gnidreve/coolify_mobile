//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ImportSecretManagerReferences200Response {
  /// Returns a new [ImportSecretManagerReferences200Response] instance.
  ImportSecretManagerReferences200Response({
    this.imported = const [],
    this.skipped = const [],
  });

  List<String> imported;

  List<String> skipped;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ImportSecretManagerReferences200Response &&
    _deepEquality.equals(other.imported, imported) &&
    _deepEquality.equals(other.skipped, skipped);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (imported.hashCode) +
    (skipped.hashCode);

  @override
  String toString() => 'ImportSecretManagerReferences200Response[imported=$imported, skipped=$skipped]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'imported'] = this.imported;
      json[r'skipped'] = this.skipped;
    return json;
  }

  /// Returns a new [ImportSecretManagerReferences200Response] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ImportSecretManagerReferences200Response? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ImportSecretManagerReferences200Response[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ImportSecretManagerReferences200Response[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ImportSecretManagerReferences200Response(
        imported: json[r'imported'] is Iterable
            ? (json[r'imported'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        skipped: json[r'skipped'] is Iterable
            ? (json[r'skipped'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<ImportSecretManagerReferences200Response> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ImportSecretManagerReferences200Response>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ImportSecretManagerReferences200Response.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ImportSecretManagerReferences200Response> mapFromJson(dynamic json) {
    final map = <String, ImportSecretManagerReferences200Response>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ImportSecretManagerReferences200Response.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ImportSecretManagerReferences200Response-objects as value to a dart map
  static Map<String, List<ImportSecretManagerReferences200Response>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ImportSecretManagerReferences200Response>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ImportSecretManagerReferences200Response.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

