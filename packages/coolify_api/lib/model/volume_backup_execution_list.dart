//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class VolumeBackupExecutionList {
  /// Returns a new [VolumeBackupExecutionList] instance.
  VolumeBackupExecutionList({
    required this.uuid,
    required this.storageUuid,
    required this.messageIncluded,
    this.executions = const [],
    required this.page,
    required this.perPage,
    required this.total,
  });

  /// Backup schedule UUID.
  String uuid;

  String storageUuid;

  bool messageIncluded;

  List<VolumeBackupExecutionListExecutionsInner> executions;

  int page;

  int perPage;

  int total;

  @override
  bool operator ==(Object other) => identical(this, other) || other is VolumeBackupExecutionList &&
    other.uuid == uuid &&
    other.storageUuid == storageUuid &&
    other.messageIncluded == messageIncluded &&
    _deepEquality.equals(other.executions, executions) &&
    other.page == page &&
    other.perPage == perPage &&
    other.total == total;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (uuid.hashCode) +
    (storageUuid.hashCode) +
    (messageIncluded.hashCode) +
    (executions.hashCode) +
    (page.hashCode) +
    (perPage.hashCode) +
    (total.hashCode);

  @override
  String toString() => 'VolumeBackupExecutionList[uuid=$uuid, storageUuid=$storageUuid, messageIncluded=$messageIncluded, executions=$executions, page=$page, perPage=$perPage, total=$total]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'uuid'] = this.uuid;
      json[r'storage_uuid'] = this.storageUuid;
      json[r'message_included'] = this.messageIncluded;
      json[r'executions'] = this.executions;
      json[r'page'] = this.page;
      json[r'per_page'] = this.perPage;
      json[r'total'] = this.total;
    return json;
  }

  /// Returns a new [VolumeBackupExecutionList] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static VolumeBackupExecutionList? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "VolumeBackupExecutionList[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "VolumeBackupExecutionList[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return VolumeBackupExecutionList(
        uuid: mapValueOfType<String>(json, r'uuid')!,
        storageUuid: mapValueOfType<String>(json, r'storage_uuid')!,
        messageIncluded: mapValueOfType<bool>(json, r'message_included')!,
        executions: VolumeBackupExecutionListExecutionsInner.listFromJson(json[r'executions']),
        page: mapValueOfType<int>(json, r'page')!,
        perPage: mapValueOfType<int>(json, r'per_page')!,
        total: mapValueOfType<int>(json, r'total')!,
      );
    }
    return null;
  }

  static List<VolumeBackupExecutionList> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <VolumeBackupExecutionList>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VolumeBackupExecutionList.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VolumeBackupExecutionList> mapFromJson(dynamic json) {
    final map = <String, VolumeBackupExecutionList>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = VolumeBackupExecutionList.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VolumeBackupExecutionList-objects as value to a dart map
  static Map<String, List<VolumeBackupExecutionList>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<VolumeBackupExecutionList>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VolumeBackupExecutionList.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'uuid',
    'storage_uuid',
    'message_included',
    'executions',
    'page',
    'per_page',
    'total',
  };
}

