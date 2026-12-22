import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/application_action_menu_button.dart';
import '../../core/services/app_toast.dart';
import '../../components/coolify_scope.dart';
import '../../components/environment_variables.dart';
import '../../components/scheduled_tasks.dart';
import '../../components/storages.dart';
import '../../core/utils/compose_domains.dart';
import '../../components/state_views.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import 'application_config_advanced_page.dart';
import 'application_config_limits_page.dart';
import 'application_config_danger_zone_page.dart';
import 'application_config_general_page.dart';
import 'application_config_git_page.dart';
import 'application_config_healthchecks_page.dart';
import 'application_config_schema.dart';
import 'application_config_webhooks_page.dart';
import 'application_deployments_page.dart';
import 'application_logs_page.dart';

class ApplicationDetailsPage extends StatefulWidget {
  const ApplicationDetailsPage({
    super.key,
    required this.applicationUuid,
    required this.fallbackTitle,
    this.parentCrumbs = const [],
  });

  final String applicationUuid;
  final String fallbackTitle;

  /// Breadcrumb labels for all ancestor pages, e.g. ['Projects', 'My Project', 'production'].
  final List<String> parentCrumbs;

  @override
  State<ApplicationDetailsPage> createState() => _ApplicationDetailsPageState();
}

class _ApplicationDetailsPageState extends State<ApplicationDetailsPage> {
  bool _loading = true;
  String? _error;
  ApplicationDetails? _application;
  String _topTab = 'Config';
  String _section = 'General';

  static const _topTabs = <String>['Config', 'Deployments', 'Logs'];

  /// The sections that apply, as in Coolify's sidebar.
  static List<String> _sectionsOf(ApplicationDetails application) {
    final build = ApplicationBuild.of(application.raw);
    return [
      'General',
      'Advanced',
      'Environment Variables',
      'Storage',
      'Scheduled Tasks',
      if (!build.isCompose) 'Resource Limits',
      if (build.isGit) ...['Git', 'Webhooks'],
      if (!build.isCompose) 'Health Checks',
      'Danger Zone',
    ];
  }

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
      final api = await CoolifyScope.of(context).client();
      final application = await api.getApplicationDetails(
        widget.applicationUuid,
      );
      if (!mounted) return;
      setState(() => _application = application);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not load application',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final application = _application;

    return Scaffold(
      endDrawer: const AppSidebarDrawer(),
      appBar: AppPageHeader(
        crumbs: [
          ...widget.parentCrumbs,
          application?.name ?? widget.fallbackTitle,
        ],
        actions: application == null
            ? null
            : [
                ApplicationActionMenuButton(
                  applicationUuid: application.uuid,
                  applicationName: application.name,
                  status: application.application.statusOrEmpty,
                  buildPack: application.application.buildPackName,
                  onActionCompleted: _load,
                ),
                const SizedBox(width: 8),
              ],
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const LoadingStateView()
            : _error != null
            ? ErrorStateView(message: _error!, onRetry: _load)
            : application == null
            ? const EmptyStateView(label: 'Application not found.')
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _ApplicationHeader(application: application),
                  const SizedBox(height: 16),
                  ShadTabs<String>(
                    value: _topTab,
                    onChanged: (value) => setState(() => _topTab = value),
                    tabs: _topTabs
                        .map(
                          (tab) => ShadTab(
                            value: tab,
                            content: const SizedBox.shrink(),
                            child: CoolTabLabel(tab),
                          ),
                        )
                        .toList(),
                  ),
                  if (_topTab == 'Config') ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ShadSelect<String>(
                        initialValue: _section,
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _section = value);
                        },
                        options: _sectionsOf(application)
                            .map(
                              (option) => ShadOption(
                                value: option,
                                child: Text(option),
                              ),
                            )
                            .toList(),
                        selectedOptionBuilder: (context, value) => Text(value),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _buildContent(application),
                ],
              ),
      ),
    );
  }

  void _handleApplicationUpdated(ApplicationDetails application) {
    setState(() => _application = application);
  }

  Widget _buildContent(ApplicationDetails application) {
    switch (_topTab) {
      case 'Deployments':
        return ApplicationDeploymentsPage(
          application: application,
          parentCrumbs: [...widget.parentCrumbs, application.name],
        );
      case 'Logs':
        return ApplicationLogsPage(
          applicationUuid: application.uuid,
          applicationName: application.name,
        );
      case 'Config':
      default:
        switch (_section) {
          case 'Environment Variables':
            return EnvironmentVariablesSection(
              owner: (kind: OwnerKind.application, uuid: application.uuid),
            );
          case 'Storage':
            final build = ApplicationBuild.of(application.raw);
            return StoragesSection(
              owner: (kind: OwnerKind.application, uuid: application.uuid),
              fromCompose: build.isCompose,
              hasPreviews: build.isGit,
            );
          case 'Scheduled Tasks':
            return ScheduledTasksSection(
              owner: (kind: OwnerKind.application, uuid: application.uuid),
              containers: ApplicationBuild.of(application.raw).isCompose
                  ? composeServiceNames(application.raw)
                  : null,
              parentCrumbs: [...widget.parentCrumbs, application.name],
            );
          case 'Git':
            return ApplicationConfigGitPage(
              application: application,
              onUpdated: _handleApplicationUpdated,
            );
          case 'Webhooks':
            return ApplicationConfigWebhooksPage(
              application: application,
              onUpdated: _handleApplicationUpdated,
            );
          case 'Health Checks':
            return ApplicationConfigHealthchecksPage(
              application: application,
              onUpdated: _handleApplicationUpdated,
            );
          case 'Advanced':
            return ApplicationConfigAdvancedPage(
              application: application,
              onUpdated: _handleApplicationUpdated,
            );
          case 'Resource Limits':
            return ApplicationConfigLimitsPage(
              application: application,
              onUpdated: _handleApplicationUpdated,
            );
          case 'Danger Zone':
            return ApplicationConfigDangerZonePage(
              application: application,
              onDeleted: () => Navigator.of(context).pop(true),
            );
          case 'General':
          default:
            return ApplicationConfigGeneralPage(
              application: application,
              onUpdated: _handleApplicationUpdated,
            );
        }
    }
  }
}

/// Name, status and where the application lives, above the tabs.
class _ApplicationHeader extends StatelessWidget {
  const _ApplicationHeader({required this.application});

  final ApplicationDetails application;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final app = application.application;
    final domains = app.fqdnOrEmpty
        .split(',')
        .map((d) => d.trim())
        .where((d) => d.isNotEmpty)
        .toList();
    final repository = app.gitRepository ?? '';
    final branch = app.gitBranch ?? '';
    final source = repository.isEmpty
        ? ''
        : branch.isEmpty
        ? repository
        : '$repository · $branch';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                application.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.4,
                  color: t.fg,
                ),
              ),
            ),
            if (app.statusOrEmpty.isNotEmpty) ...[
              const SizedBox(width: 12),
              CoolStatus.of(app.statusOrEmpty),
            ],
          ],
        ),
        for (final line in [...domains.take(2), source])
          if (line.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                line,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: t.fgFaint),
              ),
            ),
      ],
    );
  }
}
