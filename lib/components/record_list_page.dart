import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';
import 'coolify_primary_button.dart';
import 'record_loader.dart';

/// A page with one list whose entries are added and changed in a dialog.
class RecordListPage<T extends Object> extends StatefulWidget {
  const RecordListPage({
    super.key,
    required this.title,
    required this.summary,
    required this.addLabel,
    required this.icon,
    required this.emptyTitle,
    required this.emptyDescription,
    required this.errorTitle,
    required this.load,
    required this.row,
    required this.dialog,
  });

  final String title;
  final String summary;
  final String addLabel;
  final IconData icon;
  final String emptyTitle;
  final String emptyDescription;
  final String errorTitle;
  final Future<List<T>> Function(CoolifyApi api) load;
  final ({String title, String subtitle, Widget? status}) Function(T item) row;

  /// For an entry, or for a new one. It resolves to what was done, or null.
  final Widget Function(T? item) dialog;

  @override
  State<RecordListPage<T>> createState() => _RecordListPageState<T>();
}

class _RecordListPageState<T extends Object> extends State<RecordListPage<T>> {
  final _loader = GlobalKey<RecordLoaderState<List<T>>>();

  Future<void> _open([T? item]) async {
    final done = await showDialog<String>(
      context: context,
      builder: (_) => widget.dialog(item),
    );
    if (done == null || !mounted) return;
    AppToast.success(context, done);
    await _loader.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      CoolPageTitle(
        title: widget.title,
        summary: widget.summary,
        trailing: CoolifyPrimaryButton(
          label: widget.addLabel,
          onPressed: _open,
        ),
      ),
      const SizedBox(height: 20),
      RecordLoader<List<T>>(
        key: _loader,
        load: widget.load,
        errorTitle: widget.errorTitle,
        builder: (context, items) => CoolCard(
          flush: true,
          child: items.isEmpty
              ? CoolEmptyState(
                  icon: widget.icon,
                  title: widget.emptyTitle,
                  description: widget.emptyDescription,
                )
              : Column(
                  children: [
                    for (final (i, item) in items.indexed)
                      _row(context, item, isLast: i == items.length - 1),
                  ],
                ),
        ),
      ),
    ],
  );

  Widget _row(BuildContext context, T item, {required bool isLast}) {
    final row = widget.row(item);
    return CoolListRow(
      leading: CoolNavTile(icon: widget.icon),
      title: row.title,
      subtitle: row.subtitle,
      trailing:
          row.status ??
          Icon(
            LucideIcons.chevronRight,
            size: 16,
            color: CoolifyTokens.of(context).fgFaint,
          ),
      showDivider: !isLast,
      onTap: () => _open(item),
    );
  }
}
