import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../design/coolify_widgets.dart';
import '../../components/newer_server_hint.dart';
import '../../components/state_views.dart';
import '../../core/services/app_toast.dart';
import '../../components/coolify_scope.dart';
import '../../core/utils/relative_time.dart';
import '../projects/application_deployment_details_page.dart';

/// Number of deployments listed on the dashboard (matches the Coolify web UI).
const _recentDeploymentCount = 5;

class _RecentDeployment {
  const _RecentDeployment(this.applicationName, this.deployment);

  final String applicationName;
  final ApplicationDeploymentQueue deployment;

  DateTime? get createdAt => DateTime.tryParse(deployment.createdAtOrEmpty);
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _loading = true;
  String? _error;
  List<_RecentDeployment> _recent = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// The API only lists *running* deployments globally (`GET /deployments`),
  /// so history is assembled from the per-application deployment lists.
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyScope.of(context).client();
      final applications =
          await api.applications.listApplications() ?? const <Application>[];

      var failures = 0;
      final perApplication = await Future.wait(
        applications.map((application) async {
          try {
            final deployments = await api.listApplicationDeployments(
              application.uuidOrEmpty,
              take: _recentDeploymentCount,
            );
            return deployments
                .map((d) => _RecentDeployment(application.displayName, d))
                .toList();
          } catch (_) {
            failures++;
            return const <_RecentDeployment>[];
          }
        }),
      );

      if (applications.isNotEmpty && failures == applications.length) {
        throw ApiException(0, 'Could not load deployments.');
      }

      final recent = perApplication.expand((list) => list).toList()
        ..sort((a, b) {
          final left = a.createdAt;
          final right = b.createdAt;
          if (left == null || right == null) return 0;
          return right.compareTo(left);
        });

      if (!mounted) return;
      setState(() => _recent = recent.take(_recentDeploymentCount).toList());
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not load deployments',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openDeployment(_RecentDeployment item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ApplicationDeploymentDetailsPage(
          deploymentUuid: item.deployment.deploymentUuid ?? '',
          parentCrumbs: const ['Dashboard', 'Deployment'],
          initial: item.deployment,
        ),
      ),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingStateView();
    if (_error != null) {
      return ErrorStateView(message: _error!, onRetry: _load);
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const NewerServerHint(),
          const CoolPageTitle(
            title: 'Deployments',
            summary: 'Most recent deployments',
          ),
          const SizedBox(height: 16),
          if (_recent.isEmpty)
            const CoolCard(
              child: CoolEmptyState(
                icon: LucideIcons.rocket,
                title: 'No deployments yet',
                description: 'Deployments of your applications show up here.',
              ),
            )
          else
            CoolWell(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (index, item) in _recent.indexed)
                    CoolListRow(
                      title: item.applicationName,
                      subtitle: item.deployment.commitMessageOrEmpty.isEmpty
                          ? 'No commit message'
                          : item.deployment.commitMessageOrEmpty,
                      meta: relativeTime(item.deployment.createdAtOrEmpty),
                      trailing: DeploymentStatusBadge(
                        status: item.deployment.statusOrEmpty,
                      ),
                      showDivider: index < _recent.length - 1,
                      onTap: () => _openDeployment(item),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class DeploymentStatusBadge extends StatelessWidget {
  const DeploymentStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) => CoolStatus.of(status);
}
