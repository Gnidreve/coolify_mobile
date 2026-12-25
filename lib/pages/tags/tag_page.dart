import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/token_permissions.dart';
import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/coolify_scope.dart';
import '../../components/record_dialog.dart';
import '../../components/record_loader.dart';
import '../../core/services/app_toast.dart';
import '../../design/coolify_widgets.dart';
import '../projects/application_details_page.dart';
import '../services/service_page.dart';
import 'tag_dialog.dart';

/// One tag: what has it, and deploying all of that at once.
class TagPage extends StatefulWidget {
  const TagPage({super.key, required this.tag});

  final ResourceTag tag;

  @override
  State<TagPage> createState() => _TagPageState();
}

class _TagPageState extends State<TagPage> {
  late ResourceTag _tag = widget.tag;
  bool _busy = false;
  final _loader = GlobalKey<RecordLoaderState<List<TaggedResource>>>();

  Future<List<TaggedResource>> _load(CoolifyApi api) async {
    // Applications are found by the name of the tag, which may have changed.
    final tag = (await api.listTags())
        .where((tag) => tag.uuid == _tag.uuid)
        .firstOrNull;
    if (tag == null) throw ApiException(404, 'This tag no longer exists.');
    final resources = await api.listTaggedResources(tag);
    if (mounted) setState(() => _tag = tag);
    return resources;
  }

  Future<void> _run(
    String failed,
    Future<void> Function(CoolifyApi api) action,
  ) async {
    setState(() => _busy = true);
    try {
      await action(await CoolifyScope.of(context).client());
    } catch (error) {
      if (mounted) {
        AppToast.error(context, apiErrorMessage(error), title: failed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _redeploy(List<TaggedResource> resources) async {
    final count = resources.length;
    if (!await confirmDestructive(
          context,
          title: 'Redeploy all resources with this tag?',
          description:
              '${count == 1 ? '1 resource' : '$count resources'} will be '
              'redeployed and can be unavailable meanwhile.',
          action: 'Redeploy all',
        ) ||
        !mounted) {
      return;
    }
    await _run('Redeploy failed', (api) async {
      // By UUID, not by tag: exactly what was shown and confirmed.
      final answer = await api.deployments.deployByTagOrUuid(
        uuid: [for (final resource in resources) resource.uuid].join(','),
      );
      if (!mounted) return;
      final refused = [
        for (final deployment
            in answer?.deployments ??
                const <DeployByTagOrUuid200ResponseDeploymentsInner>[])
          if (deployment.message?.startsWith('Unauthorized') ?? false)
            deployment.message!,
      ];
      if (refused.isEmpty) {
        AppToast.success(context, 'Mass deployment started.');
      } else {
        AppToast.error(
          context,
          refused.toSet().join('\n'),
          title: '${refused.length} of $count not deployed',
        );
      }
    });
  }

  Future<void> _rename() async {
    final done = await showDialog<String>(
      context: context,
      builder: (_) => TagDialog(tag: _tag),
    );
    if (done == null || !mounted) return;
    AppToast.success(context, done);
    await _loader.currentState?.reload();
  }

  Future<void> _delete() async {
    if (!await confirmDestructive(
          context,
          title: 'Delete ${_tag.name}?',
          description:
              'The tag is removed from all resources. The resources stay.',
          action: 'Delete tag',
        ) ||
        !mounted) {
      return;
    }
    await _run('Delete failed', (api) async {
      await api.deleteTag(_tag.uuid);
      if (!mounted) return;
      AppToast.success(context, '${_tag.name} deleted.');
      Navigator.of(context).pop();
    });
  }

  Future<void> _open(TaggedResource resource) async {
    final crumbs = ['Tags', _tag.name];
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => resource.kind == OwnerKind.application
            ? ApplicationDetailsPage(
                applicationUuid: resource.uuid,
                fallbackTitle: resource.name,
                parentCrumbs: crumbs,
              )
            : ServicePage(
                serviceUuid: resource.uuid,
                fallbackTitle: resource.name,
                parentCrumbs: crumbs,
              ),
      ),
    );
    await _loader.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    endDrawer: const AppSidebarDrawer(),
    appBar: const AppPageHeader(),
    body: SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CoolPageTitle(
            title: _tag.name,
            summary: 'Applications and services with this tag',
            trailing: NeedsPermission.write(
              child: ShadButton.outline(
                enabled: !_busy,
                onPressed: _rename,
                child: const Text('Rename'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          RecordLoader(
            key: _loader,
            load: _load,
            errorTitle: 'Could not load the resources',
            builder: (context, resources) => _resources(resources),
          ),
          const SizedBox(height: 16),
          CoolCard(
            title: 'Danger zone',
            child: Align(
              alignment: Alignment.centerLeft,
              child: NeedsPermission(
                const [TokenPermission.delete],
                child: ShadButton.destructive(
                  enabled: !_busy,
                  onPressed: _delete,
                  child: const Text('Delete tag'),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _resources(List<TaggedResource> resources) => CoolCard(
    title: 'Resources',
    actions: [
      if (resources.isNotEmpty)
        NeedsPermission(
          const [TokenPermission.deploy],
          child: ShadButton.outline(
            size: ShadButtonSize.sm,
            enabled: !_busy,
            onPressed: () => _redeploy(resources),
            leading: const Icon(LucideIcons.rotateCw, size: 14),
            child: const Text('Redeploy all'),
          ),
        ),
    ],
    flush: true,
    child: resources.isEmpty
        ? const CoolEmptyState(
            icon: LucideIcons.tag,
            title: 'No resources use this tag',
            description:
                'Add it under Tags in the configuration of an application or '
                'service.',
          )
        : Column(
            children: [
              for (final (i, resource) in resources.indexed)
                CoolListRow(
                  title: resource.name,
                  subtitle: resource.kind == OwnerKind.application
                      ? 'Application'
                      : 'Service',
                  trailing: CoolStatus.of(resource.status),
                  showDivider: i < resources.length - 1,
                  onTap: () => _open(resource),
                ),
            ],
          ),
  );
}
