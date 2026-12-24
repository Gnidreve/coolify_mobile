import 'dart:async';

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

class _DeploymentLogSheetState extends State<DeploymentLogSheet> {
  /// As Coolify's own log page (`wire:poll.2000ms`).
  static const _pollEvery = Duration(seconds: 2);
  static const _pollAtMostEvery = Duration(seconds: 30);

  late String? _raw = widget.initial.logs;

  /// The log is polled. Ends a little after the deployment, see [_load].
  late bool _live = widget.initial.running;
  Timer? _poll;
  bool _loading = false;
  bool _hidden = false;

  /// Failed polls in a row; each one doubles the wait for the next.
  int _failures = 0;

  /// Keeps the newest line in view.
  late bool _follow = widget.initial.running;

  /// Turned off with the button, so reaching the end does not turn it on.
  bool _followOff = false;

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Nobody reads along while the app is in the background.
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _hidden = true;
        _poll?.cancel();
      },
      onShow: () {
        _hidden = false;
        _schedule(Duration.zero);
      },
    );
    // At once: the page may have been open for a while.
    _schedule(Duration.zero);
  }

  @override
  void dispose() {
    _poll?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _schedule(Duration wait) {
    _poll?.cancel();
    if (!_live || _hidden || !mounted) return;
    _poll = Timer(wait, _load);
  }

  /// Loads the log, never twice at a time, and plans the next poll.
  Future<void> _load({bool asked = false}) async {
    if (_loading) return;
    _loading = true;
    _poll?.cancel();
    try {
      final next = await widget.refresh();
      if (!mounted) return;
      final changed = next.logs != _raw;
      // Coolify stores the final status first and the last lines after it,
      // the reason of a failure among them. So go on until nothing new came.
      final live = next.running || (_live && changed);
      if (changed || live != _live || _failures > 0) {
        setState(() {
          _raw = next.logs;
          _live = live;
          _failures = 0;
        });
      }
    } catch (error) {
      if (!mounted) return;
      if (_live) setState(() => _failures++);
      if (asked) widget.onError(error);
    } finally {
      _loading = false;
      final wait = _pollEvery * (1 << _failures.clamp(0, 4));
      _schedule(wait < _pollAtMostEvery ? wait : _pollAtMostEvery);
    }
  }

  void _toggleFollow() => setState(() {
    _follow = !_follow;
    _followOff = !_follow;
  });

  void _onScrolled(bool atEnd) {
    if (atEnd && _followOff) return;
    setState(() => _follow = atEnd);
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
    await _load(asked: true);
    if (mounted) setState(() => _refreshing = false);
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
        titleWidget: Text(
          _live && _failures > 0
              ? 'Reconnecting…'
              : 'Logs · ${log.lines.length} lines',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        follow: _live ? _follow : null,
        onFollowChanged: _onScrolled,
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
          if (_live)
            Tooltip(
              message: _follow ? 'Stop following logs' : 'Follow logs',
              child: _follow
                  ? ShadButton.secondary(
                      size: ShadButtonSize.sm,
                      onPressed: _toggleFollow,
                      child: const Icon(LucideIcons.arrowDown, size: 15),
                    )
                  : ShadButton.ghost(
                      size: ShadButtonSize.sm,
                      onPressed: _toggleFollow,
                      child: const Icon(LucideIcons.arrowDown, size: 15),
                    ),
            )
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
