import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import 'coolify_scope.dart';
import '../design/coolify_widgets.dart';

/// The deploy actions Coolify offers for an application.
enum ApplicationAction {
  deploy,
  deployWithoutCache,
  retry,
  retryWithoutCache,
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
    ApplicationAction.retry => 'Retry deployment',
    ApplicationAction.retryWithoutCache => 'Retry deployment (without cache)',
    ApplicationAction.redeploy => 'Redeploy',
    ApplicationAction.redeployWithoutCache => 'Redeploy (without cache)',
    ApplicationAction.restart => 'Restart',
    ApplicationAction.stop => 'Stop',
    ApplicationAction.removeContainer => 'Remove container',
  };

  IconData get icon => switch (this) {
    ApplicationAction.deploy ||
    ApplicationAction.retry => LucideIcons.circlePlay,
    ApplicationAction.deployWithoutCache ||
    ApplicationAction.retryWithoutCache ||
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
      this == ApplicationAction.retryWithoutCache ||
      this == ApplicationAction.redeployWithoutCache;
}

/// The actions for an application, in Coolify's order.
///
/// Mirrors `livewire/project/application/heading.blade.php`: a stopped
/// (`exited`) application deploys, any other redeploys. Compose applications
/// have no restart. One that Coolify stopped for restarting too often offers
/// a retry instead. Swarm servers are not known here, so their variants
/// ("Update Service") are left out.
List<ApplicationAction> applicationActions({
  required String status,
  required String buildPack,
  bool? containerPresent,
  bool restartLimitReached = false,
}) {
  if (status.startsWith('exited')) {
    final retry = containerPresent == true && restartLimitReached;
    return [
      retry ? ApplicationAction.retry : ApplicationAction.deploy,
      retry
          ? ApplicationAction.retryWithoutCache
          : ApplicationAction.deployWithoutCache,
      // Unknown (null) counts as present, as in Coolify.
      if (containerPresent != false) ApplicationAction.removeContainer,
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
    this.containerPresent,
    this.restartLimitReached = false,
    this.onActionCompleted,
  });

  final String applicationUuid;
  final String applicationName;
  final String status;
  final String buildPack;

  /// Whether the container still exists; null when Coolify does not know.
  final bool? containerPresent;

  /// Coolify stopped the application because it restarted too often.
  final bool restartLimitReached;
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
        containerPresent: widget.containerPresent,
        restartLimitReached: widget.restartLimitReached,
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
      final api = await CoolifyScope.of(context).client();
      final apps = api.applications;
      final uuid = widget.applicationUuid;
      // `force` is Coolify's "without cache".
      final message = switch (action) {
        ApplicationAction.deploy ||
        ApplicationAction.retry ||
        ApplicationAction.redeploy => (await apps.startApplicationByUuid(
          uuid,
        ))?.message,
        ApplicationAction.deployWithoutCache ||
        ApplicationAction.retryWithoutCache ||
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
    return CoolMenuDialog(
      title: applicationName,
      trailing: status.isEmpty ? null : CoolStatus.of(status),
      children: [
        for (final action in actions) ...[
          // Stop stands apart from the deploy actions, as in Coolify.
          if (action.destructive) const SizedBox(height: 6),
          CoolMenuOption(
            icon: action.icon,
            label: action.label,
            destructive: action.destructive,
            quiet: action.secondary,
            onTap: () => Navigator.of(context).pop(action),
          ),
        ],
      ],
    );
  }
}
