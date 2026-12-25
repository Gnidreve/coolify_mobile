import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/record_list_page.dart';
import 'integration_dialog.dart';

/// "Integrations" in the sidebar: the tokens of DNS providers and secret
/// managers.
class IntegrationsPage extends StatelessWidget {
  const IntegrationsPage({super.key});

  @override
  Widget build(BuildContext context) => RecordListPage<ProviderToken>(
    title: 'Integration tokens',
    summary: 'Credentials for DNS providers and secret managers',
    addLabel: 'New token',
    icon: LucideIcons.link,
    emptyTitle: 'No integration tokens',
    emptyDescription:
        'Add a provider token to connect a third-party integration.',
    errorTitle: 'Could not load the integration tokens',
    load: (api) => api.listIntegrationTokens(),
    row: (token) => (
      title: token.name,
      subtitle: [
        token.providerLabel,
        if (token.provider == IntegrationProvider.cloudflare)
          token.domains == 1 ? '1 domain' : '${token.domains} domains',
      ].join(' · '),
      status: null,
    ),
    dialog: (token) => IntegrationDialog(token: token),
  );
}
