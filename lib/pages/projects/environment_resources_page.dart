import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/resource_icon_tile.dart';
import '../../core/services/app_toast.dart';
import '../../core/services/coolify_client_service.dart';
import '../../core/services/favicon_service.dart';
import '../../core/services/service_logo_service.dart';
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
    this.faviconService,
    this.serviceLogoService,
  });

  /// Injected by tests, the app uses [FaviconService.instance].
  final FaviconService? faviconService;
  final ServiceLogoService? serviceLogoService;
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
  List<ListResources200ResponseInner> _services = const [];

  /// uuid -> template name (`service_type`), the key to a service's logo.
  Map<String, String> _serviceTypes = const {};
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyClientService.createClient();
      // Four independent lists: one round trip instead of four in a row.
      final applicationsCall = api.applications.listApplications();
      final databasesCall = api.listDatabases();
      final resourcesCall = api.resources.listResources();
      // The template name is only in /services; without it the logo is missing.
      final servicesCall = api.services
          .listServices()
          .then<List<Service>?>((services) => services)
          .catchError((Object _) => null);
      // Fails with the first error and keeps the others from going unhandled.
      await Future.wait<Object?>([
        applicationsCall,
        databasesCall,
        resourcesCall,
        servicesCall,
      ]);
      final applications = await applicationsCall ?? const <Application>[];
      final databases = await databasesCall;
      final resources =
          await resourcesCall ?? const <ListResources200ResponseInner>[];
      final filtered = applications
          .where((item) => item.environmentId == widget.environment.id)
          .toList();
      final filteredDatabases = databases
          .where((item) => item.environmentId == widget.environment.id)
          .toList();
      final serviceTypes = <String, String>{};
      for (final service in await servicesCall ?? const <Service>[]) {
        final type = service.serviceType;
        if (service.uuid != null && type != null && type.isNotEmpty) {
          serviceTypes[service.uuid!] = type;
        }
      }
      final services = resources
          .where(
            (item) =>
                item.type == 'service' &&
                item.environmentId == widget.environment.id,
          )
          .toList();
      if (!mounted) return;
      setState(() {
        _applications = filtered;
        _databases = filteredDatabases;
        _services = services;
        _serviceTypes = serviceTypes;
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
            : _buildList(theme),
      ),
    );
  }

  Widget _buildList(ShadThemeData theme) {
    final applications =
        _applications
            .where(
              (item) => _matches([
                item.displayName,
                item.fqdnOrEmpty,
                item.gitRepository ?? '',
                'application',
                item.statusOrEmpty,
              ]),
            )
            .toList()
          ..sort((a, b) => _byName(a.displayName, b.displayName));
    final databases =
        _databases
            .where(
              (item) => _matches([
                item.name,
                item.description,
                item.serviceType,
                'database',
                item.status,
              ]),
            )
            .toList()
          ..sort((a, b) => _byName(a.name, b.name));
    final services = _services
        .where(
          (item) => _matches([item.name ?? '', 'service', item.status ?? '']),
        )
        .toList();
    final searching = _query.trim().isNotEmpty;
    final nothingFound =
        searching &&
        applications.isEmpty &&
        databases.isEmpty &&
        services.isEmpty;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(widget.projectName, style: theme.textTheme.muted),
        const SizedBox(height: 16),
        ShadInput(
          controller: _searchController,
          placeholder: const Text('Search resources'),
          leading: const Icon(LucideIcons.search, size: 18),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 20),
        if (nothingFound)
          const EmptyStateView(label: 'No resources match your search.')
        else ...[
          if (!searching || applications.isNotEmpty) ...[
            const _EnvironmentSectionHeader(title: 'Applications'),
            const SizedBox(height: 12),
            if (applications.isEmpty)
              const _EmptyResourceHint(label: 'No applications found.')
            else
              for (final application in applications)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _EnvironmentResourceCard(
                    title: application.displayName,
                    typeLabel: 'Application',
                    status: application.statusOrEmpty,
                    details: [
                      if (application.gitRepository?.isNotEmpty ?? false)
                        application.gitRepository!,
                      if (application.fqdnOrEmpty.isNotEmpty)
                        application.fqdnOrEmpty,
                    ],
                    icon: _applicationIcon(application),
                    onTap: () => _openApplication(application),
                  ),
                ),
            const SizedBox(height: 16),
          ],
          if (!searching || databases.isNotEmpty) ...[
            const _EnvironmentSectionHeader(title: 'Databases'),
            const SizedBox(height: 12),
            if (databases.isEmpty)
              const _EmptyResourceHint(label: 'No databases found.')
            else
              for (final database in databases)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _EnvironmentResourceCard(
                    title: database.name,
                    typeLabel: 'Database',
                    status: database.status,
                    details: [
                      if (database.description.isNotEmpty) database.description,
                    ],
                    icon: _databaseIcon(database),
                    onTap: () => _openDatabase(database),
                  ),
                ),
            const SizedBox(height: 16),
          ],
          // Compose stacks are services in the API. There is no detail page
          // for them yet, so the cards only show name and status.
          if (services.isNotEmpty) ...[
            const _EnvironmentSectionHeader(title: 'Services'),
            const SizedBox(height: 12),
            for (final service in services)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _EnvironmentResourceCard(
                  title: service.name ?? 'Unnamed service',
                  typeLabel: 'Service',
                  status: service.status ?? '',
                  details: const [],
                  icon: ResourceIconTile(
                    asset: 'lib/assets/applications/docker_compose.svg',
                    logo:
                        (widget.serviceLogoService ??
                                ServiceLogoService.instance)
                            .fetch(_serviceTypes[service.uuid]),
                  ),
                ),
              ),
          ],
        ],
      ],
    );
  }

  /// Alphabetical and case-insensitive, the order of the web UI's name sort.
  int _byName(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());

  bool _matches(List<String> fields) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return true;
    return fields.any((field) => field.toLowerCase().contains(query));
  }

  Widget _applicationIcon(Application application) {
    final repository = application.gitRepository ?? '';
    final buildPack = application.buildPackName;
    final asset = switch (buildPack) {
      'dockerfile' => 'lib/assets/applications/dockerfile.svg',
      'dockerimage' => 'lib/assets/applications/docker_image.svg',
      'dockercompose' => 'lib/assets/applications/docker_compose.svg',
      _ when repository.contains('github.com') =>
        'lib/assets/applications/github.svg',
      _ => 'lib/assets/applications/public_github_app.svg',
    };
    return ResourceIconTile(
      asset: asset,
      tintAsset: asset.endsWith('github.svg'),
      fqdn: application.fqdnOrEmpty,
      faviconService: widget.faviconService,
    );
  }

  Widget _databaseIcon(DatabaseResource database) {
    final type = DatabaseServiceType.fromApiValue(database.serviceType);
    final asset = switch (type) {
      DatabaseServiceType.postgresql => 'postgresql',
      DatabaseServiceType.mariadb => 'mariadb',
      DatabaseServiceType.redis => 'redis',
      DatabaseServiceType.mongodb => 'mongodb',
      DatabaseServiceType.clickhouse => 'clickhouse',
      _ => null,
    };
    return asset == null
        ? const ResourceIconTile(icon: LucideIcons.database)
        : ResourceIconTile(asset: 'lib/assets/databases/$asset.svg');
  }
}

/// A resource row as in the Coolify web UI: icon tile, name and type on the
/// left, status with a dot on the right, repository and domain underneath.
class _EnvironmentResourceCard extends StatelessWidget {
  const _EnvironmentResourceCard({
    required this.title,
    required this.typeLabel,
    required this.status,
    required this.details,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String typeLabel;
  final String status;
  final List<String> details;
  final Widget icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return ShadCard(
      padding: EdgeInsets.zero,
      backgroundColor: theme.colorScheme.background,
      child: InkWell(
        borderRadius: theme.radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  icon,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.p.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.foreground,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(typeLabel, style: theme.textTheme.muted),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: resourceStatusColor(status),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    resourceStatusLabel(status),
                    style: theme.textTheme.small.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              for (final detail in details) ...[
                const SizedBox(height: 8),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.muted.copyWith(fontSize: 13),
                ),
              ],
            ],
          ),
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
