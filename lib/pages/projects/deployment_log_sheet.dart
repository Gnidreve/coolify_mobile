import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/live_log.dart';
import '../../core/services/app_toast.dart';
import '../../core/utils/deployment_logs.dart';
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

/// The `logs` field of a deployment, and whether more may still come.
typedef DeploymentLogState = ({String? logs, bool running});

/// Opens the whole log of a deployment over the page.
///
/// [refresh] loads the deployment again (`GET /deployments/{uuid}`, the
/// same call as the details). While the deployment runs, the sheet calls it
/// every two seconds until it is closed.
Future<void> showDeploymentLogSheet(
  BuildContext context, {
  required DeploymentLogState initial,
  required Future<DeploymentLogState> Function() refresh,
  required void Function(Object error) onError,
}) {
  return showLogSheet(
    context,
    (_) => DeploymentLogSheet(
      initial: initial,
      refresh: refresh,
      onError: onError,
    ),
  );
}

class DeploymentLogSheet extends StatefulWidget {
  const DeploymentLogSheet({
    super.key,
    required this.initial,
    required this.refresh,
    required this.onError,
  });

  final DeploymentLogState initial;
  final Future<DeploymentLogState> Function() refresh;

  /// A refresh the user asked for failed. Failed polls show in the title.
  final void Function(Object error) onError;

  @override
  State<DeploymentLogSheet> createState() => _DeploymentLogSheetState();
}

class _DeploymentLogSheetState extends State<DeploymentLogSheet> with LiveLog {
  late String? _raw = widget.initial.logs;

  @override
  bool get startsLive => widget.initial.running;

  @override
  Future<bool> fetchLog() async {
    final next = await widget.refresh();
    final changed = next.logs != _raw;
    if (changed && mounted) setState(() => _raw = next.logs);
    // Coolify stores the final status first and the last lines after it,
    // the reason of a failure among them. So go on until nothing new came.
    return next.running || (live && changed);
  }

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
    await loadLog();
    if (!mounted) return;
    setState(() => _refreshing = false);
    if (logError case final error?) widget.onError(error);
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
        titleWidget: logTitle('Logs · ${log.lines.length} lines'),
        follow: follow,
        onFollowChanged: onLogScrolled,
        lines: coolLogLines(log.lines),
        expand: true,
        startAtEnd: widget.initial.running,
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
          // A running log refreshes itself, so the button follows it instead.
          if (live)
            followButton()
          else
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
