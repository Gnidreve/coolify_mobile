import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design/coolify_tokens.dart';

/// The full-screen sheet every log opens in.
Future<void> showLogSheet(BuildContext context, WidgetBuilder builder) {
  final t = CoolifyTokens.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // The log fills the sheet to its edges, so the sheet is its card. A card
    // gets part of its grey from its shadow, which shines through.
    backgroundColor: [
      for (final shadow in t.cardShadow) shadow.color,
      t.cardBg,
    ].fold<Color>(t.canvas, (below, color) => Color.alphaBlend(color, below)),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    builder: (context) => FractionallySizedBox(
      heightFactor: 1,
      child: SafeArea(top: false, child: builder(context)),
    ),
  );
}

/// Keeps the log of an open sheet up to date, as Coolify does: it is loaded
/// every two seconds and follows its end until the reader scrolls up.
///
/// Bound to the sheet: it starts with it and ends when the sheet closes.
mixin LiveLog<T extends StatefulWidget> on State<T> {
  static const _every = Duration(seconds: 2);
  static const _atMostEvery = Duration(seconds: 30);

  /// Whether the log may still grow when the sheet opens.
  bool get startsLive;

  /// Loads the log and stores it with [setState] when it changed. Answers
  /// whether to go on.
  Future<bool> fetchLog();

  /// The log is polled.
  late bool live = startsLive;

  /// Keeps the newest line in view; null for a log that is done.
  bool? get follow => live ? _follow : null;

  /// The last load failed; null when it worked.
  Object? logError;

  late bool _follow = startsLive;

  /// Turned off with the button, so reaching the end does not turn it on.
  bool _followOff = false;

  Timer? _poll;
  bool _loading = false;
  bool _hidden = false;

  /// Failed loads in a row; each one doubles the wait for the next.
  int _failures = 0;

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
    // At once: what the sheet opened with may be old.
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
    if (!live || _hidden || !mounted) return;
    _poll = Timer(wait, loadLog);
  }

  /// Loads the log, never twice at a time, and plans the next poll.
  Future<void> loadLog() async {
    if (_loading) return;
    _loading = true;
    _poll?.cancel();
    try {
      final next = await fetchLog();
      if (mounted && (next != live || logError != null)) {
        setState(() {
          live = next;
          logError = null;
        });
      }
      _failures = 0;
    } catch (error) {
      _failures++;
      if (mounted) setState(() => logError = error);
    } finally {
      _loading = false;
      final wait = _every * (1 << _failures.clamp(0, 4));
      _schedule(wait < _atMostEvery ? wait : _atMostEvery);
    }
  }

  void onLogScrolled(bool atEnd) {
    if (atEnd && _followOff) return;
    setState(() => _follow = atEnd);
  }

  void _toggleFollow() => setState(() {
    _follow = !_follow;
    _followOff = !_follow;
  });

  /// Coolify's "Follow Logs", filled while it is on.
  Widget followButton() {
    const icon = Icon(LucideIcons.arrowDown, size: 15);
    return Tooltip(
      message: _follow ? 'Stop following logs' : 'Follow logs',
      child: _follow
          ? ShadButton.secondary(
              size: ShadButtonSize.sm,
              onPressed: _toggleFollow,
              child: icon,
            )
          : ShadButton.ghost(
              size: ShadButtonSize.sm,
              onPressed: _toggleFollow,
              child: icon,
            ),
    );
  }

  /// [text], or that the connection is lost while the log is live.
  Widget logTitle(String text) => Text(
    live && logError != null ? 'Reconnecting…' : text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );
}
