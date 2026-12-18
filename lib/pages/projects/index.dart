import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/coolify_primary_button.dart';
import '../../core/services/app_toast.dart';
import '../../core/services/coolify_client_service.dart';
import '../../components/resource_card.dart';
import '../../components/state_views.dart';
import 'create_environment_resource_page.dart';
import 'create_project_page.dart';
import 'environment_resources_page.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => ProjectsPageState();
}

enum ProjectSort {
  nameAsc('Name A–Z'),
  nameDesc('Name Z–A'),
  mostResources('Most resources'),
  mostEnvironments('Most environments');

  const ProjectSort(this.label);

  final String label;
}

/// A project with what the list shows besides its name: its environments and
/// how many resources run in them. `null` means the lookup failed.
class ProjectSummary {
  const ProjectSummary({
    required this.project,
    required this.environments,
    required this.resourceCount,
  });

  final Project project;
  final List<Environment>? environments;
  final int? resourceCount;
}

class ProjectsPageState extends State<ProjectsPage> {
  bool _loading = true;
  String? _error;
  List<ProjectSummary> _projects = const [];
  final _searchController = TextEditingController();
  String _query = '';
  ProjectSort _sort = ProjectSort.nameAsc;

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
      // Counts are a nicety: if they fail the list still shows the projects.
      // Requested alongside the projects, not after them.
      final resourcesCall = api.resources
          .listResources()
          .then<List<ListResources200ResponseInner>?>((list) => list)
          .catchError((Object _) => null);
      final projects = await api.projects.listProjects() ?? const <Project>[];
      final resources = await resourcesCall;
      final environments = await Future.wait(
        projects.map((project) async {
          try {
            return await api.projects.getEnvironments(project.uuid ?? '') ??
                const <Environment>[];
          } catch (_) {
            return null;
          }
        }),
      );

