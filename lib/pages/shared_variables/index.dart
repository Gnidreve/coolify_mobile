import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/environment_variables.dart';
import '../../components/record_loader.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';

/// Variables that many resources can refer to, by how far they reach.
class SharedVariablesPage extends StatelessWidget {
  const SharedVariablesPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const CoolPageTitle(
        title: 'Shared Variables',
        summary: 'Set a value once and use it in many resources.',
      ),
      const SizedBox(height: 20),
      CoolCard(
        flush: true,
        child: Column(
          children: [
            _LinkRow(
              icon: LucideIcons.users,
              title: 'Team wide',
              subtitle: 'Every resource of this team.',
              page: () => const SharedVariablesEditorPage(
                title: 'Team variables',
                scope: VariableScope.team,
              ),
            ),
            _LinkRow(
              icon: LucideIcons.layers,
              title: 'Project wide',
              subtitle: 'Every environment of a project.',
              page: () => _OwnersPage(
                title: 'Project wide',
                load: _projects,
                emptyTitle: 'No projects',
                icon: LucideIcons.layers,
              ),
            ),
            _LinkRow(
              icon: LucideIcons.box,
              title: 'Environment wide',
              subtitle: 'Resources in one environment.',
              page: () => _OwnersPage(
                title: 'Environment wide',
                load: _environments,
                emptyTitle: 'No environments',
                icon: LucideIcons.box,
              ),
            ),
            _LinkRow(
              icon: LucideIcons.server,
              title: 'Server wide',
              subtitle: 'Resources deployed on one server.',
              isLast: true,
              page: () => _OwnersPage(
                title: 'Server wide',
                load: _servers,
                emptyTitle: 'No servers yet',
                icon: LucideIcons.server,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  static Future<List<_OwnerGroup>> _projects(CoolifyApi api) async => [
    (
      title: null,
      owners: [
        for (final project
            in await api.projects.listProjects() ?? const <Project>[])
          (
            name: project.displayName,
            title: project.displayName,
            scope: VariableScope.project(project.uuid ?? ''),
          ),
      ],
    ),
  ];

  static Future<List<_OwnerGroup>> _environments(CoolifyApi api) async {
    final projects = await api.projects.listProjects() ?? const <Project>[];
    return Future.wait([
      for (final project in projects)
        api.projects
            .getEnvironments(project.uuid ?? '')
            .then(
              (environments) => (
                title: project.displayName,
                owners: [
                  for (final environment
                      in environments ?? const <Environment>[])
                    (
                      name: environment.displayName,
                      title:
                          '${project.displayName} / ${environment.displayName}',
                      scope: VariableScope.environment(
                        project.uuid ?? '',
                        environment.uuid ?? '',
                      ),
                    ),
                ],
              ),
            ),
    ]);
  }

  static Future<List<_OwnerGroup>> _servers(CoolifyApi api) async => [
    (
      title: null,
      owners: [
        for (final server
            in await api.servers.listServers() ?? const <Server>[])
          (
            name: server.displayName,
            title: server.displayName,
            scope: VariableScope.server(server.uuid ?? ''),
          ),
      ],
    ),
  ];
}

/// Something with shared variables of its own; [title] is for its page.
typedef _Owner = ({String name, String title, VariableScope scope});
typedef _OwnerGroup = ({String? title, List<_Owner> owners});

/// Asks whose variables to show.
class _OwnersPage extends StatelessWidget {
  const _OwnersPage({
    required this.title,
    required this.load,
    required this.emptyTitle,
    required this.icon,
  });

  final String title;
  final Future<List<_OwnerGroup>> Function(CoolifyApi api) load;
  final String emptyTitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => _Page(
    title: title,
    child: RecordLoader(
      load: load,
      errorTitle: 'Could not load the list',
      builder: (context, all) {
        final groups = [
          for (final group in all)
            if (group.owners.isNotEmpty) group,
        ];
        if (groups.isEmpty) {
          return CoolCard(
            flush: true,
            child: CoolEmptyState(icon: icon, title: emptyTitle),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, group) in groups.indexed) ...[
              if (i > 0) const SizedBox(height: 16),
              CoolCard(
                title: group.title,
                flush: true,
                child: Column(
                  children: [
                    for (final (i, owner) in group.owners.indexed)
                      _LinkRow(
                        icon: icon,
                        title: owner.name,
                        isLast: i == group.owners.length - 1,
                        page: () => SharedVariablesEditorPage(
                          title: owner.title,
                          scope: owner.scope,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}

/// The shared variables of one team, project, environment or server.
class SharedVariablesEditorPage extends StatelessWidget {
  const SharedVariablesEditorPage({
    super.key,
    required this.title,
    required this.scope,
  });

  final String title;
  final VariableScope scope;

  @override
  Widget build(BuildContext context) => _Page(
    title: title,
    summary:
        'Use one in the variables of a resource as '
        '${scope.reference('NAME')}.',
    child: EnvironmentVariablesSection.shared(scope: scope),
  );
}

class _Page extends StatelessWidget {
  const _Page({required this.title, this.summary, required this.child});

  final String title;
  final String? summary;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    endDrawer: const AppSidebarDrawer(),
    appBar: const AppPageHeader(),
    body: SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CoolPageTitle(title: title, summary: summary),
          const SizedBox(height: 20),
          child,
        ],
      ),
    ),
  );
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.isLast = false,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isLast;
  final Widget Function() page;

  @override
  Widget build(BuildContext context) => CoolListRow(
    leading: CoolNavTile(icon: icon),
    title: title,
    subtitle: subtitle,
    trailing: Icon(
      LucideIcons.chevronRight,
      size: 16,
      color: CoolifyTokens.of(context).fgFaint,
    ),
    showDivider: !isLast,
    onTap: () => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page())),
  );
}
