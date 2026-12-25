import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/token_permissions.dart';
import '../../api/coolify_api.dart';
import '../../components/record_dialog.dart';
import '../../components/record_loader.dart';
import '../../core/services/app_toast.dart';
import '../../design/coolify_widgets.dart';
import 'registry_dialog.dart';

/// The Docker registries each server is logged in to.
class RegistriesPage extends StatelessWidget {
  const RegistriesPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const CoolPageTitle(
        title: 'Docker Registries',
        summary: 'Registry logins on each server, used by deployments',
      ),
      const SizedBox(height: 20),
      NeedsPermissionArea(
        const [TokenPermission.readSensitive],
        title: 'Registries are locked',
        child: RecordLoader(
          load: (api) async =>
              await api.servers.listServers() ?? const <Server>[],
          errorTitle: 'Could not load the servers',
          builder: (context, servers) => servers.isEmpty
              ? const CoolCard(
                  child: CoolEmptyState(
                    icon: LucideIcons.server,
                    title: 'No servers yet',
                    description:
                        'Add a server to manage its Docker registry logins.',
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 24,
                  children: [
                    for (final server in servers) _ServerRegistries(server),
                  ],
                ),
        ),
      ),
    ],
  );
}

/// Loads by itself: Coolify asks the server over SSH, which takes a while and
/// can fail for one server alone.
class _ServerRegistries extends StatefulWidget {
  const _ServerRegistries(this.server);

  final Server server;

  @override
  State<_ServerRegistries> createState() => _ServerRegistriesState();
}

class _ServerRegistriesState extends State<_ServerRegistries> {
  final _loader = GlobalKey<RecordLoaderState<RegistryLogins>>();

  Future<void> _open([RegistryLogin? login]) async {
    final done = await showDialog<String>(
      context: context,
      builder: (_) => RegistryDialog(server: widget.server, login: login),
    );
    if (done == null || !mounted) return;
    AppToast.success(context, done);
    await _loader.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      Row(
        children: [
          Expanded(child: CoolFieldLabel(widget.server.name ?? '')),
          NeedsPermission(
            const [TokenPermission.write, TokenPermission.deploy],
            child: ShadButton.outline(
              size: ShadButtonSize.sm,
              onPressed: _open,
              child: const Text('Log in'),
            ),
          ),
        ],
      ),
      RecordLoader(
        key: _loader,
        load: (api) => api.listRegistryLogins(widget.server.uuid!),
        errorTitle: 'Could not load the registries',
        builder: (context, logins) {
          final registries = logins.registries;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              if (logins.error case final error?) HintText(error),
              if (registries.isNotEmpty || logins.error == null)
                CoolCard(
                  flush: true,
                  child: registries.isEmpty
                      ? const CoolEmptyState(
                          icon: LucideIcons.layers,
                          title: 'Not logged in to any registry',
                          description:
                              'No resource on this server uses a private '
                              'registry.',
                        )
                      : Column(
                          children: [
                            for (final (i, login) in registries.indexed)
                              CoolListRow(
                                leading: const CoolNavTile(
                                  icon: LucideIcons.layers,
                                ),
                                title: login.registry,
                                subtitle: _subtitle(login),
                                trailing: _status(
                                  login,
                                  isUnknown: logins.error != null,
                                ),
                                showDivider: i < registries.length - 1,
                                onTap: () => _open(login),
                              ),
                          ],
                        ),
                ),
            ],
          );
        },
      ),
    ],
  );

  String? _subtitle(RegistryLogin login) {
    final parts = [
      if (login.username.isNotEmpty) login.username,
      if (login.usedBy.isNotEmpty) 'Used by ${login.usedBy.join(', ')}',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  Widget _status(RegistryLogin login, {required bool isUnknown}) {
    final (label, tone) = switch (login) {
      _ when isUnknown => ('Unknown', CoolTone.neutral),
      RegistryLogin(isLoggedIn: false) => ('Not logged in', CoolTone.neutral),
      RegistryLogin(isCredentialHelper: true) => (
        'Credential helper',
        CoolTone.success,
      ),
      _ => ('Logged in', CoolTone.success),
    };
    return CoolStatus(label: label, tone: tone);
  }
}
