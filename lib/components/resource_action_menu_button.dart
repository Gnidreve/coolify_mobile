import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import '../design/coolify_widgets.dart';
import 'coolify_scope.dart';

/// What Coolify offers for a database or service: start while it is
/// stopped, else restart and stop.
enum ResourceAction { start, restart, stop }

/// Runs a [ResourceAction]; resolves to the message of the instance.
typedef ResourceActionRunner =
    Future<String?> Function(CoolifyApi api, ResourceAction action);

class ResourceActionMenuButton extends StatefulWidget {
  const ResourceActionMenuButton({
    super.key,
    required this.kind,
    required this.name,
    required this.status,
    required this.run,
    this.startLabel = 'Start',
    this.onActionCompleted,
  });

  /// `database` or `service`.
  final String kind;
  final String name;
  final String status;
  final ResourceActionRunner run;

  /// Coolify deploys a service but starts a database.
  final String startLabel;
  final Future<void> Function()? onActionCompleted;

  @override
  State<ResourceActionMenuButton> createState() =>
      _ResourceActionMenuButtonState();
}

class _ResourceActionMenuButtonState extends State<ResourceActionMenuButton> {
  bool _busy = false;

  String _label(ResourceAction action) => switch (action) {
    ResourceAction.start => widget.startLabel,
    ResourceAction.restart => 'Restart',
    ResourceAction.stop => 'Stop',
  };

  Future<void> _open() async {
    final stopped = widget.status.isEmpty || widget.status.startsWith('exited');
    final action = await showDialog<ResourceAction>(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) {
        void pick(ResourceAction action) => Navigator.of(context).pop(action);
        return CoolMenuDialog(
          title: widget.name,
          trailing: widget.status.isEmpty ? null : CoolStatus.of(widget.status),
          children: stopped
              ? [
                  CoolMenuOption(
                    icon: LucideIcons.circlePlay,
                    label: _label(ResourceAction.start),
                    onTap: () => pick(ResourceAction.start),
                  ),
                ]
              : [
                  CoolMenuOption(
                    icon: LucideIcons.rotateCcw,
                    label: _label(ResourceAction.restart),
                    onTap: () => pick(ResourceAction.restart),
                  ),
                  const SizedBox(height: 6),
                  CoolMenuOption(
                    icon: LucideIcons.circleStop,
                    label: _label(ResourceAction.stop),
                    destructive: true,
                    onTap: () => pick(ResourceAction.stop),
                  ),
                ],
        );
      },
    );
    if (action == null || !mounted) return;
    if (action == ResourceAction.stop && !await _confirmStop()) return;
    await _run(action);
  }

  Future<bool> _confirmStop() async {
    final confirmed = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: Text('Stop ${widget.name}?'),
        description: Text(
          'This ${widget.kind} will be stopped. All non-persistent data of '
          'this ${widget.kind} will be deleted.',
        ),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _run(ResourceAction action) async {
    if (_busy || !mounted) return;
    setState(() => _busy = true);
    try {
      final api = await CoolifyScope.of(context).client();
      final message = await widget.run(api, action);
      if (!mounted) return;
      AppToast.success(
        context,
        message ?? 'Request sent.',
        title: _label(action),
      );
      try {
        await widget.onActionCompleted?.call();
      } catch (_) {
        // The action itself has gone through; the page keeps what it shows.
      }
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Action failed');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Open actions',
    onPressed: _busy ? null : _open,
    icon: _busy
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(LucideIcons.ellipsisVertical),
  );
}
