import 'package:flutter/material.dart';

import '../../components/app_page_header.dart';
import '../../components/team_badge.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/coolify_scope.dart';
import '../../core/services/app_shell_service.dart';
import '../app_settings/index.dart';
import '../dashboard/index.dart';
import '../destinations/index.dart';
import '../integrations/index.dart';
import '../backup_storages/index.dart';
import '../keys_tokens/index.dart';
import '../projects/index.dart';
import '../registries/index.dart';
import '../servers/index.dart';
import '../notifications/index.dart';
import '../settings/index.dart';
import '../shared_variables/index.dart';
import '../sources/index.dart';
import '../tags/index.dart';
import '../teams/index.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.onThemeModeChanged,
    required this.onLogout,
  });

  final ValueChanged<ThemeMode> onThemeModeChanged;
  final Future<void> Function() onLogout;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late AppSidebarItem _active = AppShellService.instance.activeItem;
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _keysTokensKey = GlobalKey<KeysTokensPageState>();

  @override
  void initState() {
    super.initState();
    final shell = AppShellService.instance;
    shell.activeItemListenable.addListener(_handleActiveItem);
    shell.loadInstanceInfo(CoolifyScope.of(context));
  }

  @override
  void dispose() {
    final shell = AppShellService.instance;
    shell.activeItemListenable.removeListener(_handleActiveItem);
    super.dispose();
  }

  void _handleActiveItem() {
    if (!mounted) return;
    setState(() => _active = AppShellService.instance.activeItem);
  }

  Widget _buildBody() => switch (_active) {
    AppSidebarItem.dashboard => const DashboardPage(),
    AppSidebarItem.projects => const ProjectsPage(),
    AppSidebarItem.servers => const ServersPage(),
    AppSidebarItem.keysTokens => KeysTokensPage(key: _keysTokensKey),
    AppSidebarItem.notifications => const NotificationsPage(),
    AppSidebarItem.s3Storage => const BackupStoragesPage(),
    AppSidebarItem.integrations => const IntegrationsPage(),
    AppSidebarItem.sources => const SourcesPage(),
    AppSidebarItem.destinations => const DestinationsPage(),
    AppSidebarItem.registries => const RegistriesPage(),
    AppSidebarItem.team => const TeamPage(),
    AppSidebarItem.sharedVariables => const SharedVariablesPage(),
    AppSidebarItem.tags => const TagsPage(),
    AppSidebarItem.settings => const SettingsPage(),
    AppSidebarItem.appSettings => AppSettingsPage(
      onThemeModeChanged: widget.onThemeModeChanged,
      onLogout: widget.onLogout,
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppPageHeader(
        onSidebarPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
        actions: switch (_active) {
          AppSidebarItem.dashboard => const [TeamBadge()],
          _ => null,
        },
      ),
      endDrawer: const AppSidebarDrawer(),
      body: SafeArea(top: false, child: _buildBody()),
    );
  }
}
