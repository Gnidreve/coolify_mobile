//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SecurityStatusActionsInner {
  /// Returns a new [SecurityStatusActionsInner] instance.
  SecurityStatusActionsInner({
    this.type,
    this.sentence,
    this.target,
    this.copy,
    this.image,
    this.ref,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? type;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? sentence;

  Object? target;

  Object? copy;

  Object? image;

  Object? ref;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SecurityStatusActionsInner &&
    other.type == type &&
    other.sentence == sentence &&
    other.target == target &&
    other.copy == copy &&
    other.image == image &&
    other.ref == ref;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (type == null ? 0 : type!.hashCode) +
    (sentence == null ? 0 : sentence!.hashCode) +
    (target == null ? 0 : target!.hashCode) +
    (copy == null ? 0 : copy!.hashCode) +
    (image == null ? 0 : image!.hashCode) +
    (ref == null ? 0 : ref!.hashCode);

  @override
  String toString() => 'SecurityStatusActionsInner[type=$type, sentence=$sentence, target=$target, copy=$copy, image=$image, ref=$ref]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.type != null) {
      json[r'type'] = this.type;
    } else {
      json[r'type'] = null;
    }
    if (this.sentence != null) {
      json[r'sentence'] = this.sentence;
    } else {
      json[r'sentence'] = null;
    }
    if (this.target != null) {
      json[r'target'] = this.target;
    } else {
      json[r'target'] = null;
    }
    if (this.copy != null) {
      json[r'copy'] = this.copy;
    } else {
      json[r'copy'] = null;
    }
    if (this.image != null) {
      json[r'image'] = this.image;
    } else {
      json[r'image'] = null;
    }
    if (this.ref != null) {
      json[r'ref'] = this.ref;
    } else {
      json[r'ref'] = null;
    }
    return json;
  }

  /// Returns a new [SecurityStatusActionsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SecurityStatusActionsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SecurityStatusActionsInner[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "SecurityStatusActionsInner[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return SecurityStatusActionsInner(
        type: mapValueOfType<String>(json, r'type'),
        sentence: mapValueOfType<String>(json, r'sentence'),
        target: mapValueOfType<Object>(json, r'target'),
        copy: mapValueOfType<Object>(json, r'copy'),
        image: mapValueOfType<Object>(json, r'image'),
        ref: mapValueOfType<Object>(json, r'ref'),
      );
    }
    return null;
  }

  static List<SecurityStatusActionsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SecurityStatusActionsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SecurityStatusActionsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SecurityStatusActionsInner> mapFromJson(dynamic json) {
    final map = <String, SecurityStatusActionsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SecurityStatusActionsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SecurityStatusActionsInner-objects as value to a dart map
  static Map<String, List<SecurityStatusActionsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SecurityStatusActionsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SecurityStatusActionsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

