//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CreateDatabasePostgresqlRequest {
  /// Returns a new [CreateDatabasePostgresqlRequest] instance.
  CreateDatabasePostgresqlRequest({
    required this.serverUuid,
    required this.projectUuid,
    this.environmentName,
    this.environmentUuid,
    this.postgresUser,
    this.postgresPassword,
    this.postgresDb,
    this.postgresInitdbArgs,
    this.postgresHostAuthMethod,
    this.postgresConf,
    this.destinationUuid,
    this.name,
    this.description,
    this.image,
    this.isPublic,
    this.publicPort,
    this.publicPortTimeout,
    this.limitsMemory,
    this.limitsMemorySwap,
    this.limitsMemorySwappiness,
    this.limitsMemoryReservation,
    this.limitsCpus,
    this.limitsCpuset,
    this.limitsCpuShares,
    this.instantDeploy,
    this.tags = const [],
  });

  /// UUID of the server
  String serverUuid;

  /// UUID of the project
  String projectUuid;

  /// Name of the environment. You need to provide at least one of environment_name or environment_uuid.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? environmentName;

  /// UUID of the environment. You need to provide at least one of environment_name or environment_uuid.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? environmentUuid;

  /// PostgreSQL user
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? postgresUser;

  /// PostgreSQL password
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? postgresPassword;

  /// PostgreSQL database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? postgresDb;

  /// PostgreSQL initdb args
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? postgresInitdbArgs;

  /// PostgreSQL host auth method
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? postgresHostAuthMethod;

  /// PostgreSQL conf
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? postgresConf;

  /// UUID of the destination if the server has multiple destinations
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? destinationUuid;

  /// Name of the database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? name;

  /// Description of the database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? description;

  /// Docker Image of the database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? image;

  /// Is the database public?
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isPublic;

  /// Public port of the database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? publicPort;

  /// Public port timeout in seconds (default: 3600)
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? publicPortTimeout;

  /// Memory limit of the database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? limitsMemory;

  /// Memory swap limit of the database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? limitsMemorySwap;

  /// Memory swappiness of the database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? limitsMemorySwappiness;

  /// Memory reservation of the database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? limitsMemoryReservation;

  /// CPU limit of the database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? limitsCpus;

  /// CPU set of the database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? limitsCpuset;

  /// CPU shares of the database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? limitsCpuShares;

  /// Instant deploy the database
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? instantDeploy;

  /// Tags to assign to the database.
  List<String> tags;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateDatabasePostgresqlRequest &&
    other.serverUuid == serverUuid &&
    other.projectUuid == projectUuid &&
    other.environmentName == environmentName &&
    other.environmentUuid == environmentUuid &&
    other.postgresUser == postgresUser &&
    other.postgresPassword == postgresPassword &&
    other.postgresDb == postgresDb &&
    other.postgresInitdbArgs == postgresInitdbArgs &&
    other.postgresHostAuthMethod == postgresHostAuthMethod &&
    other.postgresConf == postgresConf &&
    other.destinationUuid == destinationUuid &&
    other.name == name &&
    other.description == description &&
    other.image == image &&
    other.isPublic == isPublic &&
    other.publicPort == publicPort &&
    other.publicPortTimeout == publicPortTimeout &&
    other.limitsMemory == limitsMemory &&
    other.limitsMemorySwap == limitsMemorySwap &&
    other.limitsMemorySwappiness == limitsMemorySwappiness &&
    other.limitsMemoryReservation == limitsMemoryReservation &&
    other.limitsCpus == limitsCpus &&
    other.limitsCpuset == limitsCpuset &&
    other.limitsCpuShares == limitsCpuShares &&
    other.instantDeploy == instantDeploy &&
    _deepEquality.equals(other.tags, tags);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (serverUuid.hashCode) +
    (projectUuid.hashCode) +
    (environmentName == null ? 0 : environmentName!.hashCode) +
    (environmentUuid == null ? 0 : environmentUuid!.hashCode) +
    (postgresUser == null ? 0 : postgresUser!.hashCode) +
    (postgresPassword == null ? 0 : postgresPassword!.hashCode) +
    (postgresDb == null ? 0 : postgresDb!.hashCode) +
    (postgresInitdbArgs == null ? 0 : postgresInitdbArgs!.hashCode) +
    (postgresHostAuthMethod == null ? 0 : postgresHostAuthMethod!.hashCode) +
    (postgresConf == null ? 0 : postgresConf!.hashCode) +
    (destinationUuid == null ? 0 : destinationUuid!.hashCode) +
    (name == null ? 0 : name!.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (image == null ? 0 : image!.hashCode) +
    (isPublic == null ? 0 : isPublic!.hashCode) +
    (publicPort == null ? 0 : publicPort!.hashCode) +
    (publicPortTimeout == null ? 0 : publicPortTimeout!.hashCode) +
    (limitsMemory == null ? 0 : limitsMemory!.hashCode) +
    (limitsMemorySwap == null ? 0 : limitsMemorySwap!.hashCode) +
    (limitsMemorySwappiness == null ? 0 : limitsMemorySwappiness!.hashCode) +
    (limitsMemoryReservation == null ? 0 : limitsMemoryReservation!.hashCode) +
    (limitsCpus == null ? 0 : limitsCpus!.hashCode) +
    (limitsCpuset == null ? 0 : limitsCpuset!.hashCode) +
    (limitsCpuShares == null ? 0 : limitsCpuShares!.hashCode) +
    (instantDeploy == null ? 0 : instantDeploy!.hashCode) +
    (tags.hashCode);

  @override
  String toString() => 'CreateDatabasePostgresqlRequest[serverUuid=$serverUuid, projectUuid=$projectUuid, environmentName=$environmentName, environmentUuid=$environmentUuid, postgresUser=$postgresUser, postgresPassword=$postgresPassword, postgresDb=$postgresDb, postgresInitdbArgs=$postgresInitdbArgs, postgresHostAuthMethod=$postgresHostAuthMethod, postgresConf=$postgresConf, destinationUuid=$destinationUuid, name=$name, description=$description, image=$image, isPublic=$isPublic, publicPort=$publicPort, publicPortTimeout=$publicPortTimeout, limitsMemory=$limitsMemory, limitsMemorySwap=$limitsMemorySwap, limitsMemorySwappiness=$limitsMemorySwappiness, limitsMemoryReservation=$limitsMemoryReservation, limitsCpus=$limitsCpus, limitsCpuset=$limitsCpuset, limitsCpuShares=$limitsCpuShares, instantDeploy=$instantDeploy, tags=$tags]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'server_uuid'] = this.serverUuid;
      json[r'project_uuid'] = this.projectUuid;
    if (this.environmentName != null) {
      json[r'environment_name'] = this.environmentName;
    } else {
      json[r'environment_name'] = null;
    }
    if (this.environmentUuid != null) {
      json[r'environment_uuid'] = this.environmentUuid;
    } else {
      json[r'environment_uuid'] = null;
    }
    if (this.postgresUser != null) {
      json[r'postgres_user'] = this.postgresUser;
    } else {
      json[r'postgres_user'] = null;
    }
    if (this.postgresPassword != null) {
      json[r'postgres_password'] = this.postgresPassword;
    } else {
      json[r'postgres_password'] = null;
    }
    if (this.postgresDb != null) {
      json[r'postgres_db'] = this.postgresDb;
    } else {
      json[r'postgres_db'] = null;
    }
    if (this.postgresInitdbArgs != null) {
      json[r'postgres_initdb_args'] = this.postgresInitdbArgs;
    } else {
      json[r'postgres_initdb_args'] = null;
    }
    if (this.postgresHostAuthMethod != null) {
      json[r'postgres_host_auth_method'] = this.postgresHostAuthMethod;
    } else {
      json[r'postgres_host_auth_method'] = null;
    }
    if (this.postgresConf != null) {
      json[r'postgres_conf'] = this.postgresConf;
    } else {
      json[r'postgres_conf'] = null;
    }
    if (this.destinationUuid != null) {
      json[r'destination_uuid'] = this.destinationUuid;
    } else {
      json[r'destination_uuid'] = null;
    }
    if (this.name != null) {
      json[r'name'] = this.name;
    } else {
      json[r'name'] = null;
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
    if (this.isPublic != null) {
      json[r'is_public'] = this.isPublic;
    } else {
      json[r'is_public'] = null;
    }
    if (this.publicPort != null) {
      json[r'public_port'] = this.publicPort;
    } else {
      json[r'public_port'] = null;
    }
    if (this.publicPortTimeout != null) {
      json[r'public_port_timeout'] = this.publicPortTimeout;
    } else {
      json[r'public_port_timeout'] = null;
    }
    if (this.limitsMemory != null) {
      json[r'limits_memory'] = this.limitsMemory;
    } else {
      json[r'limits_memory'] = null;
    }
    if (this.limitsMemorySwap != null) {
      json[r'limits_memory_swap'] = this.limitsMemorySwap;
    } else {
      json[r'limits_memory_swap'] = null;
    }
    if (this.limitsMemorySwappiness != null) {
      json[r'limits_memory_swappiness'] = this.limitsMemorySwappiness;
    } else {
      json[r'limits_memory_swappiness'] = null;
    }
    if (this.limitsMemoryReservation != null) {
      json[r'limits_memory_reservation'] = this.limitsMemoryReservation;
    } else {
      json[r'limits_memory_reservation'] = null;
    }
    if (this.limitsCpus != null) {
      json[r'limits_cpus'] = this.limitsCpus;
    } else {
      json[r'limits_cpus'] = null;
    }
    if (this.limitsCpuset != null) {
      json[r'limits_cpuset'] = this.limitsCpuset;
    } else {
      json[r'limits_cpuset'] = null;
    }
    if (this.limitsCpuShares != null) {
      json[r'limits_cpu_shares'] = this.limitsCpuShares;
    } else {
      json[r'limits_cpu_shares'] = null;
    }
    if (this.instantDeploy != null) {
      json[r'instant_deploy'] = this.instantDeploy;
    } else {
      json[r'instant_deploy'] = null;
    }
      json[r'tags'] = this.tags;
    return json;
  }

  /// Returns a new [CreateDatabasePostgresqlRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateDatabasePostgresqlRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CreateDatabasePostgresqlRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "CreateDatabasePostgresqlRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return CreateDatabasePostgresqlRequest(
        serverUuid: mapValueOfType<String>(json, r'server_uuid')!,
        projectUuid: mapValueOfType<String>(json, r'project_uuid')!,
        environmentName: mapValueOfType<String>(json, r'environment_name'),
        environmentUuid: mapValueOfType<String>(json, r'environment_uuid'),
        postgresUser: mapValueOfType<String>(json, r'postgres_user'),
        postgresPassword: mapValueOfType<String>(json, r'postgres_password'),
        postgresDb: mapValueOfType<String>(json, r'postgres_db'),
        postgresInitdbArgs: mapValueOfType<String>(json, r'postgres_initdb_args'),
        postgresHostAuthMethod: mapValueOfType<String>(json, r'postgres_host_auth_method'),
        postgresConf: mapValueOfType<String>(json, r'postgres_conf'),
        destinationUuid: mapValueOfType<String>(json, r'destination_uuid'),
        name: mapValueOfType<String>(json, r'name'),
        description: mapValueOfType<String>(json, r'description'),
        image: mapValueOfType<String>(json, r'image'),
        isPublic: mapValueOfType<bool>(json, r'is_public'),
        publicPort: mapValueOfType<int>(json, r'public_port'),
        publicPortTimeout: mapValueOfType<int>(json, r'public_port_timeout'),
        limitsMemory: mapValueOfType<String>(json, r'limits_memory'),
        limitsMemorySwap: mapValueOfType<String>(json, r'limits_memory_swap'),
        limitsMemorySwappiness: mapValueOfType<int>(json, r'limits_memory_swappiness'),
        limitsMemoryReservation: mapValueOfType<String>(json, r'limits_memory_reservation'),
        limitsCpus: mapValueOfType<String>(json, r'limits_cpus'),
        limitsCpuset: mapValueOfType<String>(json, r'limits_cpuset'),
        limitsCpuShares: mapValueOfType<int>(json, r'limits_cpu_shares'),
        instantDeploy: mapValueOfType<bool>(json, r'instant_deploy'),
        tags: json[r'tags'] is Iterable
            ? (json[r'tags'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<CreateDatabasePostgresqlRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateDatabasePostgresqlRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateDatabasePostgresqlRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateDatabasePostgresqlRequest> mapFromJson(dynamic json) {
    final map = <String, CreateDatabasePostgresqlRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateDatabasePostgresqlRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateDatabasePostgresqlRequest-objects as value to a dart map
  static Map<String, List<CreateDatabasePostgresqlRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateDatabasePostgresqlRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateDatabasePostgresqlRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'server_uuid',
    'project_uuid',
  };
}

