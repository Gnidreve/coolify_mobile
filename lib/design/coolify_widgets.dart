import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../core/utils/resource_status.dart';
import 'cool_sheet.dart';
import 'coolify_tokens.dart';

/// Coolify's card (DESIGN.md P4): a soft outer box with a small title row and
/// the content in an inset well.
class CoolCard extends StatelessWidget {
  const CoolCard({
    super.key,
    this.title,
    this.description,
    this.actions = const [],
    this.child,
    this.flush = false,
    this.wellPadding = const EdgeInsets.all(16),
  });

  final String? title;
  final String? description;

  /// Buttons, badges or a filter on the right of the title row.
  final List<Widget> actions;

  /// Without it the card is its title row only.
  final Widget? child;

  /// Lists and tables that touch the well's edge.
  final bool flush;
  final EdgeInsets wellPadding;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final theme = ShadTheme.of(context);
    final hasHeader = title != null || actions.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: t.cardBg,
        border: Border.all(color: t.cardBorder),
        borderRadius: CoolifyTokens.radiusCard,
        boxShadow: t.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasHeader)
            Padding(
              padding: child == null
                  ? const EdgeInsets.only(left: 8)
                  : const EdgeInsets.fromLTRB(8, 4, 8, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null)
                          Text(
                            title!,
                            style: theme.textTheme.small.copyWith(
                              fontWeight: FontWeight.w600,
                              color: t.fgDim,
                              height: 20 / 13,
                            ),
                          ),
                        if (description != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            description!,
                            style: TextStyle(
                              fontSize: 12,
                              height: 16 / 12,
                              color: t.fgFaint,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  for (final action in actions) ...[
                    const SizedBox(width: 8),
                    action,
                  ],
                ],
              ),
            ),
          if (child case final child?)
            CoolWell(
              padding: flush ? EdgeInsets.zero : wellPadding,
              child: child,
            ),
        ],
      ),
    );
  }
}

/// The inset panel of a card.
class CoolWell extends StatelessWidget {
  const CoolWell({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.wellBg,
        border: Border.all(color: t.wellBorder),
        borderRadius: CoolifyTokens.radiusControl,
        boxShadow: t.wellShadow,
      ),
      child: child,
    );
  }
}

/// A row of a list inside a flush well: 48px or taller, divider below, the
/// action at the far right.
class CoolListRow extends StatelessWidget {
  const CoolListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.meta,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final String? meta;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        highlightColor: t.hover.withValues(alpha: 0.5),
        splashColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            border: showDivider
                ? Border(bottom: BorderSide(color: t.divider))
                : null,
          ),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: t.fg,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.3,
                          color: t.fgFaint,
                        ),
                      ),
                    ],
                    if (meta != null && meta!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        meta!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: t.fgFaint),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

enum CoolTone { success, warning, error, neutral, progress }

/// The bare status badge: a 6px dot in the status colour and plain text, no
/// pill. In progress pulses.
class CoolStatus extends StatefulWidget {
  const CoolStatus({super.key, required this.label, required this.tone});

  /// A Coolify status string such as `running:healthy` or `in_progress`.
  factory CoolStatus.of(String status, {Key? key}) {
    final tone = switch (resourceStatusKind(status)) {
      ResourceStatusKind.healthy => CoolTone.success,
      ResourceStatusKind.error => CoolTone.error,
      ResourceStatusKind.warning =>
        resourceStatusInProgress(status) ? CoolTone.progress : CoolTone.warning,
      ResourceStatusKind.unknown => CoolTone.neutral,
    };
    return CoolStatus(key: key, label: resourceStatusLabel(status), tone: tone);
  }

  final String label;
  final CoolTone tone;

  /// Off in widget tests, where an endless pulse never lets the tree settle.
  static bool animate = true;

  @override
  State<CoolStatus> createState() => _CoolStatusState();
}

class _CoolStatusState extends State<CoolStatus> with TickerProviderStateMixin {
  AnimationController? _pulse;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(CoolStatus oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  void _syncPulse() {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.tone == CoolTone.progress &&
        CoolStatus.animate &&
        !reduceMotion) {
      _pulse ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1200),
      )..repeat(reverse: true);
    } else {
      _pulse?.dispose();
      _pulse = null;
    }
  }

  @override
  void dispose() {
    _pulse?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final color = switch (widget.tone) {
      CoolTone.success => t.success,
      CoolTone.warning => t.warning,
      CoolTone.error => t.error,
      CoolTone.progress => t.warning,
      CoolTone.neutral => t.fgFaint,
    };
    Widget dot = Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    final pulse = _pulse;
    if (pulse != null) {
      dot = FadeTransition(
        opacity: Tween<double>(begin: 0.35, end: 1).animate(pulse),
        child: dot,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        dot,
        const SizedBox(width: 6),
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 13,
            height: 1,
            color: t.isDark ? t.fg : t.fgDim,
          ),
        ),
      ],
    );
  }
}

