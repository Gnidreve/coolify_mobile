import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'coolify_tokens.dart';

/// One section of a [CoolTocScrollView].
class CoolTocSection {
  const CoolTocSection({required this.title, required this.child});

  final String title;
  final Widget child;
}

/// A page of sections in one continuous scroll, with a bar on top that
/// names the section in view, as in Fumadocs on a phone. Tapping the bar
/// opens the table of contents over the page; picking an entry scrolls to it.
class CoolTocScrollView extends StatefulWidget {
  const CoolTocScrollView({
    super.key,
    required this.sections,
    this.header,
    this.padding = const EdgeInsets.all(16),
    this.spacing = 16,
  });

  /// The bar on top, for tests.
  static const barKey = Key('cool-toc-bar');

  final List<CoolTocSection> sections;

  /// Above the first section, scrolls with them.
  final Widget? header;
  final EdgeInsets padding;
  final double spacing;

  @override
  State<CoolTocScrollView> createState() => _CoolTocScrollViewState();
}

class _CoolTocScrollViewState extends State<CoolTocScrollView> {
  final _controller = ScrollController();
  final _viewportKey = GlobalKey();
  late List<GlobalKey> _keys = _newKeys();
  int _current = 0;
  double _progress = 0;
  bool _open = false;

  /// The section picked from the list. It stays the current one until the
  /// reader scrolls, as the page's end may stop it short of the top.
  int? _picked;

  List<GlobalKey> _newKeys() => [for (final _ in widget.sections) GlobalKey()];

  @override
  void initState() {
    super.initState();
    _controller.addListener(_track);
    WidgetsBinding.instance.addPostFrameCallback((_) => _track());
  }

  @override
  void didUpdateWidget(CoolTocScrollView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sections.length != widget.sections.length) {
      _keys = _newKeys();
      _current = _current.clamp(0, widget.sections.length - 1);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The section in view is the last one whose top has passed the top of
  /// the page; at the very end, the last one.
  void _track() {
    if (!mounted || !_controller.hasClients) return;
    final viewport = _viewportKey.currentContext?.findRenderObject();
    if (viewport is! RenderBox) return;
    final position = _controller.position;
    final top = viewport.localToGlobal(Offset.zero).dy;
    var current = 0;
    for (var i = 0; i < _keys.length; i++) {
      final box = _keys[i].currentContext?.findRenderObject();
      if (box is! RenderBox) continue;
      if (box.localToGlobal(Offset.zero).dy - top <= 24) current = i;
    }
    final atEnd =
        position.maxScrollExtent > 0 &&
        position.pixels >= position.maxScrollExtent - 4;
    if (atEnd) current = _keys.length - 1;
    current = _picked ?? current;
    final progress = position.maxScrollExtent <= 0
        ? 1.0
        : (position.pixels / position.maxScrollExtent).clamp(0.0, 1.0);
    if (current != _current || (progress - _progress).abs() > 0.005) {
      setState(() {
        _current = current;
        _progress = progress;
      });
    }
  }

  Future<void> _jumpTo(int index) async {
    setState(() {
      _open = false;
      _picked = index;
    });
    final context = _keys[index].currentContext;
    if (context == null) return;
    await Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
    _track();
  }

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final sections = widget.sections;
    return Column(
      children: [
        _TocBar(
          key: CoolTocScrollView.barKey,
          title: sections.isEmpty ? '' : sections[_current].title,
          progress: _progress,
          open: _open,
          onTap: () => setState(() => _open = !_open),
        ),
        Expanded(
          child: Stack(
            children: [
              NotificationListener<ScrollStartNotification>(
                onNotification: (notification) {
                  // A drag by the reader releases the picked section.
                  if (notification.dragDetails != null) _picked = null;
                  return false;
                },
                child: SingleChildScrollView(
                  key: _viewportKey,
                  controller: _controller,
                  padding: widget.padding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.header case final header?) ...[
                        header,
                        const SizedBox(height: 20),
                      ],
                      for (var i = 0; i < sections.length; i++) ...[
                        if (i > 0) SizedBox(height: widget.spacing),
                        KeyedSubtree(key: _keys[i], child: sections[i].child),
                      ],
                    ],
                  ),
                ),
              ),
              if (_open) ...[
                // Tapping the page beside the list closes it.
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => setState(() => _open = false),
                    child: ColoredBox(color: t.canvas.withValues(alpha: 0.6)),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: _TocList(
                    titles: [for (final section in sections) section.title],
                    current: _current,
                    onPick: _jumpTo,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TocBar extends StatelessWidget {
  const _TocBar({
    super.key,
    required this.title,
    required this.progress,
    required this.open,
    required this.onTap,
  });

  final String title;
  final double progress;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Material(
      color: t.canvas,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: t.chromeBorder)),
          ),
          child: Row(
            children: [
              // How far down the page is, as in Fumadocs.
              SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 2,
                  color: t.fgDim,
                  backgroundColor: t.divider,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14, color: open ? t.fg : t.fgDim),
                ),
              ),
              Icon(
                open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                size: 18,
                color: t.fgFaint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TocList extends StatelessWidget {
  const _TocList({
    required this.titles,
    required this.current,
    required this.onPick,
  });

  final List<String> titles;
  final int current;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      decoration: BoxDecoration(
        color: t.canvas,
        border: Border(bottom: BorderSide(color: t.chromeBorder)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < titles.length; i++)
              InkWell(
                onTap: () => onPick(i),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 11, 8, 11),
                  // The line on the left marks the section in view.
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: i == current ? t.fg : t.divider,
                        width: i == current ? 2 : 1,
                      ),
                    ),
                  ),
                  child: Text(
                    titles[i],
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: i == current ? FontWeight.w500 : null,
                      color: i == current ? t.fg : t.fgFaint,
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
