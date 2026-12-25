import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/record_list_page.dart';
import '../../design/coolify_widgets.dart';
import 'source_dialog.dart';

/// The Git providers that applications are deployed from.
class SourcesPage extends StatelessWidget {
  const SourcesPage({super.key});

  @override
  Widget build(BuildContext context) => RecordListPage<GitSource>(
    title: 'Sources',
    summary: 'Git providers your applications are deployed from',
    addLabel: 'New source',
    icon: LucideIcons.gitBranch,
    emptyTitle: 'No sources yet',
    emptyDescription:
        'Connect a Git provider to deploy applications directly from your '
        'repositories.',
    errorTitle: 'Could not load the sources',
    load: (api) => api.listSources(),
    row: (source) => (
      title: source.name,
      subtitle: [
        source.provider.label,
        if (source.owner.isNotEmpty) source.owner,
      ].join(' · '),
      status: switch (source.isConnected) {
        true => const CoolStatus(label: 'Connected', tone: CoolTone.success),
        false => const CoolStatus(
          label: 'Setup incomplete',
          tone: CoolTone.warning,
        ),
        null => null,
      },
    ),
    dialog: (source) =>
        source == null ? const NewSourceDialog() : SourceDialog(source: source),
  );
}