/// A 30px icon tile with a 2px bottom edge, as in Coolify's navigation;
/// purple when active.
class CoolNavTile extends StatelessWidget {
  const CoolNavTile({
    super.key,
    required this.icon,
    this.active = false,
    this.size = 16,
  });

  final IconData icon;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: active ? null : t.navTileBg,
        gradient: active
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [CoolifyTokens.accentTop, CoolifyTokens.accentBottom],
              )
            : null,
        border: Border.all(
          color: active ? CoolifyTokens.accentBorder : t.navTileBorder,
        ),
        borderRadius: CoolifyTokens.radiusControl,
        boxShadow: [
          BoxShadow(
            color: active ? CoolifyTokens.accentEdge : t.depthColor,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, size: size, color: active ? Colors.white : t.navTileFg),
    );
  }
}

/// A tile in a status colour with its own 3D edge (toasts, alerts).
class CoolStatusTile extends StatelessWidget {
  const CoolStatusTile({
    super.key,
    required this.icon,
    required this.color,
    this.size = 14,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(size < 18 ? 5 : 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        border: Border.all(color: color.withValues(alpha: 0.22)),
        borderRadius: CoolifyTokens.radiusOption,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.30),
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, size: size, color: color),
    );
  }
}

/// Centered text with an optional 44px icon tile and action; no dashed
/// border. Inside a card the card is the frame.
class CoolEmptyState extends StatelessWidget {
  const CoolEmptyState({
    super.key,
    required this.title,
    this.description,
    this.icon,
    this.iconColor,
    this.action,
  });

  final String title;
  final String? description;
  final IconData? icon;

  /// A status colour turns the tile into a status tile.
  final Color? iconColor;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 160),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                if (iconColor != null)
                  CoolStatusTile(icon: icon!, color: iconColor!, size: 20)
                else
                  CoolNavTile(icon: icon!, size: 20),
                const SizedBox(height: 14),
              ],
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: t.fg,
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: Text(
                    description!,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: t.fgFaint),
                  ),
                ),
              ],
              if (action != null) ...[const SizedBox(height: 16), action!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Page title (24px semibold) with a 13px faint summary below.
class CoolPageTitle extends StatelessWidget {
  const CoolPageTitle({
    super.key,
    required this.title,
    this.summary,
    this.trailing,
  }) : _section = false;

  /// One of several parts of a page, below the page's own title.
  const CoolPageTitle.section({
    super.key,
    required this.title,
    this.summary,
    this.trailing,
  }) : _section = true;

  final bool _section;

  final String title;
  final String? summary;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: _section ? 18 : 24,
                  height: _section ? 26 / 18 : 32 / 24,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                  color: t.fg,
                ),
              ),
              if (summary != null && summary!.trim().isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  summary!,
                  style: TextStyle(fontSize: 13, color: t.fgFaint),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 12), trailing!],
      ],
    );
  }
}

