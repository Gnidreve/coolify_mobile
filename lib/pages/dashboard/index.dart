import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import '../../components/newer_server_hint.dart';
import '../../components/state_views.dart';
import '../../core/services/app_toast.dart';
import '../../components/coolify_scope.dart';
import '../../core/utils/relative_time.dart';
import '../projects/application_deployment_details_page.dart';

/// How many deployments to load of each application.
const _perApplication = 5;

/// How many rows to expect before anything is loaded.
const _skeletonCount = 5;

class _RecentDeployment {
  const _RecentDeployment(this.applicationName, this.deployment);

  final String applicationName;
  final ApplicationDeploymentQueue deployment;

  String get uuid => deployment.deploymentUuid ?? '';

  DateTime? get createdAt => DateTime.tryParse(deployment.createdAtOrEmpty);

  bool get isActive =>
      const {'in_progress', 'queued'}.contains(deployment.statusOrEmpty);

  /// Running and queued ones first, then the newest first.
  static int compare(_RecentDeployment a, _RecentDeployment b) {
    if (a.isActive != b.isActive) return a.isActive ? -1 : 1;
    final left = a.createdAt;
    final right = b.createdAt;
    if (left == null || right == null) {
      return (left == null ? 1 : 0) - (right == null ? 1 : 0);
    }
    return right.compareTo(left);
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _loading = true;

  /// Whether every application has answered once.
  bool _complete = false;
  String? _error;

  /// By deployment UUID. While loading it grows with every response.
  Map<String, _RecentDeployment> _found = {};

  /// Counts the loads, so that a response of an earlier one is dropped.
  int _load = 0;

  List<_RecentDeployment> get _recent =>
      _found.values.toList()..sort(_RecentDeployment.compare);

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  /// The API only lists *running* deployments globally (`GET /deployments`),
  /// so history is assembled from the per-application deployment lists. The
  /// running ones show after that one request; the history fills in below as
  /// each application answers. A reload keeps the old rows until it is done.
  Future<void> _refresh() async {
    final load = ++_load;
    bool isCurrent() => mounted && load == _load;
    setState(() {
      _loading = true;
      _error = null;
    });

    final fresh = <String, _RecentDeployment>{};
    void add(Iterable<_RecentDeployment> items, {bool isHistory = true}) {
      if (!isCurrent()) return;
      setState(() {
        for (final item in items) {
          // The history is asked for later, so what it says is newer.
          if (!isHistory && fresh.containsKey(item.uuid)) continue;
          fresh[item.uuid] = item;
          _found[item.uuid] = item;
        }
      });
    }

    try {
      final api = await CoolifyScope.of(context).client();

      Future<void> loadActive() async {
        try {
          final active = await api.listActiveDeployments();
          add([
            for (final d in active)
              _RecentDeployment(d.applicationName ?? 'Application', d),
          ], isHistory: false);
        } catch (_) {
          // The history has them too, only later.
        }
      }

      Future<void> loadHistory() async {
        final applications =
            await api.applications.listApplications() ?? const <Application>[];
        var failures = 0;
        await Future.wait(
          applications.map((application) async {
            try {
              final deployments = await api.listApplicationDeployments(
                application.uuidOrEmpty,
                take: _perApplication,
              );
              add([
                for (final d in deployments)
                  _RecentDeployment(application.displayName, d),
              ]);
            } catch (_) {
              failures++;
            }
          }),
        );
        if (applications.isNotEmpty && failures == applications.length) {
          throw ApiException(0, 'Could not load deployments.');
        }
      }

      await Future.wait([loadActive(), loadHistory()]);
      if (!isCurrent()) return;
      setState(() {
        _found = fresh;
        _complete = true;
      });
    } catch (error) {
      if (!mounted || !isCurrent()) return;
      setState(() => _error = apiErrorMessage(error));
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not load deployments',
      );
    } finally {
      if (isCurrent()) setState(() => _loading = false);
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
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final recent = _recent;
    if (_error != null && recent.isEmpty) {
      return ErrorStateView(message: _error!, onRetry: _refresh);
    }
    // One stays until the last application has answered, as more may come. A
    // reload has the old rows to show instead.
    final waiting = _loading && (!_complete || recent.isEmpty)
        ? max(1, _skeletonCount - recent.length)
        : 0;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const NewerServerHint(),
          const CoolPageTitle(
            title: 'Deployments',
            summary: 'Up to $_perApplication per application, newest first',
          ),
          const SizedBox(height: 16),
          if (recent.isEmpty && !_loading)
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
                  for (final (index, item) in recent.indexed)
                    CoolListRow(
                      key: ValueKey(item.uuid),
                      title: item.applicationName,
                      subtitle: item.deployment.commitMessageOrEmpty.isEmpty
                          ? 'No commit message'
                          : item.deployment.commitMessageOrEmpty,
                      meta: relativeTime(item.deployment.createdAtOrEmpty),
                      trailing: DeploymentStatusBadge(
                        status: item.deployment.statusOrEmpty,
                      ),
                      showDivider: index < recent.length + waiting - 1,
                      onTap: () => _openDeployment(item),
                    ),
                  for (var i = 0; i < waiting; i++)
                    _DeploymentSkeleton(showDivider: i < waiting - 1),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Takes the place of a deployment row. An invisible row gives it the height,
/// so nothing moves at any text size when the real one arrives.
class _DeploymentSkeleton extends StatelessWidget {
  const _DeploymentSkeleton({required this.showDivider});

  final bool showDivider;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Visibility.maintain(
        visible: false,
        child: ExcludeSemantics(
          child: CoolListRow(
            title: ' ',
            subtitle: ' ',
            meta: ' ',
            showDivider: showDivider,
          ),
        ),
      ),
      Positioned.fill(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            border: showDivider
                ? Border(
                    bottom: BorderSide(
                      color: CoolifyTokens.of(context).divider,
                    ),
                  )
                : null,
          ),
          child: const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CoolSkeleton(width: 120, height: 13),
                    SizedBox(height: 8),
                    CoolSkeleton(width: 200, height: 11),
                    SizedBox(height: 8),
                    CoolSkeleton(width: 64, height: 10),
                  ],
                ),
              ),
              SizedBox(width: 12),
              CoolSkeleton(width: 72, height: 12),
            ],
          ),
        ),
      ),
    ],
  );
}

class DeploymentStatusBadge extends StatelessWidget {
  const DeploymentStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) => CoolStatus.of(status);
}
