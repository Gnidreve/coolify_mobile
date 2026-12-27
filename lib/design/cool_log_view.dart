import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:shadcn_ui/shadcn_ui.dart';

import 'cool_sheet.dart';
import 'coolify_tokens.dart';
import 'coolify_widgets.dart' show CoolSkeleton;

/// What a log line is, which gives it its colour.
enum CoolLogTone { normal, error, warning, debug }

/// The colours of a log, computed by a browser from Coolify's stylesheet.
/// They are its own, not those of the theme.
enum CoolLogColors {
  /// Coolify's deployment log: debug lines are `text-success
  /// dark:text-warning`, what a command wrote to stderr is `text-red-500`.
  deployment(
    light: (
      background: Color(0xFFFFFFFF),
      time: Color(0xFF737373),
      normal: Color(0xFF262626),
      error: Color(0xFFFB2C36),
      debug: Color(0xFF00712F),
    ),
    dark: (
      background: Color(0xFF0D0D0D),
      time: Color(0xFF737373),
      normal: Color(0xFFF5F5F5),
      error: Color(0xFFFB2C36),
      debug: Color(0xFFFCD452),
    ),
  ),

  /// The log of a container, as in Coolify's "Text view": by level.
  runtime(
    light: (
      background: Color(0xFFF8F8F8),
      time: Color(0xFF66666F),
      normal: Color(0xFF262626),
      error: Color(0xFFE55E73),
      debug: Color(0xFF929099),
    ),
    dark: (
      background: Color(0xFF0D0D0D),
      time: Color(0xFFA09DA5),
      normal: Color(0xFFB4B4B4),
      error: Color(0xFFE55E73),
      debug: Color(0xFF929099),
    ),
  );

  const CoolLogColors({required this.light, required this.dark});

  final _LogPalette light;
  final _LogPalette dark;

  /// The same in every log and theme; a deployment log has no warnings.
  static const _warning = Color(0xFFD79945);
}

typedef _LogPalette = ({
  Color background,
  Color time,
  Color normal,
  Color error,
  Color debug,
});

/// One line of a [CoolLogView] with its time and colour.
class CoolLogLine {
  const CoolLogLine(
    this.text, {
    this.time = '',
    this.tone = CoolLogTone.normal,
    this.bold = false,
  });

  final String text;
  final String time;
  final CoolLogTone tone;

  /// Commands are bold, as `[CMD]:` lines in Coolify.
  final bool bold;
}

/// A log: one compact toolbar on top, monospace lines below. It fills the
/// sheet it is in and scrolls inside.
class CoolLogView extends StatelessWidget {
  const CoolLogView({
    super.key,
    required this.title,
    required this.lines,
    this.colors = CoolLogColors.deployment,
    this.actions = const [],
    this.emptyText = 'No logs available.',
    this.startAtEnd = false,
    this.titleWidget,
    this.follow,
    this.onFollowChanged,
    this.loading = false,
  }) : _isCollapsed = false;

  /// Only the header row, for a log that opens elsewhere.
  const CoolLogView.collapsed({
    super.key,
    required this.title,
    this.actions = const [],
    this.titleWidget,
  }) : _isCollapsed = true,
       lines = const [],
       colors = CoolLogColors.deployment,
       emptyText = '',
       startAtEnd = false,
       follow = null,
       onFollowChanged = null,
       loading = false;

  final bool _isCollapsed;

  /// Bars in place of the lines, until there is an answer.
  final bool loading;

  /// For a log that grows: true keeps the newest line in view, false leaves
  /// the position alone. Null for a log that is done.
  final bool? follow;

  /// The reader scrolled up (false) or back to the end (true).
  final ValueChanged<bool>? onFollowChanged;

  /// Replaces the [title] text, e.g. to put a skeleton into it.
  final Widget? titleWidget;

  final String title;
  final List<CoolLogLine> lines;
  final CoolLogColors colors;
  final List<Widget> actions;
  final String emptyText;

  /// Opens scrolled to the newest line, as a terminal does.
  final bool startAtEnd;

  /// The lines of a plain output. None if there is nothing in it.
  static List<CoolLogLine> plain(String? output) => [
    if (output != null && output.trim().isNotEmpty)
      for (final line in output.trimRight().split('\n')) CoolLogLine(line),
  ];