/// A tile of a collection (a project, a server): the panel colour, a soft
/// border, no well. Tapping lights it up like Coolify's hover state.
class CoolBox extends StatelessWidget {
  const CoolBox({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Material(
      color: t.panel,
      shape: RoundedRectangleBorder(
        borderRadius: CoolifyTokens.radiusCard,
        side: BorderSide(color: t.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: t.hover.withValues(alpha: 0.5),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Title and one muted line, as every list tile and box uses them.
class CoolTitleBlock extends StatelessWidget {
  const CoolTitleBlock({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: t.fg,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: t.fgFaint),
          ),
        ],
      ],
    );
  }
}

/// A label and its value on one line, the value right-aligned and
/// selectable. Rows are divided like a table.
class CoolKeyValue extends StatelessWidget {
  const CoolKeyValue({
    super.key,
    required this.label,
    required this.value,
    this.mono = false,
    this.showDivider = true,
    this.loading = false,
  });

  final String label;
  final String value;
  final bool mono;
  final bool showDivider;

  /// The label is known, the value is still loading: a skeleton in its place.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(bottom: BorderSide(color: t.divider))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: t.fgFaint),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: loading
                // The hidden space keeps the row at text height, so the bar
                // sits centred on the label's line.
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(' ', style: TextStyle(fontSize: 13)),
                      CoolSkeleton(width: 96, height: 13),
                    ],
                  )
                : SelectableText(
                    value.isEmpty ? '–' : value,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 13,
                      color: t.fg,
                      fontFamily: mono ? CoolifyTokens.fontMono : null,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// A recessed terminal surface for runtime and deployment logs: one
/// compact toolbar on top, monospace lines below.
/// How a log line is coloured, as Coolify's deployment log.
enum CoolLogTone { normal, error, warning, debug, faint }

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

class CoolLogView extends StatelessWidget {
  const CoolLogView({
    super.key,
    required this.title,
    this.text = '',
    this.lines,
    this.actions = const [],
    this.emptyText = 'No logs available.',
    this.startAtEnd = false,
    this.expand = false,
    this.selectable = true,
    this.titleWidget,
    this.collapsed = false,
    this.follow,
    this.onFollowChanged,
    this.loading = false,
  });

  /// Bars in place of the lines, until there is an answer.
  final bool loading;

  /// With [expand], for a log that grows: true keeps the newest line in
  /// view, false leaves the position alone. Null for a log that is done.
  final bool? follow;

  /// The reader scrolled up (false) or back to the end (true).
  final ValueChanged<bool>? onFollowChanged;

  /// Replaces the [title] text, e.g. to put a skeleton into it.
  final Widget? titleWidget;

  /// Only the header row, for a log that opens elsewhere.
  final bool collapsed;

  final String title;
  final String text;

  /// Coloured lines; replaces [text] when set.
  final List<CoolLogLine>? lines;
  final List<Widget> actions;
  final String emptyText;

  /// Opens scrolled to the newest line, as a terminal does.
  final bool startAtEnd;

  /// Fills the sheet it is in and scrolls inside. The sheet is the card then,
  /// so the log draws none of its own.
  final bool expand;

  /// Off for a preview that opens something when tapped.
  final bool selectable;

  static Widget _maybeSelectable(bool on, Widget child) =>
      on ? SelectionArea(child: child) : child;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final lines = this.lines;
    final empty = lines != null ? lines.isEmpty : text.trim().isEmpty;
    final style = TextStyle(
      fontFamily: CoolifyTokens.fontMono,
      fontSize: 12,
      height: 1.55,
      color: empty ? t.fgFaint : t.fgDim,
    );
    Widget body = loading
        ? const _LogSkeleton()
        : lines == null || empty
        ? SelectableText(empty ? emptyText : text, style: style)
        // One row per line: a wrapped line stays right of the time.
        : _maybeSelectable(
            selectable,
            DefaultTextStyle.merge(
              style: style,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final line in lines)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (line.time.isNotEmpty) ...[
                          Text(line.time, style: TextStyle(color: t.fgFaint)),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Text(
                            line.bold ? '[CMD]: ${line.text}' : line.text,
                            style: TextStyle(
                              color: switch (line.tone) {
                                CoolLogTone.normal => t.fgDim,
                                CoolLogTone.error => t.error,
                                CoolLogTone.warning => t.warning,
                                CoolLogTone.debug => t.success,
                                CoolLogTone.faint => t.fgFaint,
                              },
                              fontWeight: line.bold ? FontWeight.w700 : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          );
    if (expand) {
      body = _LogScroll(
        startAtEnd: startAtEnd,
        follow: follow,
        onFollowChanged: onFollowChanged,
        child: body,
      );
    }
    final well = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: t.log,
        border: Border.all(color: t.wellBorder),
        borderRadius: CoolifyTokens.radiusControl,
      ),
      child: body,
    );

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: expand
          ? null
          : BoxDecoration(
              color: t.cardBg,
              border: Border.all(color: t.cardBorder),
              borderRadius: CoolifyTokens.radiusCard,
              boxShadow: t.cardShadow,
            ),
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
          if (!collapsed) ...[
            const SizedBox(height: 4),
            if (expand) Expanded(child: well) else well,
          ],
        ],
      ),
    );
  }
}

/// The save button of a form, kept at the bottom of the screen so it is in
/// reach however long the form is.
class CoolSaveBar extends StatelessWidget {
  const CoolSaveBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: t.canvas,
        border: Border(top: BorderSide(color: t.chromeBorder)),
      ),
      child: Align(alignment: Alignment.centerRight, child: child),
    );
  }
}

/// The label above a select or a switch, styled as the inputs' labels.
class CoolFieldLabel extends StatelessWidget {
  const CoolFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: coolFieldLabelStyle(context));
}

