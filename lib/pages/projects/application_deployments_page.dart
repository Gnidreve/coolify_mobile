import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../core/services/app_toast.dart';
import '../../core/services/coolify_client_service.dart';
import '../../core/utils/relative_time.dart';
import '../../design/coolify_widgets.dart';
import '../../components/state_views.dart';
import 'application_deployment_details_page.dart';

class ApplicationDeploymentsPage extends StatefulWidget {
  const ApplicationDeploymentsPage({
    super.key,
    required this.application,
    this.parentCrumbs = const [],
  });

  final ApplicationDetails application;
  final List<String> parentCrumbs;

  @override
  State<ApplicationDeploymentsPage> createState() =>
      _ApplicationDeploymentsPageState();
}

class _ApplicationDeploymentsPageState
    extends State<ApplicationDeploymentsPage> {
  bool _loading = true;
  String? _error;
  List<ApplicationDeploymentQueue> _deployments = const [];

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
      final deployments = await api.listApplicationDeployments(
        widget.application.uuid,
      );
      if (!mounted) return;
      setState(() => _deployments = deployments);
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

  Future<void> _openDeployment(ApplicationDeploymentQueue deployment) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ApplicationDeploymentDetailsPage(
          deploymentUuid: deployment.deploymentUuid ?? '',
          parentCrumbs: [...widget.parentCrumbs, 'Deployment'],
          initial: deployment,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingStateView();
    if (_error != null) {
      return ErrorStateView(message: _error!, onRetry: _load);
    }

    if (_deployments.isEmpty) {
      return CoolCard(
        title: 'Deployments',
        actions: [_refreshButton()],
        child: const CoolEmptyState(
          icon: LucideIcons.rocket,
          title: 'No deployments yet',
          description: 'Deploy the application to see its history here.',
        ),
      );
    }

    return CoolCard(
      title: 'Deployments',
      actions: [_refreshButton()],
      flush: true,
      child: Column(
        children: [
          for (final (i, deployment) in _deployments.indexed)
            CoolListRow(
              title: deployment.commitMessageOrEmpty.isEmpty
                  ? 'No commit message'
                  : deployment.commitMessageOrEmpty,
              subtitle: [
                deployment.serverName ?? '',
                if ((deployment.createdAt ?? '').isNotEmpty)
                  relativeTime(deployment.createdAt!),
              ].where((part) => part.isNotEmpty).join(' · '),
              trailing: CoolStatus.of(deployment.statusOrEmpty),
              showDivider: i < _deployments.length - 1,
              onTap: () => _openDeployment(deployment),
            ),
        ],
      ),
    );
  }

  Widget _refreshButton() => ShadButton.ghost(
    size: ShadButtonSize.sm,
    onPressed: _load,
    child: const Icon(LucideIcons.refreshCw, size: 15),
  );
}
