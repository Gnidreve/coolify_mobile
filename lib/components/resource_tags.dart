import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'token_permissions.dart';
import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import '../design/coolify_widgets.dart';
import 'coolify_scope.dart';
import 'record_dialog.dart';
import 'record_loader.dart';

typedef _Tags = ({List<ResourceTag> own, List<ResourceTag> available});

/// The tags of [owner]; every change is saved at once.
class ResourceTagsSection extends StatefulWidget {
  const ResourceTagsSection({super.key, required this.owner});

  final ResourceOwner owner;

  @override
  State<ResourceTagsSection> createState() => _ResourceTagsSectionState();
}

class _ResourceTagsSectionState extends State<ResourceTagsSection> {
  final _names = TextEditingController();
  final _loader = GlobalKey<RecordLoaderState<_Tags>>();
  bool _busy = false;

  @override
  void dispose() {
    _names.dispose();
    super.dispose();
  }

  Future<_Tags> _load(CoolifyApi api) async {
    final [own, all] = await Future.wait([
      api.listResourceTags(widget.owner),
      api.listTags(),
    ]);
    final uuids = {for (final tag in own) tag.uuid};
    return (
      own: own,
      available: [
        for (final tag in all)
          if (!uuids.contains(tag.uuid)) tag,
      ],
    );
  }

  Future<bool> _change(Future<void> Function(CoolifyApi api) send) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await send(await CoolifyScope.of(context).client());
      await _loader.currentState?.reload();
      return true;
    } catch (error) {
      if (mounted) {
        AppToast.error(
          context,
          apiErrorMessage(error),
          title: 'Could not change the tags',
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addTyped() async {
    final names = _names.text.split(RegExp(r'\s+'))
      ..removeWhere((name) => name.isEmpty);
    if (names.isEmpty) return;
    final added = await _change(
      (api) => api.addResourceTags(widget.owner, names),
    );
    if (added && mounted) _names.clear();
  }

  @override
  Widget build(BuildContext context) => RecordLoader(
    key: _loader,
    load: _load,
    errorTitle: 'Could not load the tags',
    builder: (context, tags) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CoolCard(
          title: 'Tags',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ShadInputFormField(
                id: 'tag_names',
                controller: _names,
                label: const Text('Tag names'),
                placeholder: const Text('production api customer-a'),
                autocorrect: false,
                enableSuggestions: false,
                onSubmitted: (_) => _addTyped(),
              ),
              const SizedBox(height: 8),
              const HintText(
                'Separate several names with spaces. A new name creates a tag '
                'for the team.',
              ),
              const SizedBox(height: 12),
              NeedsPermission.write(
                child: ShadButton(
                  key: const Key('tags-add'),
                  enabled: !_busy,
                  onPressed: _addTyped,
                  leading: const Icon(LucideIcons.plus, size: 16),
                  child: const Text('Add tags'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CoolCard(
          title: 'Assigned tags',
          flush: true,
          child: tags.own.isEmpty
              ? const CoolEmptyState(
                  icon: LucideIcons.tag,
                  title: 'No tags assigned',
                )
              : Column(
                  children: [
                    for (final (i, tag) in tags.own.indexed)
                      CoolListRow(
                        title: tag.name,
                        trailing: NeedsPermission(
                          const [TokenPermission.delete],
                          child: ShadButton.outline(
                            key: Key('tag-remove-${tag.name}'),
                            size: ShadButtonSize.sm,
                            enabled: !_busy,
                            onPressed: () => _change(
                              (api) =>
                                  api.removeResourceTag(widget.owner, tag.uuid),
                            ),
                            child: const Text('Remove'),
                          ),
                        ),
                        showDivider: i < tags.own.length - 1,
                      ),
                  ],
                ),
        ),
        if (tags.available.isNotEmpty) ...[
          const SizedBox(height: 16),
          CoolCard(
            title: 'Available tags',
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final tag in tags.available)
                  NeedsPermission.write(
                    child: ShadButton.outline(
                      size: ShadButtonSize.sm,
                      enabled: !_busy,
                      onPressed: () => _change(
                        (api) => api.addResourceTags(widget.owner, [tag.name]),
                      ),
                      leading: const Icon(LucideIcons.plus, size: 14),
                      child: Text(tag.name),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