  /// A wrapped line stays right of its time.
  static Widget _line(CoolLogLine line, _LogPalette palette) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (line.time.isNotEmpty) ...[
        Text(line.time, style: TextStyle(color: palette.time)),
        const SizedBox(width: 10),
      ],
      Expanded(
        child: Text(
          line.bold ? '[CMD]: ${line.text}' : line.text,
          style: TextStyle(
            color: switch (line.tone) {
              CoolLogTone.normal => palette.normal,
              CoolLogTone.error => palette.error,
              CoolLogTone.warning => CoolLogColors._warning,
              CoolLogTone.debug => palette.debug,
            },
            fontWeight: line.bold ? FontWeight.w700 : null,
          ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final palette = t.isDark ? colors.dark : colors.light;
    return Container(
      padding: const EdgeInsets.all(6),
      // The sheet is the card of an open log.
      decoration: _isCollapsed
          ? BoxDecoration(
              color: t.cardBg,
              border: Border.all(color: t.cardBorder),
              borderRadius: CoolifyTokens.radiusCard,
              boxShadow: t.cardShadow,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 36,
            child: Row(
              children: [
                const SizedBox(width: 8),
                Icon(LucideIcons.squareTerminal, size: 14, color: t.fgFaint),
                const SizedBox(width: 8),
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: t.fgDim,
                    ),
                    child: titleWidget ?? Text(title),
                  ),
                ),
                ...actions,
              ],
            ),
          ),
          if (!_isCollapsed) ...[
            const SizedBox(height: 4),
            Expanded(
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: palette.background,
                  border: Border.all(color: t.wellBorder),
                  borderRadius: CoolifyTokens.radiusControl,
                ),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontFamily: CoolifyTokens.fontMono,
                    fontSize: 12,
                    height: 1.55,
                    color: t.fgFaint,
                  ),
                  child: SelectionArea(
                    child: _LogScroll(
                      startAtEnd: startAtEnd,
                      follow: follow,
                      onFollowChanged: onFollowChanged,
                      count: loading || lines.isEmpty ? 1 : lines.length,
                      builder: (_, index) => loading
                          ? const _LogSkeleton()
                          : lines.isEmpty
                          ? Text(emptyText)
                          : _line(lines[index], palette),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LogSkeleton extends StatelessWidget {
  const _LogSkeleton();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final width in const [.6, .8, .45, .7, .55, .85, .4, .65])
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              const CoolSkeleton(width: 58, height: 11),
              const SizedBox(width: 10),
              Expanded(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: width,
                  child: const CoolSkeleton(height: 11),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// Scrolls the lines of a log. Only those in view exist: a build writes
/// thousands, and drawing them all takes several frames for each one.
///
/// It can open at the newest line, and stays there when lines arrive while
/// the reader is at the end.
class _LogScroll extends StatefulWidget {
  const _LogScroll({
    required this.startAtEnd,
    required this.count,
    required this.builder,
    this.follow,
    this.onFollowChanged,
  });

  final bool startAtEnd;
  final bool? follow;
  final ValueChanged<bool>? onFollowChanged;
  final int count;
  final IndexedWidgetBuilder builder;

  @override
  State<_LogScroll> createState() => _LogScrollState();
}

class _LogScrollState extends State<_LogScroll> {
  late final _controller = CoolSheetScrollController(
    ModalRoute.of(context)! as CoolSheetRoute,
  );

  /// Lines a jump may lay out on its way to the end.
  static const _short = 200;

  /// Lines above the anchor of the scroll view. The way to the end leads
  /// through every line in between, so a long log is anchored at its end
  /// instead: these lines are then built upwards from there. 0 while the log
  /// is read from the top.
  int _above = 0;
  final _anchor = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (!widget.startAtEnd) return;
    if (widget.count > _short) _above = widget.count;
    _jumpToEndAfterLayout();
  }

  @override
  void didUpdateWidget(_LogScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    _above = math.min(_above, widget.count);
    if (!_controller.hasClients) return;
    if (widget.follow ?? _atEnd) _jumpToEndAfterLayout();
  }

  /// The end is out of view.
  final _away = ValueNotifier(false);

  bool _onMetrics(Notification notification) {
    if (_controller.hasClients) _away.value = !_atEnd;
    return false;
  }

  bool get _atEnd {
    final position = _controller.position;
    return position.pixels >= position.maxScrollExtent - 24;
  }

  /// As in Coolify: scrolling up lets go of the end, reaching it again
  /// takes hold of it.
  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification) _onMetrics(notification);
    final follow = widget.follow;
    if (follow == null || notification.depth != 0) return false;
    if (follow &&
        notification is UserScrollNotification &&
        notification.direction == ScrollDirection.forward) {
      widget.onFollowChanged?.call(false);
    } else if (!follow && notification is ScrollEndNotification && _atEnd) {
      widget.onFollowChanged?.call(true);
    }
    return false;
  }

  void _jumpToEndAfterLayout() {
    WidgetsBinding.instance.ensureVisualUpdate();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      // A jump would take the sheet out of the reader's hand.
      if (_controller.isPulling) return;
      final position = _controller.position;
      if (position.extentAfter < 1) return;
      if (position.extentAfter > 4 * position.viewportDimension &&
          widget.count > _short) {
        setState(() => _above = widget.count);
        _controller.jumpTo(0);
      } else {
        _controller.jumpTo(position.maxScrollExtent);
      }
      // Where the end is, is a guess until the last line has been laid out.
      _jumpToEndAfterLayout();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _away.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scroll = NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: CustomScrollView(
        controller: _controller,
        // The sheet can be pulled down by a log that needs no scrolling too.
        physics: const AlwaysScrollableScrollPhysics(),
        center: _anchor,
        anchor: _above > 0 ? 1 : 0,
        slivers: [
          if (_above > 0)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              sliver: SliverList.builder(
                itemCount: _above,
                itemBuilder: (context, index) =>
                    widget.builder(context, _above - 1 - index),
              ),
            ),
          SliverPadding(
            key: _anchor,
            padding: EdgeInsets.fromLTRB(14, _above > 0 ? 0 : 12, 14, 12),
            sliver: SliverList.builder(
              itemCount: widget.count - _above,
              itemBuilder: (context, index) =>
                  widget.builder(context, _above + index),
            ),
          ),
        ],
      ),
    );
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Positioned.fill(
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: _onMetrics,
            child: scroll,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ValueListenableBuilder(
            valueListenable: _away,
            builder: (_, away, _) => AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              // A log that follows its end is on its way there.
              child: away && widget.follow != true
                  ? _ToEndButton(onPressed: _jumpToEndAfterLayout)
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}

class _ToEndButton extends StatelessWidget {
  const _ToEndButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Tooltip(
      message: 'Go to the end',
      child: Material(
        color: t.menuBg,
        shape: CircleBorder(side: BorderSide(color: t.menuBorder)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Icon(LucideIcons.arrowDownToLine, size: 16, color: t.fg),
          ),
        ),
      ),
    );
  }
}
