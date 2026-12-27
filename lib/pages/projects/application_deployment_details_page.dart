import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/token_permissions.dart';
import '../../design/coolify_tokens.dart';
import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../core/services/app_toast.dart';
import '../../components/coolify_scope.dart';
import '../../components/state_views.dart';
import '../../core/utils/deployment_logs.dart';
import '../../core/utils/relative_time.dart';
import 'deployment_log_sheet.dart';
import '../../design/cool_log_view.dart';
import '../../design/coolify_widgets.dart';

class ApplicationDeploymentDetailsPage extends StatefulWidget {
  const ApplicationDeploymentDetailsPage({
    super.key,
    required this.deploymentUuid,
    this.parentCrumbs = const ['Deployments', 'Deployment'],
    this.initial,
  });

  final String deploymentUuid;
  final List<String> parentCrumbs;

  /// The deployment as the list showed it. Its commit message, status and
  /// time fill the header at once; the rest loads with skeletons.
  final ApplicationDeploymentQueue? initial;

  @override
  State<ApplicationDeploymentDetailsPage> createState() =>
      _ApplicationDeploymentDetailsPageState();
}

class _ApplicationDeploymentDetailsPageState
    extends State<ApplicationDeploymentDetailsPage> {
  String? _error;
  ApplicationDeploymentQueue? _deployment;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);

    try {
      final api = await CoolifyScope.of(context).client();
      final deployment = await api.deployments.getDeploymentByUuid(
        widget.deploymentUuid,
      );
      if (!mounted) return;
      setState(() => _deployment = deployment);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not load deployment',
      );
    }
  }

  static bool _isRunning(ApplicationDeploymentQueue? deployment) => const {
    'queued',
    'in_progress',
  }.contains(deployment?.status?.toLowerCase());

  /// Loads the deployment again, the same call as the details, and hands
  /// its log to the open sheet. The page below stays up to date with it.
  Future<DeploymentLogState> _reloadLogs() async {
    final api = await CoolifyScope.of(context).client();
    final deployment = await api.deployments.getDeploymentByUuid(
      widget.deploymentUuid,
    );
    if (mounted) setState(() => _deployment = deployment);
    return (logs: deployment?.logs, running: _isRunning(deployment));
  }

  /// Parsed once per log, for the preview.
  (String?, DeploymentLog)? _logCache;

  DeploymentLog _parsedLog(String? raw) {
    final cache = _logCache;
    if (cache != null && cache.$1 == raw) return cache.$2;
    final log = parseDeploymentLogs(raw);
    _logCache = (raw, log);
    return log;
  }

  Future<void> _openLogs() => showDeploymentLogSheet(
    context,
    initial: (logs: _deployment?.logs, running: _isRunning(_deployment)),
    refresh: _reloadLogs,
    onError: (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not refresh logs',
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final deployment = _deployment;
    final loaded = deployment != null;
    final header = deployment ?? widget.initial;
    final log = _parsedLog(deployment?.logs);
    // Without it Coolify leaves the log out, which is not a log of 0 lines.
    final readsLogs =
        CoolifyScope.of(
          context,
        ).token.value?.can(TokenPermission.readSensitive) ??
        true;
    final rows = _rows(deployment);

    return Scaffold(
      endDrawer: const AppSidebarDrawer(),
      appBar: const AppPageHeader(),
      body: SafeArea(
        top: false,
        // Without anything from a list there is nothing to show yet.
        child: _error != null && header == null
            ? ErrorStateView(
                title: 'Deployment',
                message: _error!,
                onRetry: _load,
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _DeploymentHeader(deployment: header),
                  const SizedBox(height: 20),
                  if (_error != null) ...[
                    CoolCard(
                      child: CoolEmptyState(
                        icon: LucideIcons.circleAlert,
                        title: 'Could not load the deployment',
                        description: _error,
                        action: ShadButton.outline(
                          size: ShadButtonSize.sm,
                          onPressed: _load,
                          child: const Text('Retry'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  CoolCard(
                    title: 'Details',
                    flush: true,
                    child: Column(
                      children: [
                        for (final (i, row) in rows.indexed)
                          CoolKeyValue(
                            label: row.$1,
                            value: row.$2,
                            mono: row.$3,
                            loading: !loaded,
                            showDivider: i < rows.length - 1,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Only the header: the log opens over the page.
                  NeedsPermission(
                    const [TokenPermission.readSensitive],
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: loaded ? _openLogs : null,
                      child: CoolLogView.collapsed(
                        title: 'Logs',
                        // One line that shortens instead of overflowing.
                        titleWidget: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: readsLogs ? 'Logs · ' : 'Logs'),
                              // While loading, count and "lines" are one bar.
                              if (!readsLogs)
                                const TextSpan()
                              else if (loaded)
                                TextSpan(text: '${log.lines.length} lines')
                              else
                                const WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: CoolSkeleton(width: 56, height: 12),
                                ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        actions: [
                          ShadButton.ghost(
                            size: ShadButtonSize.sm,
                            enabled: loaded,
                            onPressed: loaded ? _openLogs : null,
                            leading: const Icon(
                              LucideIcons.maximize2,
                              size: 14,
                            ),
                            child: const Text('Open'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// Label, value and whether it is code, for the details table.
  /// The labels are fixed, so they show before the deployment is loaded.
  List<(String, String, bool)> _rows(ApplicationDeploymentQueue? deployment) {
    final commit = deployment?.commit ?? '';
    final flags = <String>[
      if (deployment?.forceRebuild ?? false) 'Force rebuild',
      if (deployment?.isWebhook ?? false) 'Webhook',
      if (deployment?.isApi ?? false) 'API',
      if (deployment?.restartOnly ?? false) 'Restart only',
      if (deployment?.onlyThisServer ?? false) 'Only this server',
      if (deployment?.rollback ?? false) 'Rollback',
    ];
    return [
      ('Application', deployment?.applicationName ?? '', false),
      ('Server', deployment?.serverName ?? '', false),
      ('Commit', commit.length > 12 ? commit.substring(0, 12) : commit, true),
      ('Image tag', deployment?.dockerRegistryImageTag ?? '', true),
      ('Process ID', deployment?.currentProcessId ?? '', true),
      ('Git type', deployment?.gitType ?? '', false),
      ('Triggered', flags.join(', '), false),
    ];
  }
}

/// Commit message and status, the first thing to read on a deployment.
class _DeploymentHeader extends StatelessWidget {
  const _DeploymentHeader({required this.deployment});

  /// Null when the page was opened without the list, e.g. from a push.
  final ApplicationDeploymentQueue? deployment;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final deployment = this.deployment;
    if (deployment == null) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: CoolSkeleton(width: 240, height: 22),
                ),
              ),
              SizedBox(width: 12),
              CoolSkeleton(width: 64, height: 14),
            ],
          ),
          SizedBox(height: 10),
          CoolSkeleton(width: 140, height: 12),
        ],
      );
    }
    final message = (deployment.commitMessage ?? '').trim();
    final created = deployment.createdAt ?? '';
    final meta = [
      deployment.applicationName ?? '',
      if (created.isNotEmpty) relativeTime(created),
    ].where((part) => part.isNotEmpty).join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                message.isEmpty ? 'No commit message' : message,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 20,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                  color: t.fg,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: CoolStatus.of(deployment.status ?? ''),
            ),
          ],
        ),
        if (meta.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(meta, style: TextStyle(fontSize: 13, color: t.fgFaint)),
        ],
      ],
    );
  }
}
