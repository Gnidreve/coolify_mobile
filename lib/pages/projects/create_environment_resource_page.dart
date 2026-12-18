import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/state_views.dart';
import '../../core/services/app_toast.dart';
import '../../core/utils/docs_launcher.dart';
import '../databases/index.dart';
import 'application_create_page.dart';

class CreateEnvironmentResourcePage extends StatelessWidget {
  const CreateEnvironmentResourcePage({
    super.key,
    required this.projectUuid,
    required this.projectName,
    required this.environment,
    this.openDocs = openDocsInApp,
  });

  /// Opens a documentation link; replaced in tests.
  final DocsLauncher openDocs;

  final String projectUuid;
  final String projectName;
  final Environment environment;

  static const _applicationTypes = ApplicationCreateType.values;

  /// Same engines and order as the Coolify web UI's "Add Resource" page.
  static const _databaseTypes = <DatabaseServiceType>[
    DatabaseServiceType.postgresql,
    DatabaseServiceType.mysql,
    DatabaseServiceType.mariadb,
    DatabaseServiceType.redis,
    DatabaseServiceType.keydb,
    DatabaseServiceType.dragonfly,
    DatabaseServiceType.mongodb,
    DatabaseServiceType.clickhouse,
    DatabaseServiceType.sqlite,
  ];

  Future<void> _openDatabase(
    BuildContext context,
    DatabaseServiceType type,
  ) async {
    final databaseContext = DatabaseContext(
      projectName: projectName,
      projectUuid: projectUuid,
      environmentUuid: environment.uuid ?? '',
      environmentName: environment.displayName,
    );

    final databasePage = switch (type) {
      DatabaseServiceType.postgresql => PostgreSqlDatabasePage(
        context: databaseContext,
      ),
      DatabaseServiceType.clickhouse => ClickHouseDatabasePage(
        context: databaseContext,
      ),
      DatabaseServiceType.dragonfly => DragonflyDatabasePage(
        context: databaseContext,
      ),
      DatabaseServiceType.redis => RedisDatabasePage(context: databaseContext),
      DatabaseServiceType.keydb => KeyDbDatabasePage(context: databaseContext),
      DatabaseServiceType.mariadb => MariaDbDatabasePage(
        context: databaseContext,
      ),
      DatabaseServiceType.mysql => MySqlDatabasePage(context: databaseContext),
      DatabaseServiceType.mongodb => MongoDbDatabasePage(
        context: databaseContext,
      ),
      DatabaseServiceType.sqlite => SqliteDatabasePage(
        context: databaseContext,
      ),
    };

    final changed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => databasePage));
    if (changed == true && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _openApplication(
    BuildContext context,
    ApplicationCreateType type,
  ) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ApplicationCreatePage(
          type: type,
          projectUuid: projectUuid,
          projectName: projectName,
          environment: environment,
        ),
      ),
    );
    if (changed == true && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _showDocs(BuildContext context, String url) async {
    final opened = await openDocs(url);
    if (!opened && context.mounted) {
      AppToast.error(context, 'Could not open $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: const AppSidebarDrawer(),
      appBar: AppPageHeader(
        crumbs: [
          'Projects',
          projectName,
          environment.displayName,
          'Add Resource',
        ],
      ),
      body: SafeArea(
        top: false,
        child: _SearchableResources(
          applications: [
            for (final type in _applicationTypes)
              _ResourceEntry(
                title: type.title,
                subtitle: type.sourceLabel,
                visual: _applicationVisual(type),
                onTap: () => _openApplication(context, type),
                onDocs: type.docsUrl == null
                    ? null
                    : () => _showDocs(context, type.docsUrl!),
              ),
          ],
          databases: [
            for (final type in _databaseTypes)
              _ResourceEntry(
                title: _databaseTitle(type),
                subtitle: _databaseSubtitle(type),
                visual: _databaseVisual(type),
                onTap: () => _openDatabase(context, type),
              ),
          ],
        ),
      ),
    );
  }

  static const _gitOrange = Color(0xFFF34F29);
  static const _dockerBlue = Color(0xFF00ACD3);

  /// Icons are placeholders where the app has no dedicated asset yet.
  _RowVisual _applicationVisual(ApplicationCreateType type) => switch (type) {
    ApplicationCreateType.publicGit => const _RowVisual.asset(
      'lib/assets/applications/public_github_app.svg',
      _gitOrange,
    ),
    ApplicationCreateType.privateDeployKey => const _RowVisual.icon(
      LucideIcons.keyRound,
      _gitOrange,
    ),
    ApplicationCreateType.privateGithubApp => const _RowVisual.icon(
      LucideIcons.gitMerge,
      null,
    ),
    ApplicationCreateType.privateGiteaApp => const _RowVisual.icon(
      LucideIcons.coffee,
      Color(0xFF609926),
    ),
    ApplicationCreateType.dockerfile => const _RowVisual.asset(
      'lib/assets/applications/dockerfile.svg',
      _dockerBlue,
    ),
    ApplicationCreateType.dockerCompose => const _RowVisual.asset(
      'lib/assets/applications/docker_compose.svg',
      _dockerBlue,
    ),
    ApplicationCreateType.dockerImage => const _RowVisual.asset(
      'lib/assets/applications/docker_image.svg',
      _dockerBlue,
    ),
  };

  _RowVisual _databaseVisual(DatabaseServiceType type) {
    final asset = switch (type) {
      DatabaseServiceType.postgresql => 'postgresql',
      DatabaseServiceType.mariadb => 'mariadb',
      DatabaseServiceType.redis => 'redis',
      DatabaseServiceType.mongodb => 'mongodb',
      DatabaseServiceType.clickhouse => 'clickhouse',
      _ => null,
    };
    return asset == null
        ? const _RowVisual.icon(LucideIcons.database, null)
        : _RowVisual.asset('lib/assets/databases/$asset.svg', null);
  }

  String _databaseTitle(DatabaseServiceType type) =>
      type == DatabaseServiceType.redis ? 'Redis / Valkey' : type.title;

  String _databaseSubtitle(DatabaseServiceType type) => switch (type) {
    DatabaseServiceType.postgresql =>
      'An extensible relational database with strong SQL support.',
    DatabaseServiceType.mysql =>
      'A relational database for web and general-purpose applications.',
    DatabaseServiceType.mariadb =>
      'A relational database and drop-in replacement for MySQL.',
    DatabaseServiceType.redis =>
      'An in-memory key-value store for caching, queues, and sessions.',
    DatabaseServiceType.keydb =>
      'A multithreaded, Redis-compatible in-memory store.',
    DatabaseServiceType.dragonfly =>
      'An in-memory datastore compatible with Redis and Memcached.',
    DatabaseServiceType.mongodb =>
      'A NoSQL database that stores JSON-like documents.',
    DatabaseServiceType.clickhouse =>
      'A column-oriented database for real-time analytics.',
    DatabaseServiceType.sqlite =>
      'A lightweight relational database stored in a single file.',
  };
}

/// How the leading tile of a row is drawn: an SVG asset or a placeholder icon,
/// on a background tinted with [tint] (neutral when null).
class _RowVisual {
  const _RowVisual.asset(String this.asset, this.tint) : icon = null;
  const _RowVisual.icon(IconData this.icon, this.tint) : asset = null;

  final String? asset;
  final IconData? icon;
  final Color? tint;
}

class _ResourceEntry {
  const _ResourceEntry({
    required this.title,
    required this.subtitle,
    required this.visual,
    required this.onTap,
    this.onDocs,
  });

  final String title;
  final String subtitle;
  final _RowVisual visual;
  final VoidCallback onTap;
  final VoidCallback? onDocs;

  bool matches(String query) =>
      '$title $subtitle'.toLowerCase().contains(query);
}

/// Search field plus the application and database groups. The search runs on
/// the client and hides groups without a match.
class _SearchableResources extends StatefulWidget {
  const _SearchableResources({
    required this.applications,
    required this.databases,
  });

  final List<_ResourceEntry> applications;
  final List<_ResourceEntry> databases;

  @override
  State<_SearchableResources> createState() => _SearchableResourcesState();
}

class _SearchableResourcesState extends State<_SearchableResources> {
  String _query = '';

  List<_ResourceEntry> _filter(List<_ResourceEntry> entries) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return entries;
    return entries.where((entry) => entry.matches(query)).toList();
  }

  _ResourceRow _row(_ResourceEntry entry) => _ResourceRow(
    title: entry.title,
    subtitle: entry.subtitle,
    visual: entry.visual,
    onTap: entry.onTap,
    onDocs: entry.onDocs,
  );

  @override
  Widget build(BuildContext context) {
    final applications = _filter(widget.applications);
    final databases = _filter(widget.databases);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ShadInput(
          placeholder: const Text('Search resources'),
          leading: const Icon(LucideIcons.search, size: 18),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 16),
        if (applications.isEmpty && databases.isEmpty)
          const SizedBox(
            height: 200,
            child: EmptyStateView(label: 'No resources match your search.'),
          ),
        if (applications.isNotEmpty)
          _ResourceSection(
            icon: LucideIcons.globe,
            title: 'Applications',
            rows: applications.map(_row).toList(),
          ),
        if (applications.isNotEmpty && databases.isNotEmpty)
          const SizedBox(height: 16),
        if (databases.isNotEmpty)
          _ResourceSection(
            icon: LucideIcons.database,
            title: 'Databases',
            rows: databases.map(_row).toList(),
          ),
      ],
    );
  }
}