/// 13px medium in the foreground colour, as shadcn's input labels.
TextStyle coolFieldLabelStyle(BuildContext context) => TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w500,
  color: CoolifyTokens.of(context).fg,
);

/// A tab's label that shrinks instead of overflowing on a narrow phone or
/// with a large system font. Only for ShadTab: the button lays its child out
/// in a row, and Flexible takes the room that row has left.
class CoolTabLabel extends StatelessWidget {
  const CoolTabLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Flexible(
    child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1)),
  );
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

/// A log scroll with pull to refresh at the top.
///
/// Not reversed as the plain log view is, so the pull is always at the top.
/// It opens at the newest line instead and stays there when lines arrive
/// while the reader is at the end.
class _LogScroll extends StatefulWidget {
  const _LogScroll({
    required this.startAtEnd,
    required this.child,
    this.follow,
    this.onFollowChanged,
  });

  final bool startAtEnd;
  final bool? follow;
  final ValueChanged<bool>? onFollowChanged;
  final Widget child;

  @override
  State<_LogScroll> createState() => _LogScrollState();
}

class _LogScrollState extends State<_LogScroll> {
  late final _controller = CoolSheetScrollController(
    ModalRoute.of(context)! as CoolSheetRoute,
  );

  @override
  void initState() {
    super.initState();
    if (widget.startAtEnd) _jumpToEndAfterLayout();
  }

  @override
  void didUpdateWidget(_LogScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_controller.hasClients) return;
    if (widget.follow ?? _atEnd) _jumpToEndAfterLayout();
  }

  bool get _atEnd {
    final position = _controller.position;
    return position.pixels >= position.maxScrollExtent - 24;
  }

  /// As in Coolify: scrolling up lets go of the end, reaching it again
  /// takes hold of it.
  bool _onScroll(ScrollNotification notification) {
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      // A jump would take the sheet out of the reader's hand.
      if (_controller.isPulling) return;
      _controller.jumpTo(_controller.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: SingleChildScrollView(
        controller: _controller,
        // The sheet can be pulled down by a log that needs no scrolling too.
        physics: const AlwaysScrollableScrollPhysics(),
        child: widget.child,
      ),
    );
  }
}

/// A placeholder bar for text that is still loading, sized like the text.
///
/// It pulses softly; tests and "reduce motion" get a still bar.
class CoolSkeleton extends StatefulWidget {
  const CoolSkeleton({super.key, this.width, this.height = 12});

  final double? width;
  final double height;

  /// Off in widget tests, so `pumpAndSettle` can settle.
  static bool animate = true;

  @override
  State<CoolSkeleton> createState() => _CoolSkeletonState();
}

