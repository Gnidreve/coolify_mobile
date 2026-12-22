import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/services/app_toast.dart';
import '../../core/utils/deployment_logs.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';

/// The lines of a parsed deployment log, coloured as in Coolify.
List<CoolLogLine> coolLogLines(Iterable<DeploymentLogLine> lines) => [
  for (final line in lines)
    CoolLogLine(
      line.text,
      time: formatLogTime(line.timestamp),
      bold: line.command,
      tone: line.stderr
          ? CoolLogTone.error
          : line.type == 'warning'
          ? CoolLogTone.warning
          : line.hidden
          ? CoolLogTone.debug
          : CoolLogTone.normal,
    ),
];

/// Opens the whole log of a deployment over the page.
///
/// [refresh] loads the deployment again (`GET /deployments/{uuid}`, the
/// same call as the details) and returns its new `logs` field.
Future<void> showDeploymentLogSheet(
  BuildContext context, {
  required String? logs,
  required Future<String?> Function() refresh,
  bool startAtEnd = false,
}) {
  return showLogSheet(
    context,
    (_) => DeploymentLogSheet(
      logs: logs,
      refresh: refresh,
      startAtEnd: startAtEnd,
    ),
  );
}

/// The full-screen sheet every log opens in.
Future<void> showLogSheet(BuildContext context, WidgetBuilder builder) {
  final t = CoolifyTokens.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: t.canvas,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    builder: (context) =>
        FractionallySizedBox(heightFactor: 1, child: builder(context)),
  );
}

class DeploymentLogSheet extends StatefulWidget {
  const DeploymentLogSheet({
    super.key,
    required this.logs,
    required this.refresh,
    this.startAtEnd = false,
  });

  final String? logs;
  final Future<String?> Function() refresh;
  final bool startAtEnd;

  @override
  State<DeploymentLogSheet> createState() => _DeploymentLogSheetState();
}

class _DeploymentLogSheetState extends State<DeploymentLogSheet> {
  late String? _raw = widget.logs;

  /// Debug lines (`hidden` in Coolify), off by default as in the web UI.
  bool _showDebug = false;
  bool _refreshing = false;

  /// Parsed once per log and debug setting, not on every rebuild.
  (String?, bool, DeploymentLog)? _cache;

  DeploymentLog get _log {
    final cache = _cache;
    if (cache != null && cache.$1 == _raw && cache.$2 == _showDebug) {
      return cache.$3;
    }
    final log = parseDeploymentLogs(_raw, includeHidden: _showDebug);
    _cache = (_raw, _showDebug, log);
    return log;
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      final logs = await widget.refresh();
      if (mounted) setState(() => _raw = logs);
    } catch (_) {
      // The page shows the error toast.
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _copy(DeploymentLog log) async {
    await Clipboard.setData(ClipboardData(text: deploymentLogText(log.lines)));
    if (!mounted) return;
    AppToast.success(context, 'Logs copied.');
  }

  @override
  Widget build(BuildContext context) {
    final log = _log;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: CoolLogView(
        title: 'Logs · ${log.lines.length} lines',
        lines: coolLogLines(log.lines),
        expand: true,
        startAtEnd: widget.startAtEnd,
        onRefresh: _refresh,
        emptyText: log.hiddenCount > 0
            ? 'Only debug lines so far.'
            : 'No logs available.',
        actions: [
          // Icon only, so title and buttons fit a narrow phone; on, it
          // is filled.
          if (log.hiddenCount > 0 || _showDebug)
            Tooltip(
              message: _showDebug ? 'Hide debug lines' : 'Show debug lines',
              child: _showDebug
                  ? ShadButton.secondary(
                      size: ShadButtonSize.sm,
                      onPressed: () => setState(() => _showDebug = false),
                      child: const Icon(LucideIcons.bug, size: 15),
                    )
                  : ShadButton.ghost(
                      size: ShadButtonSize.sm,
                      onPressed: () => setState(() => _showDebug = true),
                      child: const Icon(LucideIcons.bug, size: 15),
                    ),
            ),
          ShadButton.ghost(
            size: ShadButtonSize.sm,
            enabled: log.lines.isNotEmpty,
            onPressed: log.lines.isEmpty ? null : () => _copy(log),
            child: const Icon(LucideIcons.copy, size: 15),
          ),
          _refreshing
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : ShadButton.ghost(
                  size: ShadButtonSize.sm,
                  onPressed: _refresh,
                  child: const Icon(LucideIcons.refreshCw, size: 15),
                ),
          ShadButton.ghost(
            size: ShadButtonSize.sm,
            onPressed: () => Navigator.of(context).pop(),
            child: const Icon(LucideIcons.x, size: 16),
          ),
        ],
      ),
    );
  }
}
