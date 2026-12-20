import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import '../core/services/coolify_client_service.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';

/// The deploy actions Coolify offers for an application.
enum ApplicationAction {
  deploy,
  deployWithoutCache,
  redeploy,
  redeployWithoutCache,
  restart,
  stop,
  removeContainer,
}

extension ApplicationActionX on ApplicationAction {
  /// Labels as in Coolify's application heading.
  String get label => switch (this) {
    ApplicationAction.deploy => 'Deploy',
    ApplicationAction.deployWithoutCache => 'Deploy (without cache)',
    ApplicationAction.redeploy => 'Redeploy',
    ApplicationAction.redeployWithoutCache => 'Redeploy (without cache)',
    ApplicationAction.restart => 'Restart',
    ApplicationAction.stop => 'Stop',
    ApplicationAction.removeContainer => 'Remove container',
  };

  IconData get icon => switch (this) {
    ApplicationAction.deploy => LucideIcons.circlePlay,
    ApplicationAction.deployWithoutCache ||
    ApplicationAction.redeploy ||
    ApplicationAction.redeployWithoutCache => LucideIcons.refreshCw,
    ApplicationAction.restart => LucideIcons.rotateCcw,
    ApplicationAction.stop ||
    ApplicationAction.removeContainer => LucideIcons.circleStop,
  };

  /// Red, as Coolify marks stopping.
  bool get destructive =>
      this == ApplicationAction.stop ||
      this == ApplicationAction.removeContainer;

  /// The variant of the main action, shown quieter as in Coolify.
  bool get secondary =>
      this == ApplicationAction.deployWithoutCache ||
      this == ApplicationAction.redeployWithoutCache;
}

/// The actions for an application, in Coolify's order.
///
/// Mirrors `livewire/project/application/heading.blade.php`: a stopped
/// (`exited`) application deploys, any other redeploys. Compose applications
/// have no restart. Swarm servers are not known here, so their variants
/// ("Update Service") are left out.
List<ApplicationAction> applicationActions({
  required String status,
  required String buildPack,
}) {
  if (status.startsWith('exited')) {
    return const [
      ApplicationAction.deploy,
      ApplicationAction.deployWithoutCache,
      ApplicationAction.removeContainer,
    ];
  }
  return [
    ApplicationAction.redeploy,
    ApplicationAction.redeployWithoutCache,
    if (buildPack != 'dockercompose') ApplicationAction.restart,
    ApplicationAction.stop,
  ];
}

class ApplicationActionMenuButton extends StatefulWidget {
  const ApplicationActionMenuButton({
    super.key,
    required this.applicationUuid,
    required this.applicationName,
    required this.status,
    required this.buildPack,
    this.onActionCompleted,
  });

  final String applicationUuid;
  final String applicationName;
  final String status;
  final String buildPack;
  final Future<void> Function()? onActionCompleted;

  @override
  State<ApplicationActionMenuButton> createState() =>
      _ApplicationActionMenuButtonState();
}

class _ApplicationActionMenuButtonState
    extends State<ApplicationActionMenuButton> {
  bool _busy = false;

  Future<void> _open() async {
    final action = await showApplicationActionMenu(
      context,
      applicationName: widget.applicationName,
      status: widget.status,
      actions: applicationActions(
        status: widget.status,
        buildPack: widget.buildPack,
      ),
    );
    if (action == null || !mounted) return;
    if (action.destructive && !await _confirmStop(action)) return;
    await _run(action);
  }

  /// Coolify asks before it stops; the texts are its own.
  Future<bool> _confirmStop(ApplicationAction action) async {
    final remove = action == ApplicationAction.removeContainer;
    final confirmed = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: Text(
          remove
              ? 'Confirm Container Removal?'
              : 'Confirm Application Stopping?',
        ),
        description: Text(
          remove
              ? 'The exited application container will be removed. '
                    'Anonymous volumes may become eligible for Docker cleanup.'
              : 'This application will be stopped. All non-persistent data '
                    'of this application will be deleted.',
        ),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action.label),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _run(ApplicationAction action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final api = await CoolifyClientService.createClient();
      final apps = api.applications;
      final uuid = widget.applicationUuid;
      // `force` is Coolify's "without cache".
      final message = switch (action) {
        ApplicationAction.deploy || ApplicationAction.redeploy =>
          (await apps.startApplicationByUuid(uuid))?.message,
        ApplicationAction.deployWithoutCache ||
        ApplicationAction.redeployWithoutCache =>
          (await apps.startApplicationByUuid(uuid, force: true))?.message,
        ApplicationAction.restart => (await apps.restartApplicationByUuid(
          uuid,
        ))?.message,
        ApplicationAction.stop || ApplicationAction.removeContainer =>
          (await apps.stopApplicationByUuid(uuid))?.message,
      };
      if (!mounted) return;
      AppToast.success(
        context,
        message ?? 'Request sent.',
        title: action.label,
      );
      await widget.onActionCompleted?.call();
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Action failed');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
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
}

/// A centred list to pick one action, like a native select, in Coolify's
/// menu style. Returns the picked action, or null when dismissed.
Future<ApplicationAction?> showApplicationActionMenu(
  BuildContext context, {
  required String applicationName,
  required String status,
  required List<ApplicationAction> actions,
}) {
  return showDialog<ApplicationAction>(
    context: context,
    barrierColor: Colors.black54,
    builder: (context) => ApplicationActionMenu(
      applicationName: applicationName,
      status: status,
      actions: actions,
    ),
  );
}

class ApplicationActionMenu extends StatelessWidget {
  const ApplicationActionMenu({
    super.key,
    required this.applicationName,
    required this.status,
    required this.actions,
  });

  final String applicationName;
  final String status;
  final List<ApplicationAction> actions;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Container(
          decoration: BoxDecoration(
            color: t.menuBg,
            border: Border.all(color: t.menuBorder),
            borderRadius: CoolifyTokens.radiusMenu,
            boxShadow: [
              BoxShadow(
                // Softer on light, where a dark shadow reads as a band.
                color: t.brightness == Brightness.dark
                    ? const Color(0x40000000)
                    : const Color(0x1A000000),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        applicationName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: t.fg,
                        ),
                      ),
                    ),
                    if (status.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      CoolStatus.of(status),
                    ],
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: t.menuBorder),
              const SizedBox(height: 6),
              for (final action in actions) ...[
                // Stop stands apart from the deploy actions, as in Coolify.
                if (action.destructive) const SizedBox(height: 6),
                _ActionOption(action: action),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionOption extends StatelessWidget {
  const _ActionOption({required this.action});

  final ApplicationAction action;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final destructive = action.destructive;
    final fg = destructive ? t.error : t.fg;
    final iconColor = destructive
        ? t.error
        : action.secondary
        ? t.fgFaint
        : t.fgDim;
    return Material(
      color: destructive ? t.error.withValues(alpha: 0.12) : Colors.transparent,
      borderRadius: CoolifyTokens.radiusOption,
      child: InkWell(
        borderRadius: CoolifyTokens.radiusOption,
        hoverColor: destructive ? t.error.withValues(alpha: 0.18) : t.hover,
        highlightColor: destructive ? t.error.withValues(alpha: 0.22) : t.hover,
        splashColor: Colors.transparent,
        onTap: () => Navigator.of(context).pop(action),
        child: SizedBox(
          height: 46,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(action.icon, size: 16, color: iconColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    action.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: destructive ? FontWeight.w500 : null,
                      color: fg,
                    ),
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