class _CoolSkeletonState extends State<CoolSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still =
        !CoolSkeleton.animate || MediaQuery.disableAnimationsOf(context);
    if (still) {
      _pulse
        ..stop()
        ..value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return FadeTransition(
      opacity: _pulse,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: t.wellBorder,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}

/// The one dialog of the app, drawn as Coolify draws them: a framed card with
/// the title and a close button on the frame, the content in its well and the
/// actions on the frame below. A form unless [CoolDialog.menu].
class CoolDialog extends StatelessWidget {
  const CoolDialog({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.children,
    this.problem,
    this.leading,
    this.actions = const [],
  }) : _isMenu = false;

  /// To pick one of [children], like a native select: [CoolMenuOption]s.
  const CoolDialog.menu({
    super.key,
    required this.title,
    this.trailing,
    required this.children,
  }) : _isMenu = true,
       subtitle = null,
       problem = null,
       leading = null,
       actions = const [];

  final bool _isMenu;
  final String title;
  final String? subtitle;

  /// Next to the title, e.g. a status.
  final Widget? trailing;

  /// One below the other; the fields of a form all with the same distance.
  final List<Widget> children;

  /// Why the main action failed, above [actions].
  final String? problem;

  /// At the start of the bottom row, away from [actions], e.g. deleting.
  final Widget? leading;

  /// At the end of the bottom row, the main one last.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final subtitle = this.subtitle;
    final problem = this.problem;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      // Above the middle, where it looks centred, and with less way to go
      // when the keyboard opens.
      alignment: const Alignment(0, -0.3),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: t.isDark ? t.cardBg : t.menuBg,
            border: Border.all(color: t.isDark ? t.menuBorder : t.cardBorder),
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            boxShadow: [
              BoxShadow(
                color: t.isDark
                    ? const Color(0x80000000)
                    : const Color(0x33000000),
                blurRadius: 40,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          // Without the room for a focus ring around every control, which
          // would set them off from their labels.
          child: ShadTheme(
            data: ShadTheme.of(context).copyWith(disableSecondaryBorder: true),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 2, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                height: 20 / 15,
                                fontWeight: FontWeight.w600,
                                color: t.fg,
                              ),
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 16 / 12,
                                  color: t.fgFaint,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (trailing case final trailing?) ...[
                        const SizedBox(width: 12),
                        trailing,
                      ],
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(LucideIcons.x, size: 18, color: t.fgDim),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: CoolWell(
                    padding: EdgeInsets.zero,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(_isMenu ? 6 : 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: _isMenu ? 0 : 18,
                        children: children,
                      ),
                    ),
                  ),
                ),
                if (problem != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: Text(
                      problem,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: t.error,
                      ),
                    ),
                  ),
                if (leading != null || actions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 10, 6, 6),
                    child: Row(
                      children: [
                        ?leading,
                        Expanded(
                          // Stacks when a label is too long for one line.
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 8,
                            runSpacing: 8,
                            children: actions,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A labelled control in a [CoolDialog], with an optional [hint] below.
class CoolField extends StatelessWidget {
  const CoolField({
    super.key,
    required this.label,
    this.trailing,
    this.hint,
    required this.child,
  });

  final String label;

  /// At the other end of the label's row.
  final Widget? trailing;
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Row(
        children: [
          Expanded(child: CoolFieldLabel(label)),
          ?trailing,
        ],
      ),
      child,
      if (hint case final hint?)
        Text(
          hint,
          style: TextStyle(
            fontSize: 12,
            height: 1.4,
            color: CoolifyTokens.of(context).fgFaint,
          ),
        ),
    ],
  );
}

/// One option in a [CoolDialog.menu].
class CoolMenuOption extends StatelessWidget {
  const CoolMenuOption({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.selected = false,
    this.destructive = false,
    this.quiet = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// A second line, in mono, e.g. a fingerprint.
  final String? subtitle;

  /// The current value: a check at the end.
  final bool selected;

  /// Red and tinted, as Coolify marks stopping.
  final bool destructive;

  /// A fainter icon, for a variant of the option above.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final subtitle = this.subtitle;
    final iconColor = destructive
        ? t.error
        : selected
        ? t.fg
        : quiet
        ? t.fgFaint
        : t.fgDim;
    return Material(
      color: destructive
          ? t.error.withValues(alpha: 0.12)
          : selected
          ? t.hover
          : Colors.transparent,
      borderRadius: CoolifyTokens.radiusOption,
      child: InkWell(
        borderRadius: CoolifyTokens.radiusOption,
        hoverColor: destructive ? t.error.withValues(alpha: 0.18) : t.hover,
        highlightColor: destructive ? t.error.withValues(alpha: 0.22) : t.hover,
        splashColor: Colors.transparent,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 46),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(icon, size: 16, color: iconColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: destructive || selected
                              ? FontWeight.w500
                              : null,
                          color: destructive ? t.error : t.fg,
                        ),
                      ),
                      if (subtitle != null && subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: CoolifyTokens.fontMono,
                            fontSize: 11,
                            color: t.fgFaint,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (selected) ...[
                  const SizedBox(width: 12),
                  Icon(LucideIcons.check, size: 16, color: t.fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A few options side by side, one of them chosen: a neutral track with the
/// chosen one as a raised pill (DESIGN.md: segmented control).
class CoolSegmented<T> extends StatelessWidget {
  const CoolSegmented({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.expand = false,
  });

  /// Fills the width, each option as wide as its text needs.
  final bool expand;

  /// Names the group for screen readers.
  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  Widget _grown(String text, Widget child) =>
      expand ? Expanded(flex: text.length + 6, child: child) : child;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Container(
        height: CoolifyTokens.controlHeight,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: t.controlBg,
          borderRadius: CoolifyTokens.radiusControl,
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            for (final MapEntry(key: option, value: text) in options.entries)
              _grown(
                text,
                Semantics(
                  button: true,
                  inMutuallyExclusiveGroup: true,
                  checked: option == value,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(option),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(
                        horizontal: expand ? 4 : 12,
                      ),
                      decoration: BoxDecoration(
                        color: option == value
                            ? t.neutralButtonBg
                            : t.neutralButtonBg.withValues(alpha: 0),
                        border: Border.all(
                          color: option == value
                              ? t.neutralButtonBorder
                              : t.neutralButtonBorder.withValues(alpha: 0),
                        ),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(6),
                        ),
                      ),
                      child: Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: option == value ? t.fg : t.fgDim,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
