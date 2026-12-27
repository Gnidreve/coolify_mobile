/// The output of `docker logs --timestamps`, as the API answers it.
library;

import 'deployment_logs.dart' show formatLogTime;

enum LogLevel { error, warning, debug, info }

/// One line a container wrote.
class RuntimeLogLine {
  RuntimeLogLine(this.raw)
    : timestamp = DateTime.tryParse(_timestamp.firstMatch(raw)?.group(1) ?? ''),
      text = raw.replaceFirst(_timestamp, '');

  static final _timestamp = RegExp(
    r'^(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?Z) ',
  );

  /// With Docker's timestamp in nanoseconds, which tells lines apart.
  final String raw;
  final DateTime? timestamp;
  final String text;

  late final LogLevel level = logLevelOf(text);
  late final String time = formatLogTime(timestamp);
}

List<RuntimeLogLine> parseRuntimeLog(String? output) => [
  for (final line in (output ?? '').split('\n'))
    if (line.trim().isNotEmpty) RuntimeLogLine(line.trimRight()),
];

/// The lines of [next], the newest end of the log, that come after [known].
///
/// Null when they do not touch: more was written than [next] holds, or a
/// deployment replaced the container.
List<RuntimeLogLine>? newRuntimeLines(
  List<RuntimeLogLine> known,
  List<RuntimeLogLine> next,
) {
  if (known.isEmpty) return next;
  final last = known.last.raw;
  final at = next.lastIndexWhere((line) => line.raw == last);
  return at < 0 ? null : next.sublist(at + 1);
}

const _levelNames = {
  LogLevel.error: {
    'error', 'err', 'fatal', 'panic', 'critical', 'crit', 'alert', //
    'emerg', 'emergency',
  },
  LogLevel.warning: {'warn', 'warning', 'wrn'},
  LogLevel.debug: {'debug', 'dbg', 'trace', 'verbose'},
  LogLevel.info: {'info', 'inf', 'information', 'notice'},
};
final _levelField = RegExp(
  r'\b(?:level|lvl|severity|loglevel)"?\s*[=:]\s*"?([a-z]+)\b',
);
final _leadingLevel = RegExp(
  r'^(?:(?:\S*\d\S*|[\[(<][^\s\])>]*[\])>]:?)\s+){0,4}?'
  r'[\[(<]?(?:[\w-]+\.)?('
  '${_levelNames.values.expand((names) => names).join('|')}'
  r')[\])>:]?(?:\s|$)',
);
final _keywords = {
  LogLevel.error: RegExp(
    r'\b(error|err|failed|failure|exception|fatal|panic|critical)\b',
  ),
  LogLevel.warning: RegExp(r'\b(warn|warning|wrn|caution)\b'),
  LogLevel.debug: RegExp(r'\b(debug|dbg|trace|verbose)\b'),
};

/// As `getLogLevel` in Coolify's `runtime-logs.js`: the level a line states
/// comes before keywords in it, so `INFO … 0 error events` is no error.
LogLevel logLevelOf(String text) {
  final lower = text.toLowerCase();
  for (final pattern in [_levelField, _leadingLevel]) {
    final stated = pattern.firstMatch(lower)?.group(1);
    for (final MapEntry(:key, :value) in _levelNames.entries) {
      if (value.contains(stated)) return key;
    }
  }
  for (final MapEntry(:key, :value) in _keywords.entries) {
    if (value.hasMatch(lower)) return key;
  }
  return LogLevel.info;
}
