import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../design/coolify_tokens.dart';
import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../core/services/app_toast.dart';
import '../../core/services/coolify_client_service.dart';
import '../../components/state_views.dart';
import '../../core/utils/deployment_logs.dart';
import '../../core/utils/relative_time.dart';
import 'deployment_log_sheet.dart';
import '../../design/coolify_widgets.dart';

class ApplicationDeploymentDetailsPage extends StatefulWidget {
  const ApplicationDeploymentDetailsPage({
    super.key,
    required this.deploymentUuid,
    this.parentCrumbs = const ['Deployments', 'Deployment'],
  });

  final String deploymentUuid;
  final List<String> parentCrumbs;

  @override
  State<ApplicationDeploymentDetailsPage> createState() =>
      _ApplicationDeploymentDetailsPageState();
}

class _ApplicationDeploymentDetailsPageState
    extends State<ApplicationDeploymentDetailsPage> {
  bool _loading = true;
  String? _error;
  ApplicationDeploymentQueue? _deployment;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyClientService.createClient();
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
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Loads the deployment again, the same call as the details, and hands
  /// its log to the open sheet.
  Future<String?> _reloadLogs() async {
    try {
      final api = await CoolifyClientService.createClient();
      final deployment = await api.deployments.getDeploymentByUuid(
        widget.deploymentUuid,
      );
      if (mounted) setState(() => _deployment = deployment);
      return deployment?.logs;
    } catch (error) {
      if (mounted) {
        AppToast.error(
          context,
          apiErrorMessage(error),
          title: 'Could not refresh logs',
        );
      }
      rethrow;
    }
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

  Future<void> _openLogs(bool running) => showDeploymentLogSheet(
    context,
    logs: _deployment?.logs,
    refresh: _reloadLogs,
    startAtEnd: running,
  );

  @override
  Widget build(BuildContext context) {
    final deployment = _deployment;
    final log = _parsedLog(deployment?.logs);
    final running = const {
      'queued',
      'in_progress',
    }.contains(deployment?.status?.toLowerCase());

    return Scaffold(
      endDrawer: const AppSidebarDrawer(),
      appBar: AppPageHeader(crumbs: widget.parentCrumbs),
      body: SafeArea(
        top: false,
        child: _loading
            ? const LoadingStateView()
            : _error != null
            ? ErrorStateView(message: _error!, onRetry: _load)
            : deployment == null
            ? const EmptyStateView(label: 'Deployment not found.')
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _DeploymentHeader(deployment: deployment),
                  const SizedBox(height: 20),
                  CoolCard(
                    title: 'Details',
                    flush: true,
                    child: Column(
                      children: [
                        for (final (i, row) in _rows(deployment).indexed)
                          CoolKeyValue(
                            label: row.$1,
                            value: row.$2,
                            mono: row.$3,
                            showDivider: i < _rows(deployment).length - 1,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // The whole log opens over the page; here only the end.
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _openLogs(running),
                    child: CoolLogView(
                      title: 'Logs · ${log.lines.length} lines',
                      lines: coolLogLines(
                        log.lines.skip(
                          log.lines.length > 4 ? log.lines.length - 4 : 0,
                        ),
                      ),
                      selectable: false,
                      emptyText: log.hiddenCount > 0
                          ? 'Only debug lines so far.'
                          : 'No logs available.',
                      actions: [
                        ShadButton.ghost(
                          size: ShadButtonSize.sm,
                          onPressed: () => _openLogs(running),
                          leading: const Icon(LucideIcons.maximize2, size: 14),
                          child: const Text('Open'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// Label, value and whether it is code, for the details table.
  List<(String, String, bool)> _rows(ApplicationDeploymentQueue deployment) {
    final commit = deployment.commit ?? '';
    final flags = <String>[
      if (deployment.forceRebuild ?? false) 'Force rebuild',
      if (deployment.isWebhook ?? false) 'Webhook',
      if (deployment.isApi ?? false) 'API',
      if (deployment.restartOnly ?? false) 'Restart only',
      if (deployment.onlyThisServer ?? false) 'Only this server',
      if (deployment.rollback ?? false) 'Rollback',
    ];
    return [
      ('Application', deployment.applicationName ?? '', false),
      ('Server', deployment.serverName ?? '', false),
      ('Commit', commit.length > 12 ? commit.substring(0, 12) : commit, true),
      ('Image tag', deployment.dockerRegistryImageTag ?? '', true),
      ('Process ID', deployment.currentProcessId ?? '', true),
      ('Git type', deployment.gitType ?? '', false),
      ('Triggered', flags.join(', '), false),
    ];
  }
}

/// Commit message and status, the first thing to read on a deployment.
class _DeploymentHeader extends StatelessWidget {
  const _DeploymentHeader({required this.deployment});

  final ApplicationDeploymentQueue deployment;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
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
