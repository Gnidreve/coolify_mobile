import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/live_log.dart';
import '../../core/services/app_toast.dart';
import '../../core/utils/deployment_logs.dart' show formatLogTime;
import '../../core/utils/runtime_logs.dart';
import '../../design/coolify_widgets.dart';

/// The log of one container, live while the sheet is open.
class RuntimeLogSheet extends StatefulWidget {
  const RuntimeLogSheet({super.key, required this.title, required this.load});

  final String title;

  /// The newest [lines] of the log, with Docker's timestamps.
  final Future<String?> Function(int lines) load;

  @override
  State<RuntimeLogSheet> createState() => _RuntimeLogSheetState();
}

class _RuntimeLogSheetState extends State<RuntimeLogSheet> with LiveLog {
  /// What the sheet opens with, and what a poll usually needs.
  static const _firstLines = 500;
  static const _pollLines = 100;

  /// All rows are laid out at once, so old ones have to go.
  static const _maxLines = 2000;

  /// Null until the first answer.
  List<RuntimeLogLine>? _lines;

  /// A running container writes until it is stopped.
  @override
  bool get startsLive => true;

  @override
  Future<bool> fetchLog() async {
    final known = _lines ?? const [];
    var next = parseRuntimeLog(
      await widget.load(known.isEmpty ? _firstLines : _pollLines),
    );
    var added = newRuntimeLines(known, next);
    if (added == null && mounted) {
      next = parseRuntimeLog(await widget.load(_firstLines));
      added = newRuntimeLines(known, next);
    }
    if (!mounted) return false;
    if (_lines != null && added != null && added.isEmpty) return true;
    setState(() {
      final all = added == null ? next : [...known, ...added];
      // While someone reads further up, nothing may move.
      final tooMany = all.length - _maxLines;
      _lines = tooMany > 0 && follow == true ? all.sublist(tooMany) : all;
    });
    return true;
  }

  Future<void> _copy() async {
    final text = _lines!.map((line) => line.raw).join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    AppToast.success(context, 'Logs copied.');
  }

  @override
  Widget build(BuildContext context) {
    final lines = _lines;
    final error = logError;
    final empty = lines == null || lines.isEmpty;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: CoolLogView(
        title: widget.title,
        // Before there is a log, its place says what is wrong.
        titleWidget: empty
            ? Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis)
            : logTitle('${widget.title} · ${lines.length} lines'),
        loading: lines == null && error == null,
        emptyText: error == null
            ? 'No logs available.'
            : apiErrorMessage(error),
        lines: [
          for (final line in lines ?? const <RuntimeLogLine>[])
            CoolLogLine(
              line.text,
              time: formatLogTime(line.timestamp),
              tone: switch (line.level) {
                LogLevel.error => CoolLogTone.error,
                LogLevel.warning => CoolLogTone.warning,
                LogLevel.debug => CoolLogTone.faint,
                LogLevel.info => CoolLogTone.normal,
              },
            ),
        ],
        expand: true,
        startAtEnd: true,
        follow: follow,
        onFollowChanged: onLogScrolled,
        onRefresh: loadLog,
        actions: [
          ShadButton.ghost(
            size: ShadButtonSize.sm,
            enabled: !empty,
            onPressed: empty ? null : _copy,
            child: const Icon(LucideIcons.copy, size: 15),
          ),
          followButton(),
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
