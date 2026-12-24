//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ScheduledTask {
  /// Returns a new [ScheduledTask] instance.
  ScheduledTask({
    this.id,
    this.uuid,
    this.enabled,
    this.name,
    this.command,
    this.frequency,
    this.container,
    this.timeout,
    this.useShell,
    this.consecutiveFailures,
    this.failingSince,
    this.disabledReason,
    this.createdAt,
    this.updatedAt,
  });

  /// The unique identifier of the scheduled task in the database.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? id;

  /// The unique identifier of the scheduled task.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? uuid;

  /// The flag to indicate if the scheduled task is enabled.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? enabled;

  /// The name of the scheduled task.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? name;

  /// The command to execute.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? command;

  /// The frequency of the scheduled task.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? frequency;

  /// The container where the command should be executed.
  String? container;

  /// The timeout of the scheduled task in seconds.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? timeout;

  /// Run the command with `sh -c` in the container. Set it to false for containers without a shell: the command is then split into arguments and run directly, without shell features such as variables, pipes, or redirects.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? useShell;

  /// The number of failed runs since the last successful run.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? consecutiveFailures;

  /// The date and time of the first failed run since the last successful run.
  DateTime? failingSince;

  /// Why Coolify disabled the task automatically. It is cleared when the task is enabled again.
  String? disabledReason;

  /// The date and time when the scheduled task was created.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? createdAt;

  /// The date and time when the scheduled task was last updated.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ScheduledTask &&
    other.id == id &&
    other.uuid == uuid &&
    other.enabled == enabled &&
    other.name == name &&
    other.command == command &&
    other.frequency == frequency &&
    other.container == container &&
    other.timeout == timeout &&
    other.useShell == useShell &&
    other.consecutiveFailures == consecutiveFailures &&
    other.failingSince == failingSince &&
    other.disabledReason == disabledReason &&
    other.createdAt == createdAt &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id == null ? 0 : id!.hashCode) +
    (uuid == null ? 0 : uuid!.hashCode) +
    (enabled == null ? 0 : enabled!.hashCode) +
    (name == null ? 0 : name!.hashCode) +
    (command == null ? 0 : command!.hashCode) +
    (frequency == null ? 0 : frequency!.hashCode) +
    (container == null ? 0 : container!.hashCode) +
    (timeout == null ? 0 : timeout!.hashCode) +
    (useShell == null ? 0 : useShell!.hashCode) +
    (consecutiveFailures == null ? 0 : consecutiveFailures!.hashCode) +
    (failingSince == null ? 0 : failingSince!.hashCode) +
    (disabledReason == null ? 0 : disabledReason!.hashCode) +
    (createdAt == null ? 0 : createdAt!.hashCode) +
    (updatedAt == null ? 0 : updatedAt!.hashCode);

  @override
  String toString() => 'ScheduledTask[id=$id, uuid=$uuid, enabled=$enabled, name=$name, command=$command, frequency=$frequency, container=$container, timeout=$timeout, useShell=$useShell, consecutiveFailures=$consecutiveFailures, failingSince=$failingSince, disabledReason=$disabledReason, createdAt=$createdAt, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.id != null) {
      json[r'id'] = this.id;
    } else {
      json[r'id'] = null;
    }
    if (this.uuid != null) {
      json[r'uuid'] = this.uuid;
    } else {
      json[r'uuid'] = null;
    }
    if (this.enabled != null) {
      json[r'enabled'] = this.enabled;
    } else {
      json[r'enabled'] = null;
    }
    if (this.name != null) {
      json[r'name'] = this.name;
    } else {
      json[r'name'] = null;
    }
    if (this.command != null) {
      json[r'command'] = this.command;
    } else {
      json[r'command'] = null;
    }
    if (this.frequency != null) {
      json[r'frequency'] = this.frequency;
    } else {
      json[r'frequency'] = null;
    }
    if (this.container != null) {
      json[r'container'] = this.container;
    } else {
      json[r'container'] = null;
    }
    if (this.timeout != null) {
      json[r'timeout'] = this.timeout;
    } else {
      json[r'timeout'] = null;
    }
    if (this.useShell != null) {
      json[r'use_shell'] = this.useShell;
    } else {
      json[r'use_shell'] = null;
    }
    if (this.consecutiveFailures != null) {
      json[r'consecutive_failures'] = this.consecutiveFailures;
    } else {
      json[r'consecutive_failures'] = null;
    }
    if (this.failingSince != null) {
      json[r'failing_since'] = this.failingSince!.toUtc().toIso8601String();
    } else {
      json[r'failing_since'] = null;
    }
    if (this.disabledReason != null) {
      json[r'disabled_reason'] = this.disabledReason;
    } else {
      json[r'disabled_reason'] = null;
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
    return json;
  }

  /// Returns a new [ScheduledTask] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ScheduledTask? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ScheduledTask[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ScheduledTask[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ScheduledTask(
        id: mapValueOfType<int>(json, r'id'),
        uuid: mapValueOfType<String>(json, r'uuid'),
        enabled: mapValueOfType<bool>(json, r'enabled'),
        name: mapValueOfType<String>(json, r'name'),
        command: mapValueOfType<String>(json, r'command'),
        frequency: mapValueOfType<String>(json, r'frequency'),
        container: mapValueOfType<String>(json, r'container'),
        timeout: mapValueOfType<int>(json, r'timeout'),
        useShell: mapValueOfType<bool>(json, r'use_shell'),
        consecutiveFailures: mapValueOfType<int>(json, r'consecutive_failures'),
        failingSince: mapDateTime(json, r'failing_since', r''),
        disabledReason: mapValueOfType<String>(json, r'disabled_reason'),
        createdAt: mapDateTime(json, r'created_at', r''),
        updatedAt: mapDateTime(json, r'updated_at', r''),
      );
    }
    return null;
  }

  static List<ScheduledTask> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ScheduledTask>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ScheduledTask.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ScheduledTask> mapFromJson(dynamic json) {
    final map = <String, ScheduledTask>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ScheduledTask.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ScheduledTask-objects as value to a dart map
  static Map<String, List<ScheduledTask>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ScheduledTask>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ScheduledTask.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

