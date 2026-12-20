import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  bool _refreshingLogs = false;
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

  Future<void> _refreshLogs() async {
    if (_refreshingLogs) return;
    setState(() => _refreshingLogs = true);
    try {
      final api = await CoolifyClientService.createClient();
      final deployment = await api.deployments.getDeploymentByUuid(
        widget.deploymentUuid,
      );
      if (!mounted) return;
      setState(() => _deployment = deployment);
    } catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not refresh logs',
      );
    } finally {
      if (mounted) setState(() => _refreshingLogs = false);
    }
  }

  /// Debug lines (`hidden` in Coolify), off as in the web UI by default.
  bool _showDebug = false;

  List<CoolLogLine> _logLines(DeploymentLog log) => [
    for (final line in log.lines)
      CoolLogLine(
        line.text,
        time: formatLogTime(line.timestamp),
        bold: line.command,
        tone: line.stderr
            ? CoolLogTone.error
            : line.type == 'warning'
            ? CoolLogTone.warning
            : line.hidden
            ? CoolLogTone.debug
            : CoolLogTone.normal,
      ),
  ];

  /// Parsed once per log and debug setting, not on every rebuild.
  (String?, bool, DeploymentLog)? _logCache;

  DeploymentLog _parsedLog(String? raw) {
    final cache = _logCache;
    if (cache != null && cache.$1 == raw && cache.$2 == _showDebug) {
      return cache.$3;
    }
    final log = parseDeploymentLogs(raw, includeHidden: _showDebug);
    _logCache = (raw, _showDebug, log);
    return log;
  }

  Future<void> _copyLogs(DeploymentLog log) async {
    await Clipboard.setData(ClipboardData(text: deploymentLogText(log.lines)));
    if (!mounted) return;
    AppToast.success(context, 'Logs copied.');
  }

  @override
  Widget build(BuildContext context) {
    final deployment = _deployment;
    final log = _parsedLog(deployment?.logs);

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
                  CoolLogView(
                    title: 'Logs',
                    lines: _logLines(log),
                    emptyText: log.hiddenCount > 0
                        ? 'Only debug lines so far.'
                        : 'No logs available.',
                    actions: [
                      if (log.hiddenCount > 0 || _showDebug)
                        ShadButton.ghost(
                          size: ShadButtonSize.sm,
                          onPressed: () =>
                              setState(() => _showDebug = !_showDebug),
                          leading: Icon(
                            _showDebug ? LucideIcons.bugOff : LucideIcons.bug,
                            size: 15,
                          ),
                          child: Text(_showDebug ? 'Hide debug' : 'Debug'),
                        ),
                      ShadButton.ghost(
                        size: ShadButtonSize.sm,
                        enabled: log.lines.isNotEmpty,
                        onPressed: log.lines.isEmpty
                            ? null
                            : () => _copyLogs(log),
                        child: const Icon(LucideIcons.copy, size: 15),
                      ),
                      _refreshingLogs
                          ? const Padding(
                              padding: EdgeInsets.all(10),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : ShadButton.ghost(
                              size: ShadButtonSize.sm,
                              onPressed: _refreshLogs,
                              child: const Icon(
                                LucideIcons.refreshCw,
                                size: 15,
                              ),
                            ),
                    ],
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
