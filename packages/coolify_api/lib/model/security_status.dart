//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SecurityStatus {
  /// Returns a new [SecurityStatus] instance.
  SecurityStatus({
    this.status,
    this.label,
    this.action,
    this.checkReason,
    this.problemCount,
    this.exploitedCount,
    this.anyExploited,
    this.criticalCount,
    this.highCount,
    this.mediumCount,
    this.eol,
    this.checkedAt,
    this.actions = const [],
  });

  SecurityStatusStatusEnum? status;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? label;

  /// What to do, as the UI shows it.
  Object? action;

  Object? checkReason;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? problemCount;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? exploitedCount;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? anyExploited;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? criticalCount;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? highCount;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? mediumCount;

  /// The end-of-life OS of the image.
  Object? eol;

  Object? checkedAt;

  List<SecurityStatusActionsInner> actions;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SecurityStatus &&
    other.status == status &&
    other.label == label &&
    other.action == action &&
    other.checkReason == checkReason &&
    other.problemCount == problemCount &&
    other.exploitedCount == exploitedCount &&
    other.anyExploited == anyExploited &&
    other.criticalCount == criticalCount &&
    other.highCount == highCount &&
    other.mediumCount == mediumCount &&
    other.eol == eol &&
    other.checkedAt == checkedAt &&
    _deepEquality.equals(other.actions, actions);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (status == null ? 0 : status!.hashCode) +
    (label == null ? 0 : label!.hashCode) +
    (action == null ? 0 : action!.hashCode) +
    (checkReason == null ? 0 : checkReason!.hashCode) +
    (problemCount == null ? 0 : problemCount!.hashCode) +
    (exploitedCount == null ? 0 : exploitedCount!.hashCode) +
    (anyExploited == null ? 0 : anyExploited!.hashCode) +
    (criticalCount == null ? 0 : criticalCount!.hashCode) +
    (highCount == null ? 0 : highCount!.hashCode) +
    (mediumCount == null ? 0 : mediumCount!.hashCode) +
    (eol == null ? 0 : eol!.hashCode) +
    (checkedAt == null ? 0 : checkedAt!.hashCode) +
    (actions.hashCode);

  @override
  String toString() => 'SecurityStatus[status=$status, label=$label, action=$action, checkReason=$checkReason, problemCount=$problemCount, exploitedCount=$exploitedCount, anyExploited=$anyExploited, criticalCount=$criticalCount, highCount=$highCount, mediumCount=$mediumCount, eol=$eol, checkedAt=$checkedAt, actions=$actions]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
    }
    if (this.label != null) {
      json[r'label'] = this.label;
    } else {
      json[r'label'] = null;
    }
    if (this.action != null) {
      json[r'action'] = this.action;
    } else {
      json[r'action'] = null;
    }
    if (this.checkReason != null) {
      json[r'check_reason'] = this.checkReason;
    } else {
      json[r'check_reason'] = null;
    }
    if (this.problemCount != null) {
      json[r'problem_count'] = this.problemCount;
    } else {
      json[r'problem_count'] = null;
    }
    if (this.exploitedCount != null) {
      json[r'exploited_count'] = this.exploitedCount;
    } else {
      json[r'exploited_count'] = null;
    }
    if (this.anyExploited != null) {
      json[r'any_exploited'] = this.anyExploited;
    } else {
      json[r'any_exploited'] = null;
    }
    if (this.criticalCount != null) {
      json[r'critical_count'] = this.criticalCount;
    } else {
      json[r'critical_count'] = null;
    }
    if (this.highCount != null) {
      json[r'high_count'] = this.highCount;
    } else {
      json[r'high_count'] = null;
    }
    if (this.mediumCount != null) {
      json[r'medium_count'] = this.mediumCount;
    } else {
      json[r'medium_count'] = null;
    }
    if (this.eol != null) {
      json[r'eol'] = this.eol;
    } else {
      json[r'eol'] = null;
    }
    if (this.checkedAt != null) {
      json[r'checked_at'] = this.checkedAt;
    } else {
      json[r'checked_at'] = null;
    }
      json[r'actions'] = this.actions;
    return json;
  }

  /// Returns a new [SecurityStatus] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SecurityStatus? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SecurityStatus[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "SecurityStatus[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return SecurityStatus(
        status: SecurityStatusStatusEnum.fromJson(json[r'status']),
        label: mapValueOfType<String>(json, r'label'),
        action: mapValueOfType<Object>(json, r'action'),
        checkReason: mapValueOfType<Object>(json, r'check_reason'),
        problemCount: mapValueOfType<int>(json, r'problem_count'),
        exploitedCount: mapValueOfType<int>(json, r'exploited_count'),
        anyExploited: mapValueOfType<bool>(json, r'any_exploited'),
        criticalCount: mapValueOfType<int>(json, r'critical_count'),
        highCount: mapValueOfType<int>(json, r'high_count'),
        mediumCount: mapValueOfType<int>(json, r'medium_count'),
        eol: mapValueOfType<Object>(json, r'eol'),
        checkedAt: mapValueOfType<Object>(json, r'checked_at'),
        actions: SecurityStatusActionsInner.listFromJson(json[r'actions']),
      );
    }
    return null;
  }

  static List<SecurityStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SecurityStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SecurityStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SecurityStatus> mapFromJson(dynamic json) {
    final map = <String, SecurityStatus>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SecurityStatus.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SecurityStatus-objects as value to a dart map
  static Map<String, List<SecurityStatus>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SecurityStatus>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SecurityStatus.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class SecurityStatusStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const SecurityStatusStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const updateNow = SecurityStatusStatusEnum._(r'update_now');
  static const updateAvailable = SecurityStatusStatusEnum._(r'update_available');
  static const noFix = SecurityStatusStatusEnum._(r'no_fix');
  static const checkNeeded = SecurityStatusStatusEnum._(r'check_needed');
  static const ok = SecurityStatusStatusEnum._(r'ok');
  static const notChecked = SecurityStatusStatusEnum._(r'not_checked');

  /// List of all possible values in this [enum][SecurityStatusStatusEnum].
  static const values = <SecurityStatusStatusEnum>[
    updateNow,
    updateAvailable,
    noFix,
    checkNeeded,
    ok,
    notChecked,
  ];

  static SecurityStatusStatusEnum? fromJson(dynamic value) => SecurityStatusStatusEnumTypeTransformer().decode(value);

  static List<SecurityStatusStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SecurityStatusStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SecurityStatusStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SecurityStatusStatusEnum] to String,
/// and [decode] dynamic data back to [SecurityStatusStatusEnum].
class SecurityStatusStatusEnumTypeTransformer {
  factory SecurityStatusStatusEnumTypeTransformer() => _instance ??= const SecurityStatusStatusEnumTypeTransformer._();

  const SecurityStatusStatusEnumTypeTransformer._();

  String encode(SecurityStatusStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a SecurityStatusStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SecurityStatusStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'update_now': return SecurityStatusStatusEnum.updateNow;
        case r'update_available': return SecurityStatusStatusEnum.updateAvailable;
        case r'no_fix': return SecurityStatusStatusEnum.noFix;
        case r'check_needed': return SecurityStatusStatusEnum.checkNeeded;
        case r'ok': return SecurityStatusStatusEnum.ok;
        case r'not_checked': return SecurityStatusStatusEnum.notChecked;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [SecurityStatusStatusEnumTypeTransformer] instance.
  static SecurityStatusStatusEnumTypeTransformer? _instance;
}