      final summaries = <ProjectSummary>[
        for (var i = 0; i < projects.length; i++)
          ProjectSummary(
            project: projects[i],
            environments: environments[i],
            resourceCount: _countResources(environments[i], resources),
          ),
      ];
      if (!mounted) return;
      setState(() => _projects = summaries);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not load projects',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  int? _countResources(
    List<Environment>? environments,
    List<ListResources200ResponseInner>? resources,
  ) {
    if (environments == null || resources == null) return null;
    final ids = {
      for (final environment in environments)
        if (environment.id != null) environment.id,
    };
    return resources.where((item) => ids.contains(item.environmentId)).length;
  }

  List<ProjectSummary> get _visible {
    final query = _query.trim().toLowerCase();
    final list = _projects.where((summary) {
      if (query.isEmpty) return true;
      return summary.project.displayName.toLowerCase().contains(query) ||
          summary.project.descriptionOrEmpty.toLowerCase().contains(query);
    }).toList();
    int byName(ProjectSummary a, ProjectSummary b) => a.project.displayName
        .toLowerCase()
        .compareTo(b.project.displayName.toLowerCase());
    int byCount(int? a, int? b) => (b ?? 0).compareTo(a ?? 0);

    list.sort(
      (a, b) => switch (_sort) {
        ProjectSort.nameAsc => byName(a, b),
        ProjectSort.nameDesc => byName(b, a),
        ProjectSort.mostResources => switch (byCount(
          a.resourceCount,
          b.resourceCount,
        )) {
          0 => byName(a, b),
          final result => result,
        },
        ProjectSort.mostEnvironments => switch (byCount(
          a.environments?.length,
          b.environments?.length,
        )) {
          0 => byName(a, b),
          final result => result,
        },
      },
    );
    return list;
  }

  Future<void> _openProject(ProjectSummary summary) async {
    try {
      var environments = summary.environments;
      if (environments == null) {
        final api = await CoolifyClientService.createClient();
        environments =
            await api.projects.getEnvironments(summary.project.uuid ?? '') ??
            const <Environment>[];
      }
      if (!mounted) return;

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => _ProjectEnvironmentsPage(
            project: summary.project,
            initialEnvironments: environments,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not open project',
      );
    }
  }

  Future<void> _openCreateProject() async {
    final created = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const CreateProjectPage()));
    if (created == true) _load();
  }

  /// "+" on a card: add a resource. With several environments the user picks
  /// the one it goes into first.
  Future<void> _addResource(ProjectSummary summary) async {
    final environments = summary.environments ?? const <Environment>[];
    if (environments.isEmpty) {
      AppToast.info(context, 'This project has no environment yet.');
      return;
    }

    final environment = environments.length == 1
        ? environments.first
        : await showModalBottomSheet<Environment>(
            context: context,
            showDragHandle: true,
            builder: (sheetContext) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text('Add resource to environment'),
                  ),
                  for (final environment in environments)
                    ListTile(
                      title: Text(environment.displayName),
                      onTap: () => Navigator.of(sheetContext).pop(environment),
                    ),
                ],
              ),
            ),
          );
    if (environment == null || !mounted) return;

    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CreateEnvironmentResourcePage(
          projectUuid: summary.project.uuid ?? '',
          projectName: summary.project.displayName,
          environment: environment,
        ),
      ),
    );
    if (changed == true) _load();
  }

  /// Gear on a card: rename the project or change its description.
  Future<void> _editProject(ProjectSummary summary) async {
    final name = TextEditingController(text: summary.project.displayName);
    final description = TextEditingController(
      text: summary.project.descriptionOrEmpty,
    );
    var saving = false;
    String? validationError;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          Future<void> save() async {
            final newName = name.text.trim();
            if (newName.isEmpty) {
              setDialogState(() => validationError = 'Name is required.');
              return;
            }
            setDialogState(() {
              validationError = null;
              saving = true;
            });
            try {
              final api = await CoolifyClientService.createClient();
              await api.projects.updateProjectByUuid(
                summary.project.uuid ?? '',
                CreateProjectRequest(
                  name: newName,
                  description: description.text.trim(),
                ),
              );
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop(true);
            } catch (error) {
              if (mounted) {
                AppToast.error(
                  context,
                  apiErrorMessage(error),
                  title: 'Could not save project',
                );
              }
              if (dialogContext.mounted) {
                setDialogState(() => saving = false);
              }
            }
          }

          return AlertDialog(
            title: const Text('Edit project'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShadInput(
                    controller: name,
                    autofocus: true,
                    placeholder: const Text('Name'),
                    enabled: !saving,
                  ),
                  const SizedBox(height: 12),
                  ShadInput(
                    controller: description,
                    placeholder: const Text('Description'),
                    enabled: !saving,
                  ),
                  if (validationError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      validationError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              ShadButton.outline(
                onPressed: saving
                    ? null
                    : () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              ShadButton(
                onPressed: saving ? null : save,
                child: Text(saving ? 'Saving...' : 'Save'),
              ),
            ],
          );
        },
      ),
    );

    name.dispose();
    description.dispose();
    if (saved == true) {
      if (mounted) AppToast.success(context, 'Project saved.');
      _load();
    }
  }

  Future<void> _pickSort() async {
    final picked = await showModalBottomSheet<ProjectSort>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in ProjectSort.values)
              ListTile(
                title: Text(option.label),
                trailing: option == _sort
                    ? const Icon(LucideIcons.check)
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(option),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _sort = picked);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingStateView();
    if (_error != null) {
      return ErrorStateView(message: _error!, onRetry: _load);
    }

    final projects = _visible;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Projects',
                style: ShadTheme.of(context).textTheme.h1Large.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            CoolifyPrimaryButton(
              label: 'New Project',
              onPressed: _openCreateProject,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: ShadInput(
                controller: _searchController,
                placeholder: const Text('Search projects'),
                leading: const Icon(LucideIcons.search, size: 18),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ShadButton.outline(
                onPressed: _pickSort,
                leading: const Icon(LucideIcons.arrowUpDown, size: 18),
                child: const Text('Sort'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (projects.isEmpty)
          SizedBox(
            height: 200,
            child: EmptyStateView(
              label: _projects.isEmpty
                  ? 'No projects found.'
                  : 'No projects match your search.',
            ),
          )
        else
          for (final summary in projects)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _ProjectCard(
                summary: summary,
                onTap: () => _openProject(summary),
                onAdd: () => _addResource(summary),
                onEdit: () => _editProject(summary),
              ),
            ),
      ],
    );
  }
}

