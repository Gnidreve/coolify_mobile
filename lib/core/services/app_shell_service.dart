import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import 'coolify_connection.dart';

/// Sidebar groups, mirroring the navigation of the Coolify web UI.
enum AppSidebarGroup { workspace, infrastructure, manage }

extension AppSidebarGroupX on AppSidebarGroup {
  /// The first group has no heading, as in Coolify.
  String? get label => switch (this) {
    AppSidebarGroup.workspace => null,
    AppSidebarGroup.infrastructure => 'Infrastructure',
    AppSidebarGroup.manage => 'Manage',
  };
}

enum AppSidebarItem {
  dashboard,
  projects,
  servers,
  integrations,
  sources,
  destinations,
  registries,
  s3Storage,
  sharedVariables,
  team,
  notifications,
  keysTokens,
  tags,
  settings,

  /// Of this app, not of the instance; opened from the cogwheel.
  appSettings,
}

extension AppSidebarItemX on AppSidebarItem {
  String get label => switch (this) {
    AppSidebarItem.dashboard => 'Dashboard',
    AppSidebarItem.projects => 'Projects',
    AppSidebarItem.servers => 'Servers',
    AppSidebarItem.integrations => 'Integrations',
    AppSidebarItem.sources => 'Sources',
    AppSidebarItem.destinations => 'Destinations',
    AppSidebarItem.registries => 'Registries',
    AppSidebarItem.s3Storage => 'Storage',
    AppSidebarItem.sharedVariables => 'Shared Variables',
    AppSidebarItem.team => 'Team',
    AppSidebarItem.notifications => 'Notifications',
    AppSidebarItem.keysTokens => 'Keys & Tokens',
    AppSidebarItem.tags => 'Tags',
    AppSidebarItem.settings => 'Settings',
    AppSidebarItem.appSettings => 'App settings',
  };

  /// Null for an item that is not in the list.
  AppSidebarGroup? get group => switch (this) {
    AppSidebarItem.dashboard ||
    AppSidebarItem.projects => AppSidebarGroup.workspace,
    AppSidebarItem.servers ||
    AppSidebarItem.integrations ||
    AppSidebarItem.sources ||
    AppSidebarItem.destinations ||
    AppSidebarItem.registries ||
    AppSidebarItem.s3Storage ||
    AppSidebarItem.sharedVariables => AppSidebarGroup.infrastructure,
    AppSidebarItem.team ||
    AppSidebarItem.notifications ||
    AppSidebarItem.keysTokens ||
    AppSidebarItem.tags ||
    AppSidebarItem.settings => AppSidebarGroup.manage,
    AppSidebarItem.appSettings => null,
  };

  /// The item whose second sidebar level lists this one; null on the first.
  AppSidebarItem? get parent => switch (this) {
    AppSidebarItem.sources ||
    AppSidebarItem.destinations ||
    AppSidebarItem.registries ||
    AppSidebarItem.s3Storage => AppSidebarItem.integrations,
    _ => null,
  };

  /// Items that open a second sidebar level instead of a page: the channels
  /// of Notifications, or the items with this [parent].
  bool get hasChildren =>
      this == AppSidebarItem.notifications ||
      this == AppSidebarItem.integrations;

  IconData get icon => switch (this) {
    AppSidebarItem.dashboard => LucideIcons.house,
    AppSidebarItem.projects => LucideIcons.layoutGrid,
    AppSidebarItem.servers => LucideIcons.server,
    AppSidebarItem.integrations => LucideIcons.link,
    AppSidebarItem.sources => LucideIcons.gitBranch,
    AppSidebarItem.destinations => LucideIcons.route,
    AppSidebarItem.registries => LucideIcons.layers,
    AppSidebarItem.s3Storage => LucideIcons.package,
    AppSidebarItem.sharedVariables => LucideIcons.share2,
    AppSidebarItem.team => LucideIcons.users,
    AppSidebarItem.notifications => LucideIcons.bell,
    AppSidebarItem.keysTokens => LucideIcons.keyRound,
    AppSidebarItem.tags => LucideIcons.tag,
    AppSidebarItem.settings ||
    AppSidebarItem.appSettings => LucideIcons.settings,
  };
}

/// Facts about the connected instance shown in the sidebar.
class InstanceInfo {
  const InstanceInfo({this.server, this.teamName, this.isLoadingTeam = false});

  final CoolifyServer? server;
  final String? teamName;

  /// Whether [teamName] is on its way.
  final bool isLoadingTeam;
}

class AppShellService {
  AppShellService._();

  static final AppShellService instance = AppShellService._();

  final ValueNotifier<AppSidebarItem> _activeItem = ValueNotifier(
    AppSidebarItem.dashboard,
  );
  final ValueNotifier<InstanceInfo> _instanceInfo = ValueNotifier(
    const InstanceInfo(),
  );

  ValueListenable<AppSidebarItem> get activeItemListenable => _activeItem;

  ValueListenable<InstanceInfo> get instanceInfoListenable => _instanceInfo;

  @visibleForTesting
  set instanceInfo(InstanceInfo info) => _instanceInfo.value = info;

  AppSidebarItem get activeItem => _activeItem.value;

  void setActiveItem(AppSidebarItem item) {
    if (_activeItem.value == item) return;
    _activeItem.value = item;
  }

  void showServer(CoolifyServer server) => _instanceInfo.value = InstanceInfo(
    server: server,
    teamName: _instanceInfo.value.teamName,
  );

  /// Shows the version of the instance and loads the name of the team.
  Future<void> loadInstanceInfo(CoolifyConnection connection) async {
    final CoolifyApi api;
    try {
      api = await connection.client();
    } catch (_) {
      return;
    }

    final known = _instanceInfo.value.teamName;
    _instanceInfo.value = InstanceInfo(
      server: api.server,
      teamName: known,
      isLoadingTeam: known == null,
    );
    try {
      final team = await api.teams.getTokenTeam();
      _instanceInfo.value = InstanceInfo(
        server: api.server,
        teamName: team?.name,
      );
    } catch (_) {
      // The sidebar does without the name.
      showServer(api.server);
    }
  }
}
