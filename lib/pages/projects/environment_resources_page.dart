import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/resource_card.dart';
import '../../core/services/app_toast.dart';
import '../../core/services/coolify_client_service.dart';
import '../../core/utils/resource_status.dart';
import '../../components/state_views.dart';
import '../databases/index.dart';
import 'application_details_page.dart';
import 'create_environment_resource_page.dart';

class ProjectEnvironmentResourcesPage extends StatefulWidget {
  const ProjectEnvironmentResourcesPage({
    super.key,
    required this.projectName,
    required this.projectUuid,
    required this.environment,
  });

  final String projectName;
  final String projectUuid;
  final Environment environment;

  @override
  State<ProjectEnvironmentResourcesPage> createState() =>
      _ProjectEnvironmentResourcesPageState();
}

class _ProjectEnvironmentResourcesPageState
    extends State<ProjectEnvironmentResourcesPage> {
  bool _loading = true;
  String? _error;
  List<Application> _applications = const [];
  List<DatabaseResource> _databases = const [];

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
      final applications =
          await api.applications.listApplications() ?? const <Application>[];
      final databases = await api.listDatabases();
      final filtered = applications
          .where((item) => item.environmentId == widget.environment.id)
          .toList();
      final filteredDatabases = databases
          .where((item) => item.environmentId == widget.environment.id)
          .toList();
      if (!mounted) return;
      setState(() {
        _applications = filtered;
        _databases = filteredDatabases;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not load environment resources',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openApplication(Application application) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ApplicationDetailsPage(
          applicationUuid: application.uuidOrEmpty,
          fallbackTitle: application.displayName,
          parentCrumbs: [
            'Projects',
            widget.projectName,
            widget.environment.displayName,
          ],
        ),
      ),
    );
  }

  Future<void> _openCreateResource() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CreateEnvironmentResourcePage(
          projectUuid: widget.projectUuid,
          projectName: widget.projectName,
          environment: widget.environment,
        ),
      ),
    );
    if (changed == true) {
      _load();
    }
  }

  Future<void> _openDatabase(DatabaseResource database) async {
    final databaseContext = DatabaseContext(
      projectName: widget.projectName,
      projectUuid: widget.projectUuid,
      environmentUuid: widget.environment.uuid ?? '',
      environmentName: widget.environment.displayName,
    );

    final serviceType = DatabaseServiceType.fromApiValue(database.serviceType);

    final page = switch (serviceType) {
      DatabaseServiceType.postgresql => PostgreSqlDatabaseEditPage(
        context: databaseContext,
        databaseUuid: database.uuid,
      ),
      DatabaseServiceType.clickhouse => ClickHouseDatabaseEditPage(
        context: databaseContext,
        databaseUuid: database.uuid,
      ),
      DatabaseServiceType.dragonfly => DragonflyDatabaseEditPage(
        context: databaseContext,
        databaseUuid: database.uuid,
      ),
      DatabaseServiceType.redis => RedisDatabaseEditPage(
        context: databaseContext,
        databaseUuid: database.uuid,
      ),
      DatabaseServiceType.keydb => KeyDbDatabaseEditPage(
        context: databaseContext,
        databaseUuid: database.uuid,
      ),
      DatabaseServiceType.mariadb => MariaDbDatabaseEditPage(
        context: databaseContext,
        databaseUuid: database.uuid,
      ),
      DatabaseServiceType.mysql => MySqlDatabaseEditPage(
        context: databaseContext,
        databaseUuid: database.uuid,
      ),
      DatabaseServiceType.mongodb => MongoDbDatabaseEditPage(
        context: databaseContext,
        databaseUuid: database.uuid,
      ),
      DatabaseServiceType.sqlite => SqliteDatabaseEditPage(
        context: databaseContext,
        databaseUuid: database.uuid,
      ),
      _ => null,
    };

    if (page == null) {
      AppToast.info(
        context,
        'No dedicated editor exists yet for ${database.serviceType}.',
      );
      return;
    }

    final changed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => page));
    if (changed == true) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Scaffold(
      endDrawer: const AppSidebarDrawer(),
      appBar: AppPageHeader(
        crumbs: [
          'Projects',
          widget.projectName,
          widget.environment.displayName,
        ],
        actions: [
          IconButton(
            onPressed: _openCreateResource,
            icon: const Icon(LucideIcons.plus),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const LoadingStateView()
            : _error != null
            ? ErrorStateView(message: _error!, onRetry: _load)
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(widget.projectName, style: theme.textTheme.muted),
                  const SizedBox(height: 20),
                  const _EnvironmentSectionHeader(title: 'Applications'),
                  const SizedBox(height: 12),
                  if (_applications.isEmpty)
                    const _EmptyResourceHint(label: 'No applications found.')
                  else
                    ..._applications.map(
                      (application) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ResourceCard(
                          title: application.displayName,
                          subtitle: application.fqdnOrEmpty,
                          statusColor: resourceStatusColor(
                            application.statusOrEmpty,
                          ),
                          showChevron: false,
                          leading: ResourceCardAssetIcon(
                            assetDirectory: 'lib/assets/applications',
                            assetName: application.iconAssetName,
                          ),
                          onTap: () => _openApplication(application),
                        ),
                      ),
                    ),
                  const SizedBox(height: 28),
                  const _EnvironmentSectionHeader(title: 'Databases'),
                  const SizedBox(height: 12),
                  if (_databases.isEmpty)
                    const _EmptyResourceHint(label: 'No databases found.')
                  else
                    ..._databases.map(
                      (database) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ResourceCard(
                          title: database.name,
                          subtitle: database.description,
                          tertiary: database.serviceType,
                          statusColor: resourceStatusColor(database.status),
                          showChevron: false,
                          leading: ResourceCardAssetIcon(
                            assetDirectory: 'lib/assets/databases',
                            assetName: database.serviceType,
                          ),
                          onTap: () => _openDatabase(database),
                        ),
                      ),
                    ),
                  const SizedBox(height: 28),
                  const _EnvironmentSectionHeader(title: 'Services'),
                  const SizedBox(height: 12),
                  const ResourceCard(
                    title: 'Supabase Stack',
                    tertiary: 'Server: 72.60.182.93 / 2a02:4780:41:b917::1',
                    statusColor: Color(0xFFFACC15),
                    showChevron: false,
                  ),
                ],
              ),
      ),
    );
  }
}

class _EnvironmentSectionHeader extends StatelessWidget {
  const _EnvironmentSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: ShadTheme.of(
        context,
      ).textTheme.h3.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _EmptyResourceHint extends StatelessWidget {
  const _EmptyResourceHint({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(label, style: ShadTheme.of(context).textTheme.muted),
    );
  }
}
