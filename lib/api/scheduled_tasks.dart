import 'api_support.dart';

/// A scheduled task as the API answers it.
class CronTask {
  const CronTask(this.raw);

  final JsonMap raw;

  String get uuid => '${raw['uuid'] ?? ''}';
  String get name => '${raw['name'] ?? ''}';
  String get frequency => '${raw['frequency'] ?? ''}';
  String get container => '${raw['container'] ?? ''}';
  bool get isEnabled => raw['enabled'] == true;

  /// False when the token may not read it (`read:sensitive`).
  bool get hasCommand => raw.containsKey('command');

  /// Why Coolify turned it off by itself; empty when it did not.
  String get disabledReason =>
      isEnabled ? '' : '${raw['disabled_reason'] ?? ''}';
}

/// One run of a [CronTask].
class CronExecution {
  const CronExecution(this.raw);

  final JsonMap raw;

  String get uuid => '${raw['uuid'] ?? ''}';
  String get status => '${raw['status'] ?? ''}';
  bool get isRunning => status == 'running';
  String get startedAt => '${raw['started_at'] ?? raw['created_at'] ?? ''}';

  /// Null when the token may not read it (`read:sensitive`).
  String? get output =>
      raw.containsKey('message') ? '${raw['message'] ?? ''}' : null;

  double? get seconds => double.tryParse('${raw['duration']}');
}
