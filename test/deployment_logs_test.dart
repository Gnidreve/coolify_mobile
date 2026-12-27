import 'package:coolify_mobile/pages/projects/deployment_log_sheet.dart';
import 'package:coolify_mobile/design/cool_log_view.dart';
import 'dart:convert';

import 'package:coolify_mobile/core/utils/deployment_logs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> entry(
    int order,
    String output, {
    String? command,
    String type = 'stdout',
    bool hidden = false,
    int batch = 1,
  }) => {
    'command': command,
    'output': output,
    'type': type,
    'timestamp': '2026-12-20T10:27:18.082658Z',
    'hidden': hidden,
    'batch': batch,
    'order': order,
  };

  // Shaped as the `logs` field of `GET /deployments/{uuid}`.
  final raw = jsonEncode([
    entry(3, 'Preparing container with helper image.'),
    entry(1, 'Starting deployment of shop to 10.0.0.1.'),
    entry(
      4,
      "Unable to find image 'helper' locally",
      command: 'docker run -d helper',
      type: 'stderr',
      hidden: true,
      batch: 2,
    ),
    entry(
      5,
      '1.0.19: Pulling from helper',
      command: 'docker run -d helper',
      type: 'stderr',
      hidden: true,
      batch: 2,
    ),
    entry(
      6,
      'Image app:dev Pulling \n Image redis:7-alpine Pulling',
      batch: 35,
    ),
    entry(7, 'Build-time environment variable warning', type: 'warning'),
  ]);

  test('sorts by order and leaves debug lines out, as Coolify', () {
    final log = parseDeploymentLogs(raw);
    expect(log.lines.map((line) => line.text), [
      'Starting deployment of shop to 10.0.0.1.',
      'Preparing container with helper image.',
      'Image app:dev Pulling',
      'Image redis:7-alpine Pulling',
      'Build-time environment variable warning',
    ]);
    expect(log.hiddenCount, 2);
    expect(log.lines.any((line) => line.text.startsWith('[{')), isFalse);
    expect(log.lines.last.stderr, isFalse);
  });

  test('debug comes before stderr in the colours, as in Coolify', () {
    expect(
      coolLogLines(const [
        DeploymentLogLine(text: 'out'),
        DeploymentLogLine(text: 'err', stderr: true),
        DeploymentLogLine(text: 'build', stderr: true, hidden: true),
      ]).map((line) => line.tone),
      [CoolLogTone.normal, CoolLogTone.error, CoolLogTone.debug],
    );
  });

  test('with debug lines, a command comes once per batch before output', () {
    final log = parseDeploymentLogs(raw, includeHidden: true);
    final debug = log.lines.where((line) => line.hidden).toList();
    expect(debug.map((line) => (line.text, line.command)), [
      ('docker run -d helper', true),
      ("Unable to find image 'helper' locally", false),
      ('1.0.19: Pulling from helper', false),
    ]);
    expect(debug.every((line) => line.stderr), isTrue);
    expect(log.hiddenCount, 0);
  });

  test('text that is no JSON array is shown as it is', () {
    final log = parseDeploymentLogs('line one\nline two');
    expect(log.lines.map((line) => line.text), ['line one', 'line two']);
    expect(parseDeploymentLogs(null).lines, isEmpty);
    expect(parseDeploymentLogs('').lines, isEmpty);
  });

  test('copied text has the time and marks commands', () {
    final log = parseDeploymentLogs(raw, includeHidden: true);
    final text = deploymentLogText(log.lines);
    expect(text, contains('[CMD]: docker run -d helper'));
    expect(text, isNot(contains('"order"')));
    expect(
      RegExp(r'^\d\d:\d\d:\d\d Starting deployment').hasMatch(text),
      isTrue,
    );
  });
}