/// A project as in the Coolify web UI: icon tile, name and description, and
/// below a divider the counts with the add and settings buttons. The API has
/// no project icon, so every project gets the grid placeholder.
class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.summary,
    required this.onTap,
    required this.onAdd,
    required this.onEdit,
  });

  final ProjectSummary summary;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onEdit;

  String get _counts {
    final parts = <String>[];
    final environments = summary.environments;
    if (environments != null) {
      parts.add(
        '${environments.length} '
        '${environments.length == 1 ? 'environment' : 'environments'}',
      );
    }
    final resources = summary.resourceCount;
    if (resources != null) {
      parts.add('$resources ${resources == 1 ? 'resource' : 'resources'}');
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final description = summary.project.descriptionOrEmpty;

    return ShadCard(
      padding: EdgeInsets.zero,
      backgroundColor: theme.colorScheme.card,
      child: InkWell(
        borderRadius: theme.radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.muted,
                        border: Border.all(color: theme.colorScheme.border),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        LucideIcons.layoutGrid,
                        size: 22,
                        color: theme.colorScheme.mutedForeground,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            summary.project.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.p.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 17,
                              color: theme.colorScheme.foreground,
                            ),
                          ),
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.muted,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Divider(height: 1, color: theme.colorScheme.border),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _counts,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.small,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Add resource',
                    onPressed: onAdd,
                    icon: Icon(
                      LucideIcons.plus,
                      size: 20,
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit project',
                    onPressed: onEdit,
                    icon: Icon(
                      LucideIcons.settings,
                      size: 20,
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectEnvironmentsPage extends StatefulWidget {
  const _ProjectEnvironmentsPage({
    required this.project,
    this.initialEnvironments,
  });

  final Project project;
  final List<Environment>? initialEnvironments;

  @override
  State<_ProjectEnvironmentsPage> createState() =>
      _ProjectEnvironmentsPageState();
}

class _ProjectEnvironmentsPageState extends State<_ProjectEnvironmentsPage> {
  late bool _loading = widget.initialEnvironments == null;
  String? _error;
  late List<Environment> _environments = widget.initialEnvironments ?? const [];
  bool _creatingEnvironment = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialEnvironments == null) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyClientService.createClient();
      final environments =
          await api.projects.getEnvironments(widget.project.uuid ?? '') ??
          const <Environment>[];
      if (!mounted) return;
      setState(() => _environments = environments);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not load environments',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEnvironment(Environment environment) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProjectEnvironmentResourcesPage(
          projectName: widget.project.displayName,
          projectUuid: widget.project.uuid ?? '',
          environment: environment,
        ),
      ),
    );
  }

  Future<void> _openCreateEnvironmentDialog() async {
    final controller = TextEditingController();
    String? validationError;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> save() async {
              final name = controller.text.trim();
              if (name.isEmpty) {
                setDialogState(() => validationError = 'Name is required.');
                return;
              }

              setDialogState(() => validationError = null);
              setState(() => _creatingEnvironment = true);

              try {
                final api = await CoolifyClientService.createClient();
                await api.projects.createEnvironment(
                  widget.project.uuid ?? '',
                  CreateEnvironmentRequest(name: name),
                );
                if (!mounted || !dialogContext.mounted) return;
                Navigator.of(dialogContext).pop(true);
                AppToast.success(context, 'Environment created.');
              } catch (error) {
                if (!mounted) return;
                AppToast.error(
                  context,
                  apiErrorMessage(error),
                  title: 'Could not create environment',
                );
              } finally {
                if (mounted) {
                  setState(() => _creatingEnvironment = false);
                }
              }
            }

            return AlertDialog(
              title: const Text('Add Environment'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShadInput(
                      controller: controller,
                      autofocus: true,
                      placeholder: const Text('Name'),
                      enabled: !_creatingEnvironment,
                      onSubmitted: (_) => save(),
                    ),
                    if (validationError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        validationError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                ShadButton.outline(
                  onPressed: _creatingEnvironment
                      ? null
                      : () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                ShadButton(
                  onPressed: _creatingEnvironment ? null : save,
                  child: Text(_creatingEnvironment ? 'Saving...' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();

    if (created == true) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: const AppSidebarDrawer(),
      appBar: AppPageHeader(
        crumbs: ['Projects', widget.project.displayName],
        actions: [
          IconButton(
            onPressed: _creatingEnvironment
                ? null
                : _openCreateEnvironmentDialog,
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
            : _environments.isEmpty
            ? const EmptyStateView(label: 'No environments found.')
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemBuilder: (context, index) {
                  final environment = _environments[index];
                  return ResourceCard(
                    title: environment.displayName,
                    subtitle: environment.description ?? '',
                    onTap: () => _openEnvironment(environment),
                    trailing: Text(
                      environment.updatedAt ?? '',
                      style: ShadTheme.of(context).textTheme.small,
                    ),
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemCount: _environments.length,
              ),
      ),
    );
  }
}