/// A card with a header and the rows of one resource group, as on the Coolify
/// web UI's "Add Resource" page.
class _ResourceSection extends StatelessWidget {
  const _ResourceSection({
    required this.icon,
    required this.title,
    required this.rows,
  });

  final IconData icon;
  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.muted.withValues(alpha: 0.5),
        border: Border.all(color: theme.colorScheme.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
            child: Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.mutedForeground),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: theme.textTheme.p.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.card,
              border: Border.all(color: theme.colorScheme.border),
              borderRadius: BorderRadius.circular(8),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    Divider(height: 1, color: theme.colorScheme.border),
                  rows[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A whole-row tap target. The optional docs button on the right opens the
/// documentation and does not trigger the row.
class _ResourceRow extends StatelessWidget {
  const _ResourceRow({
    required this.title,
    required this.subtitle,
    required this.visual,
    required this.onTap,
    this.onDocs,
  });

  final String title;
  final String subtitle;
  final _RowVisual visual;
  final VoidCallback onTap;
  final VoidCallback? onDocs;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final tint = visual.tint;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: tint == null
                    ? theme.colorScheme.muted
                    : tint.withValues(alpha: 0.14),
                border: Border.all(color: theme.colorScheme.border),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(9),
              child: visual.asset != null
                  ? SvgPicture.asset(visual.asset!, fit: BoxFit.contain)
                  : Icon(
                      visual.icon,
                      size: 24,
                      color: tint ?? theme.colorScheme.foreground,
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.p.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.foreground,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.muted.copyWith(fontSize: 14),
                  ),
                ],
              ),
            ),
            if (onDocs != null)
              IconButton(
                tooltip: 'Documentation',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  LucideIcons.bookOpenText,
                  size: 20,
                  color: theme.colorScheme.mutedForeground,
                ),
                onPressed: onDocs,
              )
            else
              const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
