import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/coolify_primary_button.dart';
import '../../components/record_loader.dart';
import '../../core/services/app_toast.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import 'tag_dialog.dart';
import 'tag_page.dart';

/// The tags of the team.
class TagsPage extends StatefulWidget {
  const TagsPage({super.key});

  @override
  State<TagsPage> createState() => _TagsPageState();
}

class _TagsPageState extends State<TagsPage> {
  final _loader = GlobalKey<RecordLoaderState<List<ResourceTag>>>();

  Future<void> _add() async {
    final done = await showDialog<String>(
      context: context,
      builder: (_) => const TagDialog(),
    );
    if (done == null || !mounted) return;
    AppToast.success(context, done);
    await _loader.currentState?.reload();
  }

  Future<void> _open(ResourceTag tag) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => TagPage(tag: tag)));
    // It may have been renamed or deleted.
    await _loader.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      CoolPageTitle(
        title: 'Tags',
        summary: 'Group applications and services for bulk deploys',
        trailing: CoolifyPrimaryButton(label: 'New tag', onPressed: _add),
      ),
      const SizedBox(height: 20),
      RecordLoader(
        key: _loader,
        load: (api) => api.listTags(),
        errorTitle: 'Could not load the tags',
        builder: (context, tags) => CoolCard(
          flush: true,
          child: tags.isEmpty
              ? const CoolEmptyState(
                  icon: LucideIcons.tag,
                  title: 'No tags yet',
                  description:
                      'Create a tag, then add it to resources in their '
                      'configuration to group related deployments.',
                )
              : Column(
                  children: [
                    for (final (i, tag) in tags.indexed)
                      CoolListRow(
                        leading: const CoolNavTile(icon: LucideIcons.tag),
                        title: tag.name,
                        trailing: Icon(
                          LucideIcons.chevronRight,
                          size: 16,
                          color: CoolifyTokens.of(context).fgFaint,
                        ),
                        showDivider: i < tags.length - 1,
                        onTap: () => _open(tag),
                      ),
                  ],
                ),
        ),
      ),
    ],
  );
}
