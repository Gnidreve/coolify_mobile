import 'dart:convert';

/// One displayed line of a deployment log.
class DeploymentLogLine {
  const DeploymentLogLine({
    required this.text,
    this.timestamp,
    this.stderr = false,
    this.hidden = false,
    this.command = false,
    this.type = 'stdout',
  });

  final String text;
  final DateTime? timestamp;
  final bool stderr;

  /// A debug line: Coolify shows it only with debug logs turned on.
  final bool hidden;

  /// The command a following output belongs to, shown as `[CMD]: …`.
  final bool command;

  /// `stdout`, `stderr`, `warning` or `info`, as Coolify stores it.
  final String type;
}

/// The parsed log of a deployment.
class DeploymentLog {
  const DeploymentLog(this.lines, {this.hiddenCount = 0});

  final List<DeploymentLogLine> lines;

  /// Debug lines left out because they were not asked for.
  final int hiddenCount;
}

/// Turns the `logs` field of a deployment into lines, as Coolify's
/// `decode_remote_command_output()` does before the logs page shows them.
///
/// The field is a JSON array of entries with `command`, `output`, `type`,
/// `timestamp`, `hidden`, `batch` and `order`. Entries are sorted by
/// `order`; debug entries (`hidden`) are left out unless [includeHidden].
/// The first entry of each command and batch is preceded by the command,
/// and each output is split into its lines. A log that is not such an array
/// is shown as plain text.
DeploymentLog parseDeploymentLogs(String? raw, {bool includeHidden = false}) {
  if (raw == null || raw.trim().isEmpty) return const DeploymentLog([]);

  Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } on FormatException {
    decoded = null;
  }
  if (decoded is! List) {
    return DeploymentLog([
      for (final line in const LineSplitter().convert(raw))
        DeploymentLogLine(text: line),
    ]);
  }

  final entries = [
    for (final (index, entry) in decoded.indexed)
      if (entry is Map) (index: index, entry: entry),
  ];
  // Stable: entries without an order keep their place among equals.
  entries.sort((a, b) {
    final byOrder = _order(a.entry).compareTo(_order(b.entry));
    return byOrder != 0 ? byOrder : a.index.compareTo(b.index);
  });

  final lines = <DeploymentLogLine>[];
  final seenCommands = <String>{};
  var hiddenCount = 0;

  for (final (index: _, :entry) in entries) {
    final hidden = entry['hidden'] == true;
    if (hidden && !includeHidden) {
      hiddenCount++;
      continue;
    }
    final type = entry['type'] is String ? entry['type'] as String : 'stdout';
    final stderr = type == 'stderr';
    final timestamp = DateTime.tryParse('${entry['timestamp'] ?? ''}');
    final command = entry['command'];

    if (command is String && command.isNotEmpty) {
      final key = '${entry['batch']}\u0000$command';
      if (seenCommands.add(key)) {
        lines.add(
          DeploymentLogLine(
            text: command,
            timestamp: timestamp,
            stderr: stderr,
            hidden: hidden,
            command: true,
            type: type,
          ),
        );
      }
    }

    final output = entry['output'] is String ? entry['output'] as String : '';
    for (final line in output.split('\n')) {
      lines.add(
        DeploymentLogLine(
          // Trimmed, as the web UI shows each line.
          text: line.trim(),
          timestamp: timestamp,
          stderr: stderr,
          hidden: hidden,
          type: type,
        ),
      );
    }
  }

  return DeploymentLog(lines, hiddenCount: hiddenCount);
}

num _order(Map entry) {
  final order = entry['order'];
  return order is num ? order : double.infinity;
}

/// `HH:mm:ss` in local time, the time column of the log.
String formatLogTime(DateTime? timestamp) {
  if (timestamp == null) return '';
  final local = timestamp.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
}

/// The lines as text to copy, as Coolify's export: time, then the line.
String deploymentLogText(List<DeploymentLogLine> lines) => lines
    .map((line) {
      final time = formatLogTime(line.timestamp);
      final text = line.command ? '[CMD]: ${line.text}' : line.text;
      return time.isEmpty ? text : '$time $text';
    })
    .join('\n');
