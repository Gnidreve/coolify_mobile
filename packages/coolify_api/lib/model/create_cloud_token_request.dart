//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CreateCloudTokenRequest {
  /// Returns a new [CreateCloudTokenRequest] instance.
  CreateCloudTokenRequest({
    required this.provider,
    required this.token,
    required this.name,
  });

  /// The cloud provider.
  CreateCloudTokenRequestProviderEnum provider;

  /// The API token for the cloud provider.
  String token;

  /// A friendly name for the token.
  String name;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateCloudTokenRequest &&
    other.provider == provider &&
    other.token == token &&
    other.name == name;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (provider.hashCode) +
    (token.hashCode) +
    (name.hashCode);

  @override
  String toString() => 'CreateCloudTokenRequest[provider=$provider, token=$token, name=$name]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'provider'] = this.provider;
      json[r'token'] = this.token;
      json[r'name'] = this.name;
    return json;
  }

  /// Returns a new [CreateCloudTokenRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateCloudTokenRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CreateCloudTokenRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "CreateCloudTokenRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return CreateCloudTokenRequest(
        provider: CreateCloudTokenRequestProviderEnum.fromJson(json[r'provider'])!,
        token: mapValueOfType<String>(json, r'token')!,
        name: mapValueOfType<String>(json, r'name')!,
      );
    }
    return null;
  }

  static List<CreateCloudTokenRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateCloudTokenRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateCloudTokenRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateCloudTokenRequest> mapFromJson(dynamic json) {
    final map = <String, CreateCloudTokenRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateCloudTokenRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateCloudTokenRequest-objects as value to a dart map
  static Map<String, List<CreateCloudTokenRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateCloudTokenRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateCloudTokenRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'provider',
    'token',
    'name',
  };
}

/// The cloud provider.
class CreateCloudTokenRequestProviderEnum {
  /// Instantiate a new enum with the provided [value].
  const CreateCloudTokenRequestProviderEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const hetzner = CreateCloudTokenRequestProviderEnum._(r'hetzner');
  static const digitalocean = CreateCloudTokenRequestProviderEnum._(r'digitalocean');
  static const vultr = CreateCloudTokenRequestProviderEnum._(r'vultr');
  static const hostinger = CreateCloudTokenRequestProviderEnum._(r'hostinger');

  /// List of all possible values in this [enum][CreateCloudTokenRequestProviderEnum].
  static const values = <CreateCloudTokenRequestProviderEnum>[
    hetzner,
    digitalocean,
    vultr,
    hostinger,
  ];

  static CreateCloudTokenRequestProviderEnum? fromJson(dynamic value) => CreateCloudTokenRequestProviderEnumTypeTransformer().decode(value);

  static List<CreateCloudTokenRequestProviderEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateCloudTokenRequestProviderEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateCloudTokenRequestProviderEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [CreateCloudTokenRequestProviderEnum] to String,
/// and [decode] dynamic data back to [CreateCloudTokenRequestProviderEnum].
class CreateCloudTokenRequestProviderEnumTypeTransformer {
  factory CreateCloudTokenRequestProviderEnumTypeTransformer() => _instance ??= const CreateCloudTokenRequestProviderEnumTypeTransformer._();

  const CreateCloudTokenRequestProviderEnumTypeTransformer._();

  String encode(CreateCloudTokenRequestProviderEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a CreateCloudTokenRequestProviderEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  CreateCloudTokenRequestProviderEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'hetzner': return CreateCloudTokenRequestProviderEnum.hetzner;
        case r'digitalocean': return CreateCloudTokenRequestProviderEnum.digitalocean;
        case r'vultr': return CreateCloudTokenRequestProviderEnum.vultr;
        case r'hostinger': return CreateCloudTokenRequestProviderEnum.hostinger;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [CreateCloudTokenRequestProviderEnumTypeTransformer] instance.
  static CreateCloudTokenRequestProviderEnumTypeTransformer? _instance;
}


