//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ReleaseApplicationDnsRecord200Response {
  /// Returns a new [ReleaseApplicationDnsRecord200Response] instance.
  ReleaseApplicationDnsRecord200Response({
    this.result,
    this.message,
  });

  ReleaseApplicationDnsRecord200ResponseResultEnum? result;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? message;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReleaseApplicationDnsRecord200Response &&
    other.result == result &&
    other.message == message;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (result == null ? 0 : result!.hashCode) +
    (message == null ? 0 : message!.hashCode);

  @override
  String toString() => 'ReleaseApplicationDnsRecord200Response[result=$result, message=$message]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.result != null) {
      json[r'result'] = this.result;
    } else {
      json[r'result'] = null;
    }
    if (this.message != null) {
      json[r'message'] = this.message;
    } else {
      json[r'message'] = null;
    }
    return json;
  }

  /// Returns a new [ReleaseApplicationDnsRecord200Response] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReleaseApplicationDnsRecord200Response? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ReleaseApplicationDnsRecord200Response[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ReleaseApplicationDnsRecord200Response[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ReleaseApplicationDnsRecord200Response(
        result: ReleaseApplicationDnsRecord200ResponseResultEnum.fromJson(json[r'result']),
        message: mapValueOfType<String>(json, r'message'),
      );
    }
    return null;
  }

  static List<ReleaseApplicationDnsRecord200Response> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReleaseApplicationDnsRecord200Response>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReleaseApplicationDnsRecord200Response.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReleaseApplicationDnsRecord200Response> mapFromJson(dynamic json) {
    final map = <String, ReleaseApplicationDnsRecord200Response>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReleaseApplicationDnsRecord200Response.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReleaseApplicationDnsRecord200Response-objects as value to a dart map
  static Map<String, List<ReleaseApplicationDnsRecord200Response>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReleaseApplicationDnsRecord200Response>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReleaseApplicationDnsRecord200Response.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class ReleaseApplicationDnsRecord200ResponseResultEnum {
  /// Instantiate a new enum with the provided [value].
  const ReleaseApplicationDnsRecord200ResponseResultEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const deleted = ReleaseApplicationDnsRecord200ResponseResultEnum._(r'deleted');
  static const alreadyGone = ReleaseApplicationDnsRecord200ResponseResultEnum._(r'already_gone');
  static const notOwned = ReleaseApplicationDnsRecord200ResponseResultEnum._(r'not_owned');
  static const changedExternally = ReleaseApplicationDnsRecord200ResponseResultEnum._(r'changed_externally');
  static const kept = ReleaseApplicationDnsRecord200ResponseResultEnum._(r'kept');

  /// List of all possible values in this [enum][ReleaseApplicationDnsRecord200ResponseResultEnum].
  static const values = <ReleaseApplicationDnsRecord200ResponseResultEnum>[
    deleted,
    alreadyGone,
    notOwned,
    changedExternally,
    kept,
  ];

  static ReleaseApplicationDnsRecord200ResponseResultEnum? fromJson(dynamic value) => ReleaseApplicationDnsRecord200ResponseResultEnumTypeTransformer().decode(value);

  static List<ReleaseApplicationDnsRecord200ResponseResultEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReleaseApplicationDnsRecord200ResponseResultEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReleaseApplicationDnsRecord200ResponseResultEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ReleaseApplicationDnsRecord200ResponseResultEnum] to String,
/// and [decode] dynamic data back to [ReleaseApplicationDnsRecord200ResponseResultEnum].
class ReleaseApplicationDnsRecord200ResponseResultEnumTypeTransformer {
  factory ReleaseApplicationDnsRecord200ResponseResultEnumTypeTransformer() => _instance ??= const ReleaseApplicationDnsRecord200ResponseResultEnumTypeTransformer._();

  const ReleaseApplicationDnsRecord200ResponseResultEnumTypeTransformer._();

  String encode(ReleaseApplicationDnsRecord200ResponseResultEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ReleaseApplicationDnsRecord200ResponseResultEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ReleaseApplicationDnsRecord200ResponseResultEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'deleted': return ReleaseApplicationDnsRecord200ResponseResultEnum.deleted;
        case r'already_gone': return ReleaseApplicationDnsRecord200ResponseResultEnum.alreadyGone;
        case r'not_owned': return ReleaseApplicationDnsRecord200ResponseResultEnum.notOwned;
        case r'changed_externally': return ReleaseApplicationDnsRecord200ResponseResultEnum.changedExternally;
        case r'kept': return ReleaseApplicationDnsRecord200ResponseResultEnum.kept;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ReleaseApplicationDnsRecord200ResponseResultEnumTypeTransformer] instance.
  static ReleaseApplicationDnsRecord200ResponseResultEnumTypeTransformer? _instance;
}


