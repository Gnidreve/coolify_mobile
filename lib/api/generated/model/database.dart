//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Database {
  /// Returns a new [Database] instance.
  Database({
    this.uuid,
    this.name,
    this.description,
    this.databaseType,
    this.image,
    this.status,
    this.serverStatus,
    this.environmentId,
    this.environment,
    this.destinationId,
    this.destinationType,
    this.destination,
    this.isPublic,
    this.publicPort,
    this.publicPortTimeout,
    this.portsMappings,
    this.enableSsl,
    this.sslMode,
    this.internalDbUrl,
    this.externalDbUrl,
    this.initScripts = const [],
    this.customDockerRunOptions,
    this.isLogDrainEnabled,
    this.isIncludeTimestamps,
    this.includeCoolifyDefaultVariables,
    this.redactAllEnvValuesInLogs,
    this.healthCheckEnabled,
    this.healthCheckInterval,
    this.healthCheckTimeout,
    this.healthCheckRetries,
    this.healthCheckStartPeriod,
    this.limitsMemory,
    this.limitsMemorySwap,
    this.limitsMemorySwappiness,
    this.limitsMemoryReservation,
    this.limitsCpus,
    this.limitsCpuset,
    this.limitsCpuShares,
    this.configHash,
    this.restartCount,
    this.lastRestartAt,
    this.lastRestartType,
    this.lastOnlineAt,
    this.startedAt,
    this.backupConfigs,
    this.postgresUser,
    this.postgresPassword,
    this.postgresDb,
    this.postgresInitdbArgs,
    this.postgresHostAuthMethod,
    this.postgresConf,
    this.redisPassword,
    this.redisConf,
    this.mongoInitdbRootUsername,
    this.mongoInitdbRootPassword,
    this.mongoInitdbDatabase,
    this.mongoConf,
    this.mysqlUser,
    this.mysqlPassword,
    this.mysqlRootPassword,
    this.mysqlDatabase,
    this.mysqlConf,
    this.mariadbUser,
    this.mariadbPassword,
    this.mariadbRootPassword,
    this.mariadbDatabase,
    this.mariadbConf,
    this.keydbPassword,
    this.keydbConf,
    this.dragonflyPassword,
    this.clickhouseAdminUser,
    this.clickhouseAdminPassword,
    this.clickhouseDb,
    this.sqliteDatabases,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? uuid;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? name;

  Object? description;

  DatabaseDatabaseTypeEnum? databaseType;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? image;

  /// Container status and health, for example running:healthy or exited:unhealthy.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? status;

  /// True when the server of the database is reachable and usable.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? serverStatus;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? environmentId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  Environment? environment;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? destinationId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? destinationType;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DatabaseDestination? destination;

  /// Not returned for SQLite.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isPublic;

  /// Not returned for SQLite.
  Object? publicPort;

  /// Proxy timeout of the public port in seconds. Not returned for SQLite.
  Object? publicPortTimeout;

  /// Comma-separated host:container port mappings. Not returned for SQLite.
  Object? portsMappings;

  /// Not returned for ClickHouse and SQLite.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? enableSsl;

  /// PostgreSQL, MongoDB and MySQL only.
  Object? sslMode;

  /// Connection URL inside the Docker network. Contains the password. Not returned for SQLite.
  Object? internalDbUrl;

  /// Public connection URL, when the database is public. Contains the password. Not returned for SQLite.
  Object? externalDbUrl;

  /// PostgreSQL only.
  List<DatabaseInitScriptsInner> initScripts;

  Object? customDockerRunOptions;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isLogDrainEnabled;

  /// Not returned for MariaDB.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isIncludeTimestamps;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? includeCoolifyDefaultVariables;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? redactAllEnvValuesInLogs;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? healthCheckEnabled;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? healthCheckInterval;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? healthCheckTimeout;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? healthCheckRetries;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? healthCheckStartPeriod;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? limitsMemory;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? limitsMemorySwap;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? limitsMemorySwappiness;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? limitsMemoryReservation;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? limitsCpus;

  Object? limitsCpuset;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? limitsCpuShares;

  /// Internal hash that Coolify uses to find configuration changes that need a restart. It changes only when the database starts, so do not use it to compare configurations.
  Object? configHash;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? restartCount;

  Object? lastRestartAt;

  Object? lastRestartType;

  Object? lastOnlineAt;

  Object? startedAt;

  /// Only returned by GET /databases. The scheduled backups of the database, as returned by GET /databases/{uuid}/backups.
  Object? backupConfigs;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? postgresUser;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? postgresPassword;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? postgresDb;

  Object? postgresInitdbArgs;

  Object? postgresHostAuthMethod;

  Object? postgresConf;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? redisPassword;

  Object? redisConf;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? mongoInitdbRootUsername;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? mongoInitdbRootPassword;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? mongoInitdbDatabase;

  Object? mongoConf;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? mysqlUser;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? mysqlPassword;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? mysqlRootPassword;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? mysqlDatabase;

  Object? mysqlConf;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? mariadbUser;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? mariadbPassword;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? mariadbRootPassword;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? mariadbDatabase;

  Object? mariadbConf;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? keydbPassword;

  Object? keydbConf;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? dragonflyPassword;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? clickhouseAdminUser;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? clickhouseAdminPassword;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? clickhouseDb;

  /// Comma-separated SQLite database file names.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? sqliteDatabases;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? createdAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? updatedAt;

  Object? deletedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Database &&
    other.uuid == uuid &&
    other.name == name &&
    other.description == description &&
    other.databaseType == databaseType &&
    other.image == image &&
    other.status == status &&
    other.serverStatus == serverStatus &&
    other.environmentId == environmentId &&
    other.environment == environment &&
    other.destinationId == destinationId &&
    other.destinationType == destinationType &&
    other.destination == destination &&
    other.isPublic == isPublic &&
    other.publicPort == publicPort &&
    other.publicPortTimeout == publicPortTimeout &&
    other.portsMappings == portsMappings &&
    other.enableSsl == enableSsl &&
    other.sslMode == sslMode &&
    other.internalDbUrl == internalDbUrl &&
    other.externalDbUrl == externalDbUrl &&
    _deepEquality.equals(other.initScripts, initScripts) &&
    other.customDockerRunOptions == customDockerRunOptions &&
    other.isLogDrainEnabled == isLogDrainEnabled &&
    other.isIncludeTimestamps == isIncludeTimestamps &&
    other.includeCoolifyDefaultVariables == includeCoolifyDefaultVariables &&
    other.redactAllEnvValuesInLogs == redactAllEnvValuesInLogs &&
    other.healthCheckEnabled == healthCheckEnabled &&
    other.healthCheckInterval == healthCheckInterval &&
    other.healthCheckTimeout == healthCheckTimeout &&
    other.healthCheckRetries == healthCheckRetries &&
    other.healthCheckStartPeriod == healthCheckStartPeriod &&
    other.limitsMemory == limitsMemory &&
    other.limitsMemorySwap == limitsMemorySwap &&
    other.limitsMemorySwappiness == limitsMemorySwappiness &&
    other.limitsMemoryReservation == limitsMemoryReservation &&
    other.limitsCpus == limitsCpus &&
    other.limitsCpuset == limitsCpuset &&
    other.limitsCpuShares == limitsCpuShares &&
    other.configHash == configHash &&
    other.restartCount == restartCount &&
    other.lastRestartAt == lastRestartAt &&
    other.lastRestartType == lastRestartType &&
    other.lastOnlineAt == lastOnlineAt &&
    other.startedAt == startedAt &&
    other.backupConfigs == backupConfigs &&
    other.postgresUser == postgresUser &&
    other.postgresPassword == postgresPassword &&
    other.postgresDb == postgresDb &&
    other.postgresInitdbArgs == postgresInitdbArgs &&
    other.postgresHostAuthMethod == postgresHostAuthMethod &&
    other.postgresConf == postgresConf &&
    other.redisPassword == redisPassword &&
    other.redisConf == redisConf &&
    other.mongoInitdbRootUsername == mongoInitdbRootUsername &&
    other.mongoInitdbRootPassword == mongoInitdbRootPassword &&
    other.mongoInitdbDatabase == mongoInitdbDatabase &&
    other.mongoConf == mongoConf &&
    other.mysqlUser == mysqlUser &&
    other.mysqlPassword == mysqlPassword &&
    other.mysqlRootPassword == mysqlRootPassword &&
    other.mysqlDatabase == mysqlDatabase &&
    other.mysqlConf == mysqlConf &&
    other.mariadbUser == mariadbUser &&
    other.mariadbPassword == mariadbPassword &&
    other.mariadbRootPassword == mariadbRootPassword &&
    other.mariadbDatabase == mariadbDatabase &&
    other.mariadbConf == mariadbConf &&
    other.keydbPassword == keydbPassword &&
    other.keydbConf == keydbConf &&
    other.dragonflyPassword == dragonflyPassword &&
    other.clickhouseAdminUser == clickhouseAdminUser &&
    other.clickhouseAdminPassword == clickhouseAdminPassword &&
    other.clickhouseDb == clickhouseDb &&
    other.sqliteDatabases == sqliteDatabases &&
    other.createdAt == createdAt &&
    other.updatedAt == updatedAt &&
    other.deletedAt == deletedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (uuid == null ? 0 : uuid!.hashCode) +
    (name == null ? 0 : name!.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (databaseType == null ? 0 : databaseType!.hashCode) +
    (image == null ? 0 : image!.hashCode) +
    (status == null ? 0 : status!.hashCode) +
    (serverStatus == null ? 0 : serverStatus!.hashCode) +
    (environmentId == null ? 0 : environmentId!.hashCode) +
    (environment == null ? 0 : environment!.hashCode) +
    (destinationId == null ? 0 : destinationId!.hashCode) +
    (destinationType == null ? 0 : destinationType!.hashCode) +
    (destination == null ? 0 : destination!.hashCode) +
    (isPublic == null ? 0 : isPublic!.hashCode) +
    (publicPort == null ? 0 : publicPort!.hashCode) +
    (publicPortTimeout == null ? 0 : publicPortTimeout!.hashCode) +
    (portsMappings == null ? 0 : portsMappings!.hashCode) +
    (enableSsl == null ? 0 : enableSsl!.hashCode) +
    (sslMode == null ? 0 : sslMode!.hashCode) +
    (internalDbUrl == null ? 0 : internalDbUrl!.hashCode) +
    (externalDbUrl == null ? 0 : externalDbUrl!.hashCode) +
    (initScripts.hashCode) +
    (customDockerRunOptions == null ? 0 : customDockerRunOptions!.hashCode) +
    (isLogDrainEnabled == null ? 0 : isLogDrainEnabled!.hashCode) +
    (isIncludeTimestamps == null ? 0 : isIncludeTimestamps!.hashCode) +
    (includeCoolifyDefaultVariables == null ? 0 : includeCoolifyDefaultVariables!.hashCode) +
    (redactAllEnvValuesInLogs == null ? 0 : redactAllEnvValuesInLogs!.hashCode) +
    (healthCheckEnabled == null ? 0 : healthCheckEnabled!.hashCode) +
    (healthCheckInterval == null ? 0 : healthCheckInterval!.hashCode) +
    (healthCheckTimeout == null ? 0 : healthCheckTimeout!.hashCode) +
    (healthCheckRetries == null ? 0 : healthCheckRetries!.hashCode) +
    (healthCheckStartPeriod == null ? 0 : healthCheckStartPeriod!.hashCode) +
    (limitsMemory == null ? 0 : limitsMemory!.hashCode) +
    (limitsMemorySwap == null ? 0 : limitsMemorySwap!.hashCode) +
    (limitsMemorySwappiness == null ? 0 : limitsMemorySwappiness!.hashCode) +
    (limitsMemoryReservation == null ? 0 : limitsMemoryReservation!.hashCode) +
    (limitsCpus == null ? 0 : limitsCpus!.hashCode) +
    (limitsCpuset == null ? 0 : limitsCpuset!.hashCode) +
    (limitsCpuShares == null ? 0 : limitsCpuShares!.hashCode) +
    (configHash == null ? 0 : configHash!.hashCode) +
    (restartCount == null ? 0 : restartCount!.hashCode) +
    (lastRestartAt == null ? 0 : lastRestartAt!.hashCode) +
    (lastRestartType == null ? 0 : lastRestartType!.hashCode) +
    (lastOnlineAt == null ? 0 : lastOnlineAt!.hashCode) +
    (startedAt == null ? 0 : startedAt!.hashCode) +
    (backupConfigs == null ? 0 : backupConfigs!.hashCode) +
    (postgresUser == null ? 0 : postgresUser!.hashCode) +
    (postgresPassword == null ? 0 : postgresPassword!.hashCode) +
    (postgresDb == null ? 0 : postgresDb!.hashCode) +
    (postgresInitdbArgs == null ? 0 : postgresInitdbArgs!.hashCode) +
    (postgresHostAuthMethod == null ? 0 : postgresHostAuthMethod!.hashCode) +
    (postgresConf == null ? 0 : postgresConf!.hashCode) +
    (redisPassword == null ? 0 : redisPassword!.hashCode) +
    (redisConf == null ? 0 : redisConf!.hashCode) +
    (mongoInitdbRootUsername == null ? 0 : mongoInitdbRootUsername!.hashCode) +
    (mongoInitdbRootPassword == null ? 0 : mongoInitdbRootPassword!.hashCode) +
    (mongoInitdbDatabase == null ? 0 : mongoInitdbDatabase!.hashCode) +
    (mongoConf == null ? 0 : mongoConf!.hashCode) +
    (mysqlUser == null ? 0 : mysqlUser!.hashCode) +
    (mysqlPassword == null ? 0 : mysqlPassword!.hashCode) +
    (mysqlRootPassword == null ? 0 : mysqlRootPassword!.hashCode) +
    (mysqlDatabase == null ? 0 : mysqlDatabase!.hashCode) +
    (mysqlConf == null ? 0 : mysqlConf!.hashCode) +
    (mariadbUser == null ? 0 : mariadbUser!.hashCode) +
    (mariadbPassword == null ? 0 : mariadbPassword!.hashCode) +
    (mariadbRootPassword == null ? 0 : mariadbRootPassword!.hashCode) +
    (mariadbDatabase == null ? 0 : mariadbDatabase!.hashCode) +
    (mariadbConf == null ? 0 : mariadbConf!.hashCode) +
    (keydbPassword == null ? 0 : keydbPassword!.hashCode) +
    (keydbConf == null ? 0 : keydbConf!.hashCode) +
    (dragonflyPassword == null ? 0 : dragonflyPassword!.hashCode) +
    (clickhouseAdminUser == null ? 0 : clickhouseAdminUser!.hashCode) +
    (clickhouseAdminPassword == null ? 0 : clickhouseAdminPassword!.hashCode) +
    (clickhouseDb == null ? 0 : clickhouseDb!.hashCode) +
    (sqliteDatabases == null ? 0 : sqliteDatabases!.hashCode) +
    (createdAt == null ? 0 : createdAt!.hashCode) +
    (updatedAt == null ? 0 : updatedAt!.hashCode) +
    (deletedAt == null ? 0 : deletedAt!.hashCode);

  @override
  String toString() => 'Database[uuid=$uuid, name=$name, description=$description, databaseType=$databaseType, image=$image, status=$status, serverStatus=$serverStatus, environmentId=$environmentId, environment=$environment, destinationId=$destinationId, destinationType=$destinationType, destination=$destination, isPublic=$isPublic, publicPort=$publicPort, publicPortTimeout=$publicPortTimeout, portsMappings=$portsMappings, enableSsl=$enableSsl, sslMode=$sslMode, internalDbUrl=$internalDbUrl, externalDbUrl=$externalDbUrl, initScripts=$initScripts, customDockerRunOptions=$customDockerRunOptions, isLogDrainEnabled=$isLogDrainEnabled, isIncludeTimestamps=$isIncludeTimestamps, includeCoolifyDefaultVariables=$includeCoolifyDefaultVariables, redactAllEnvValuesInLogs=$redactAllEnvValuesInLogs, healthCheckEnabled=$healthCheckEnabled, healthCheckInterval=$healthCheckInterval, healthCheckTimeout=$healthCheckTimeout, healthCheckRetries=$healthCheckRetries, healthCheckStartPeriod=$healthCheckStartPeriod, limitsMemory=$limitsMemory, limitsMemorySwap=$limitsMemorySwap, limitsMemorySwappiness=$limitsMemorySwappiness, limitsMemoryReservation=$limitsMemoryReservation, limitsCpus=$limitsCpus, limitsCpuset=$limitsCpuset, limitsCpuShares=$limitsCpuShares, configHash=$configHash, restartCount=$restartCount, lastRestartAt=$lastRestartAt, lastRestartType=$lastRestartType, lastOnlineAt=$lastOnlineAt, startedAt=$startedAt, backupConfigs=$backupConfigs, postgresUser=$postgresUser, postgresPassword=$postgresPassword, postgresDb=$postgresDb, postgresInitdbArgs=$postgresInitdbArgs, postgresHostAuthMethod=$postgresHostAuthMethod, postgresConf=$postgresConf, redisPassword=$redisPassword, redisConf=$redisConf, mongoInitdbRootUsername=$mongoInitdbRootUsername, mongoInitdbRootPassword=$mongoInitdbRootPassword, mongoInitdbDatabase=$mongoInitdbDatabase, mongoConf=$mongoConf, mysqlUser=$mysqlUser, mysqlPassword=$mysqlPassword, mysqlRootPassword=$mysqlRootPassword, mysqlDatabase=$mysqlDatabase, mysqlConf=$mysqlConf, mariadbUser=$mariadbUser, mariadbPassword=$mariadbPassword, mariadbRootPassword=$mariadbRootPassword, mariadbDatabase=$mariadbDatabase, mariadbConf=$mariadbConf, keydbPassword=$keydbPassword, keydbConf=$keydbConf, dragonflyPassword=$dragonflyPassword, clickhouseAdminUser=$clickhouseAdminUser, clickhouseAdminPassword=$clickhouseAdminPassword, clickhouseDb=$clickhouseDb, sqliteDatabases=$sqliteDatabases, createdAt=$createdAt, updatedAt=$updatedAt, deletedAt=$deletedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.uuid != null) {
      json[r'uuid'] = this.uuid;
    } else {
      json[r'uuid'] = null;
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
    if (this.databaseType != null) {
      json[r'database_type'] = this.databaseType;
    } else {
      json[r'database_type'] = null;
    }
    if (this.image != null) {
      json[r'image'] = this.image;
    } else {
      json[r'image'] = null;
    }
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
    }
    if (this.serverStatus != null) {
      json[r'server_status'] = this.serverStatus;
    } else {
      json[r'server_status'] = null;
    }
    if (this.environmentId != null) {
      json[r'environment_id'] = this.environmentId;
    } else {
      json[r'environment_id'] = null;
    }
    if (this.environment != null) {
      json[r'environment'] = this.environment;
    } else {
      json[r'environment'] = null;
    }
    if (this.destinationId != null) {
      json[r'destination_id'] = this.destinationId;
    } else {
      json[r'destination_id'] = null;
    }
    if (this.destinationType != null) {
      json[r'destination_type'] = this.destinationType;
    } else {
      json[r'destination_type'] = null;
    }
    if (this.destination != null) {
      json[r'destination'] = this.destination;
    } else {
      json[r'destination'] = null;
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
    if (this.portsMappings != null) {
      json[r'ports_mappings'] = this.portsMappings;
    } else {
      json[r'ports_mappings'] = null;
    }
    if (this.enableSsl != null) {
      json[r'enable_ssl'] = this.enableSsl;
    } else {
      json[r'enable_ssl'] = null;
    }
    if (this.sslMode != null) {
      json[r'ssl_mode'] = this.sslMode;
    } else {
      json[r'ssl_mode'] = null;
    }
    if (this.internalDbUrl != null) {
      json[r'internal_db_url'] = this.internalDbUrl;
    } else {
      json[r'internal_db_url'] = null;
    }
    if (this.externalDbUrl != null) {
      json[r'external_db_url'] = this.externalDbUrl;
    } else {
      json[r'external_db_url'] = null;
    }
      json[r'init_scripts'] = this.initScripts;
    if (this.customDockerRunOptions != null) {
      json[r'custom_docker_run_options'] = this.customDockerRunOptions;
    } else {
      json[r'custom_docker_run_options'] = null;
    }
    if (this.isLogDrainEnabled != null) {
      json[r'is_log_drain_enabled'] = this.isLogDrainEnabled;
    } else {
      json[r'is_log_drain_enabled'] = null;
    }
    if (this.isIncludeTimestamps != null) {
      json[r'is_include_timestamps'] = this.isIncludeTimestamps;
    } else {
      json[r'is_include_timestamps'] = null;
    }
    if (this.includeCoolifyDefaultVariables != null) {
      json[r'include_coolify_default_variables'] = this.includeCoolifyDefaultVariables;
    } else {
      json[r'include_coolify_default_variables'] = null;
    }
    if (this.redactAllEnvValuesInLogs != null) {
      json[r'redact_all_env_values_in_logs'] = this.redactAllEnvValuesInLogs;
    } else {
      json[r'redact_all_env_values_in_logs'] = null;
    }
    if (this.healthCheckEnabled != null) {
      json[r'health_check_enabled'] = this.healthCheckEnabled;
    } else {
      json[r'health_check_enabled'] = null;
    }
    if (this.healthCheckInterval != null) {
      json[r'health_check_interval'] = this.healthCheckInterval;
    } else {
      json[r'health_check_interval'] = null;
    }
    if (this.healthCheckTimeout != null) {
      json[r'health_check_timeout'] = this.healthCheckTimeout;
    } else {
      json[r'health_check_timeout'] = null;
    }
    if (this.healthCheckRetries != null) {
      json[r'health_check_retries'] = this.healthCheckRetries;
    } else {
      json[r'health_check_retries'] = null;
    }
    if (this.healthCheckStartPeriod != null) {
      json[r'health_check_start_period'] = this.healthCheckStartPeriod;
    } else {
      json[r'health_check_start_period'] = null;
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
    if (this.configHash != null) {
      json[r'config_hash'] = this.configHash;
    } else {
      json[r'config_hash'] = null;
    }
    if (this.restartCount != null) {
      json[r'restart_count'] = this.restartCount;
    } else {
      json[r'restart_count'] = null;
    }
    if (this.lastRestartAt != null) {
      json[r'last_restart_at'] = this.lastRestartAt;
    } else {
      json[r'last_restart_at'] = null;
    }
    if (this.lastRestartType != null) {
      json[r'last_restart_type'] = this.lastRestartType;
    } else {
      json[r'last_restart_type'] = null;
    }
    if (this.lastOnlineAt != null) {
      json[r'last_online_at'] = this.lastOnlineAt;
    } else {
      json[r'last_online_at'] = null;
    }
    if (this.startedAt != null) {
      json[r'started_at'] = this.startedAt;
    } else {
      json[r'started_at'] = null;
    }
    if (this.backupConfigs != null) {
      json[r'backup_configs'] = this.backupConfigs;
    } else {
      json[r'backup_configs'] = null;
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
    if (this.redisPassword != null) {
      json[r'redis_password'] = this.redisPassword;
    } else {
      json[r'redis_password'] = null;
    }
    if (this.redisConf != null) {
      json[r'redis_conf'] = this.redisConf;
    } else {
      json[r'redis_conf'] = null;
    }
    if (this.mongoInitdbRootUsername != null) {
      json[r'mongo_initdb_root_username'] = this.mongoInitdbRootUsername;
    } else {
      json[r'mongo_initdb_root_username'] = null;
    }
    if (this.mongoInitdbRootPassword != null) {
      json[r'mongo_initdb_root_password'] = this.mongoInitdbRootPassword;
    } else {
      json[r'mongo_initdb_root_password'] = null;
    }
    if (this.mongoInitdbDatabase != null) {
      json[r'mongo_initdb_database'] = this.mongoInitdbDatabase;
    } else {
      json[r'mongo_initdb_database'] = null;
    }
    if (this.mongoConf != null) {
      json[r'mongo_conf'] = this.mongoConf;
    } else {
      json[r'mongo_conf'] = null;
    }
    if (this.mysqlUser != null) {
      json[r'mysql_user'] = this.mysqlUser;
    } else {
      json[r'mysql_user'] = null;
    }
    if (this.mysqlPassword != null) {
      json[r'mysql_password'] = this.mysqlPassword;
    } else {
      json[r'mysql_password'] = null;
    }
    if (this.mysqlRootPassword != null) {
      json[r'mysql_root_password'] = this.mysqlRootPassword;
    } else {
      json[r'mysql_root_password'] = null;
    }
    if (this.mysqlDatabase != null) {
      json[r'mysql_database'] = this.mysqlDatabase;
    } else {
      json[r'mysql_database'] = null;
    }
    if (this.mysqlConf != null) {
      json[r'mysql_conf'] = this.mysqlConf;
    } else {
      json[r'mysql_conf'] = null;
    }
    if (this.mariadbUser != null) {
      json[r'mariadb_user'] = this.mariadbUser;
    } else {
      json[r'mariadb_user'] = null;
    }
    if (this.mariadbPassword != null) {
      json[r'mariadb_password'] = this.mariadbPassword;
    } else {
      json[r'mariadb_password'] = null;
    }
    if (this.mariadbRootPassword != null) {
      json[r'mariadb_root_password'] = this.mariadbRootPassword;
    } else {
      json[r'mariadb_root_password'] = null;
    }
    if (this.mariadbDatabase != null) {
      json[r'mariadb_database'] = this.mariadbDatabase;
    } else {
      json[r'mariadb_database'] = null;
    }
    if (this.mariadbConf != null) {
      json[r'mariadb_conf'] = this.mariadbConf;
    } else {
      json[r'mariadb_conf'] = null;
    }
    if (this.keydbPassword != null) {
      json[r'keydb_password'] = this.keydbPassword;
    } else {
      json[r'keydb_password'] = null;
    }
    if (this.keydbConf != null) {
      json[r'keydb_conf'] = this.keydbConf;
    } else {
      json[r'keydb_conf'] = null;
    }
    if (this.dragonflyPassword != null) {
      json[r'dragonfly_password'] = this.dragonflyPassword;
    } else {
      json[r'dragonfly_password'] = null;
    }
    if (this.clickhouseAdminUser != null) {
      json[r'clickhouse_admin_user'] = this.clickhouseAdminUser;
    } else {
      json[r'clickhouse_admin_user'] = null;
    }
    if (this.clickhouseAdminPassword != null) {
      json[r'clickhouse_admin_password'] = this.clickhouseAdminPassword;
    } else {
      json[r'clickhouse_admin_password'] = null;
    }
    if (this.clickhouseDb != null) {
      json[r'clickhouse_db'] = this.clickhouseDb;
    } else {
      json[r'clickhouse_db'] = null;
    }
    if (this.sqliteDatabases != null) {
      json[r'sqlite_databases'] = this.sqliteDatabases;
    } else {
      json[r'sqlite_databases'] = null;
    }
    if (this.createdAt != null) {
      json[r'created_at'] = this.createdAt!.toUtc().toIso8601String();
    } else {
      json[r'created_at'] = null;
    }
    if (this.updatedAt != null) {
      json[r'updated_at'] = this.updatedAt!.toUtc().toIso8601String();
    } else {
      json[r'updated_at'] = null;
    }
    if (this.deletedAt != null) {
      json[r'deleted_at'] = this.deletedAt;
    } else {
      json[r'deleted_at'] = null;
    }
    return json;
  }

  /// Returns a new [Database] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Database? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Database[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Database[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Database(
        uuid: mapValueOfType<String>(json, r'uuid'),
        name: mapValueOfType<String>(json, r'name'),
        description: mapValueOfType<Object>(json, r'description'),
        databaseType: DatabaseDatabaseTypeEnum.fromJson(json[r'database_type']),
        image: mapValueOfType<String>(json, r'image'),
        status: mapValueOfType<String>(json, r'status'),
        serverStatus: mapValueOfType<bool>(json, r'server_status'),
        environmentId: mapValueOfType<int>(json, r'environment_id'),
        environment: Environment.fromJson(json[r'environment']),
        destinationId: mapValueOfType<int>(json, r'destination_id'),
        destinationType: mapValueOfType<String>(json, r'destination_type'),
        destination: DatabaseDestination.fromJson(json[r'destination']),
        isPublic: mapValueOfType<bool>(json, r'is_public'),
        publicPort: mapValueOfType<Object>(json, r'public_port'),
        publicPortTimeout: mapValueOfType<Object>(json, r'public_port_timeout'),
        portsMappings: mapValueOfType<Object>(json, r'ports_mappings'),
        enableSsl: mapValueOfType<bool>(json, r'enable_ssl'),
        sslMode: mapValueOfType<Object>(json, r'ssl_mode'),
        internalDbUrl: mapValueOfType<Object>(json, r'internal_db_url'),
        externalDbUrl: mapValueOfType<Object>(json, r'external_db_url'),
        initScripts: DatabaseInitScriptsInner.listFromJson(json[r'init_scripts']),
        customDockerRunOptions: mapValueOfType<Object>(json, r'custom_docker_run_options'),
        isLogDrainEnabled: mapValueOfType<bool>(json, r'is_log_drain_enabled'),
        isIncludeTimestamps: mapValueOfType<bool>(json, r'is_include_timestamps'),
        includeCoolifyDefaultVariables: mapValueOfType<bool>(json, r'include_coolify_default_variables'),
        redactAllEnvValuesInLogs: mapValueOfType<bool>(json, r'redact_all_env_values_in_logs'),
        healthCheckEnabled: mapValueOfType<bool>(json, r'health_check_enabled'),
        healthCheckInterval: mapValueOfType<int>(json, r'health_check_interval'),
        healthCheckTimeout: mapValueOfType<int>(json, r'health_check_timeout'),
        healthCheckRetries: mapValueOfType<int>(json, r'health_check_retries'),
        healthCheckStartPeriod: mapValueOfType<int>(json, r'health_check_start_period'),
        limitsMemory: mapValueOfType<String>(json, r'limits_memory'),
        limitsMemorySwap: mapValueOfType<String>(json, r'limits_memory_swap'),
        limitsMemorySwappiness: mapValueOfType<int>(json, r'limits_memory_swappiness'),
        limitsMemoryReservation: mapValueOfType<String>(json, r'limits_memory_reservation'),
        limitsCpus: mapValueOfType<String>(json, r'limits_cpus'),
        limitsCpuset: mapValueOfType<Object>(json, r'limits_cpuset'),
        limitsCpuShares: mapValueOfType<int>(json, r'limits_cpu_shares'),
        configHash: mapValueOfType<Object>(json, r'config_hash'),
        restartCount: mapValueOfType<int>(json, r'restart_count'),
        lastRestartAt: mapValueOfType<Object>(json, r'last_restart_at'),
        lastRestartType: mapValueOfType<Object>(json, r'last_restart_type'),
        lastOnlineAt: mapValueOfType<Object>(json, r'last_online_at'),
        startedAt: mapValueOfType<Object>(json, r'started_at'),
        backupConfigs: mapValueOfType<Object>(json, r'backup_configs'),
        postgresUser: mapValueOfType<String>(json, r'postgres_user'),
        postgresPassword: mapValueOfType<String>(json, r'postgres_password'),
        postgresDb: mapValueOfType<String>(json, r'postgres_db'),
        postgresInitdbArgs: mapValueOfType<Object>(json, r'postgres_initdb_args'),
        postgresHostAuthMethod: mapValueOfType<Object>(json, r'postgres_host_auth_method'),
        postgresConf: mapValueOfType<Object>(json, r'postgres_conf'),
        redisPassword: mapValueOfType<String>(json, r'redis_password'),
        redisConf: mapValueOfType<Object>(json, r'redis_conf'),
        mongoInitdbRootUsername: mapValueOfType<String>(json, r'mongo_initdb_root_username'),
        mongoInitdbRootPassword: mapValueOfType<String>(json, r'mongo_initdb_root_password'),
        mongoInitdbDatabase: mapValueOfType<String>(json, r'mongo_initdb_database'),
        mongoConf: mapValueOfType<Object>(json, r'mongo_conf'),
        mysqlUser: mapValueOfType<String>(json, r'mysql_user'),
        mysqlPassword: mapValueOfType<String>(json, r'mysql_password'),
        mysqlRootPassword: mapValueOfType<String>(json, r'mysql_root_password'),
        mysqlDatabase: mapValueOfType<String>(json, r'mysql_database'),
        mysqlConf: mapValueOfType<Object>(json, r'mysql_conf'),
        mariadbUser: mapValueOfType<String>(json, r'mariadb_user'),
        mariadbPassword: mapValueOfType<String>(json, r'mariadb_password'),
        mariadbRootPassword: mapValueOfType<String>(json, r'mariadb_root_password'),
        mariadbDatabase: mapValueOfType<String>(json, r'mariadb_database'),
        mariadbConf: mapValueOfType<Object>(json, r'mariadb_conf'),
        keydbPassword: mapValueOfType<String>(json, r'keydb_password'),
        keydbConf: mapValueOfType<Object>(json, r'keydb_conf'),
        dragonflyPassword: mapValueOfType<String>(json, r'dragonfly_password'),
        clickhouseAdminUser: mapValueOfType<String>(json, r'clickhouse_admin_user'),
        clickhouseAdminPassword: mapValueOfType<String>(json, r'clickhouse_admin_password'),
        clickhouseDb: mapValueOfType<String>(json, r'clickhouse_db'),
        sqliteDatabases: mapValueOfType<String>(json, r'sqlite_databases'),
        createdAt: mapDateTime(json, r'created_at', r''),
        updatedAt: mapDateTime(json, r'updated_at', r''),
        deletedAt: mapValueOfType<Object>(json, r'deleted_at'),
      );
    }
    return null;
  }

  static List<Database> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Database>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Database.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Database> mapFromJson(dynamic json) {
    final map = <String, Database>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Database.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Database-objects as value to a dart map
  static Map<String, List<Database>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Database>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Database.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class DatabaseDatabaseTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const DatabaseDatabaseTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const postgresql = DatabaseDatabaseTypeEnum._(r'standalone-postgresql');
  static const redis = DatabaseDatabaseTypeEnum._(r'standalone-redis');
  static const mongodb = DatabaseDatabaseTypeEnum._(r'standalone-mongodb');
  static const mysql = DatabaseDatabaseTypeEnum._(r'standalone-mysql');
  static const mariadb = DatabaseDatabaseTypeEnum._(r'standalone-mariadb');
  static const keydb = DatabaseDatabaseTypeEnum._(r'standalone-keydb');
  static const dragonfly = DatabaseDatabaseTypeEnum._(r'standalone-dragonfly');
  static const clickhouse = DatabaseDatabaseTypeEnum._(r'standalone-clickhouse');
  static const sqlite = DatabaseDatabaseTypeEnum._(r'standalone-sqlite');

  /// List of all possible values in this [enum][DatabaseDatabaseTypeEnum].
  static const values = <DatabaseDatabaseTypeEnum>[
    postgresql,
    redis,
    mongodb,
    mysql,
    mariadb,
    keydb,
    dragonfly,
    clickhouse,
    sqlite,
  ];

  static DatabaseDatabaseTypeEnum? fromJson(dynamic value) => DatabaseDatabaseTypeEnumTypeTransformer().decode(value);

  static List<DatabaseDatabaseTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DatabaseDatabaseTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DatabaseDatabaseTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DatabaseDatabaseTypeEnum] to String,
/// and [decode] dynamic data back to [DatabaseDatabaseTypeEnum].
class DatabaseDatabaseTypeEnumTypeTransformer {
  factory DatabaseDatabaseTypeEnumTypeTransformer() => _instance ??= const DatabaseDatabaseTypeEnumTypeTransformer._();

  const DatabaseDatabaseTypeEnumTypeTransformer._();

  String encode(DatabaseDatabaseTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DatabaseDatabaseTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DatabaseDatabaseTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'standalone-postgresql': return DatabaseDatabaseTypeEnum.postgresql;
        case r'standalone-redis': return DatabaseDatabaseTypeEnum.redis;
        case r'standalone-mongodb': return DatabaseDatabaseTypeEnum.mongodb;
        case r'standalone-mysql': return DatabaseDatabaseTypeEnum.mysql;
        case r'standalone-mariadb': return DatabaseDatabaseTypeEnum.mariadb;
        case r'standalone-keydb': return DatabaseDatabaseTypeEnum.keydb;
        case r'standalone-dragonfly': return DatabaseDatabaseTypeEnum.dragonfly;
        case r'standalone-clickhouse': return DatabaseDatabaseTypeEnum.clickhouse;
        case r'standalone-sqlite': return DatabaseDatabaseTypeEnum.sqlite;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DatabaseDatabaseTypeEnumTypeTransformer] instance.
  static DatabaseDatabaseTypeEnumTypeTransformer? _instance;
}


