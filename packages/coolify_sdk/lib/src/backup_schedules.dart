import 'api_support.dart';

/// A backup schedule of a database, with its runs.
class BackupSchedule {
  const BackupSchedule(this.raw);

  final JsonMap raw;

  String get uuid => '${raw['uuid'] ?? ''}';
  String get frequency => '${raw['frequency'] ?? ''}';
  bool get isEnabled => raw['enabled'] == true;
  bool get savesToS3 => raw['save_s3'] == true;

  /// Every storage the backups are uploaded to, the primary one first.
  List<String> get storageUuids => [
    if (raw['s3_storage_uuids'] case final List<dynamic> uuids)
      for (final uuid in uuids) '$uuid',
  ];

  /// Newest first.
  List<BackupExecution> get executions => [
    if (raw['executions'] case final List<dynamic> executions)
      for (final execution in executions)
        if (execution is Map) BackupExecution(JsonMap.from(execution)),
  ];

  /// [raw] for a form. The sizes are decimals such as "0.5000000".
  JsonMap get formValues => {
    ...raw,
    for (final key in const [
      'database_backup_retention_max_storage_locally',
      'database_backup_retention_max_storage_s3',
    ])
      key: _plainNumber(raw[key]),
  };

  static String _plainNumber(Object? value) {
    final text = '${value ?? ''}';
    if (!text.contains('.')) return text;
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }
}

/// One run of a [BackupSchedule] for one database.
class BackupExecution {
  const BackupExecution(this.raw);

  final JsonMap raw;

  String get uuid => '${raw['uuid'] ?? ''}';
  String get status => '${raw['status'] ?? ''}';
  bool get isRunning => status == 'running';
  String get database => '${raw['database_name'] ?? ''}';
  String get startedAt => '${raw['created_at'] ?? ''}';

  /// The path of the archive on the server.
  String get filename => '${raw['filename'] ?? ''}';

  int get size => int.tryParse('${raw['size']}') ?? 0;

  /// Null when there is none, and when the token may not read it
  /// (`read:sensitive`); the API does not tell which.
  String? get output => raw['message'] as String?;

  bool get isOnServer =>
      filename.isNotEmpty && raw['local_storage_deleted'] != true;

  /// Null when the schedule did not upload.
  bool? get isUploaded => raw['s3_uploaded'] as bool?;
  bool get isOnS3 => isUploaded == true && raw['s3_storage_deleted'] != true;

  Duration? get duration {
    final start = DateTime.tryParse(startedAt);
    final end = DateTime.tryParse('${raw['finished_at'] ?? ''}');
    return start == null || end == null ? null : end.difference(start);
  }
}
