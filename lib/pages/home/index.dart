import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/app_page_header.dart';
import '../../components/team_badge.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../core/services/app_shell_service.dart';
import '../dashboard/index.dart';
import '../keys_tokens/index.dart';
import '../projects/index.dart';
import '../servers/index.dart';
import '../notifications/index.dart';
import '../settings/index.dart';
import '../teams/index.dart';
import 'coming_soon_page.dart';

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
  final _projectsKey = GlobalKey<ProjectsPageState>();

  @override
  void initState() {
    super.initState();
    final shell = AppShellService.instance;
    shell.activeItemListenable.addListener(_handleActiveItem);
    shell.onThemeModeChanged = widget.onThemeModeChanged;
    shell.onLogout = widget.onLogout;
    shell.loadInstanceInfo();
  }

  @override
  void dispose() {
    final shell = AppShellService.instance;
    shell.activeItemListenable.removeListener(_handleActiveItem);
    shell.onThemeModeChanged = null;
    shell.onLogout = null;
    super.dispose();
  }

  void _handleActiveItem() {
    if (!mounted) return;
    setState(() => _active = AppShellService.instance.activeItem);
  }

  Widget _buildBody() => switch (_active) {
    AppSidebarItem.dashboard => const DashboardPage(),
    AppSidebarItem.projects => ProjectsPage(key: _projectsKey),
    AppSidebarItem.servers => const ServersPage(),
    AppSidebarItem.keysTokens => KeysTokensPage(key: _keysTokensKey),
    AppSidebarItem.team => const TeamsPage(),
    AppSidebarItem.notifications => const NotificationsPage(),
    AppSidebarItem.sources ||
    AppSidebarItem.destinations ||
    AppSidebarItem.s3Storage ||
    AppSidebarItem.sharedVariables ||
    AppSidebarItem.tags => ComingSoonPage(
      title: _active.label,
      icon: _active.icon,
    ),
    AppSidebarItem.settings => SettingsPage(
      onThemeModeChanged: widget.onThemeModeChanged,
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppPageHeader(
        crumbs: [_active.label],
        onSidebarPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
        actions: switch (_active) {
          AppSidebarItem.keysTokens => [
            IconButton(
              icon: const Icon(LucideIcons.plus),
              tooltip: 'Add private key',
              onPressed: () => _keysTokensKey.currentState?.openAdd(),
            ),
          ],
          AppSidebarItem.projects => [
            IconButton(
              icon: const Icon(LucideIcons.plus),
              tooltip: 'Add project',
              onPressed: () => _projectsKey.currentState?.openAdd(),
            ),
          ],
          AppSidebarItem.dashboard => const [TeamBadge()],
          _ => null,
        },
      ),
      endDrawer: const AppSidebarDrawer(),
      body: SafeArea(top: false, child: _buildBody()),
    );
  }
}
