import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/state_views.dart';
import '../../components/coolify_scope.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import '../databases/create_database.dart';
import '../databases/database_form_page.dart';
import 'application_create_page.dart';
import 'created_resource.dart';
import 'resource_create_selection.dart';

enum _Step {
  server,
  destination,
  githubApp,
  repository,
  privateKey,
  giteaApp,
  databaseImage,
}

/// The steps before a resource's form, as Coolify's "Add Resource" flow:
/// server, destination (the Docker network), then the git source or the image
/// of the database. An application then gets its form; a database is created
/// right away, as Coolify does.
///
/// A server or destination that is the only choice is taken without a
/// step, as the web UI does. Server and destination cannot be changed once
/// the resource exists, so this is the only place they are asked for.
class ResourceCreateWizard extends StatefulWidget {
  const ResourceCreateWizard({
    super.key,
    this.applicationType,
    this.databaseType,
    required this.projectUuid,
    required this.projectName,
    required this.environment,
  }) : assert((applicationType == null) != (databaseType == null));

  final ApplicationCreateType? applicationType;
  final DatabaseServiceType? databaseType;
  final String projectUuid;
  final String projectName;
  final Environment environment;

  String get title => applicationType?.title ?? databaseType!.title;

  @override
  State<ResourceCreateWizard> createState() => _ResourceCreateWizardState();
}

class _ResourceCreateWizardState extends State<ResourceCreateWizard> {
  /// Index into [_sequence] of the step on screen; -1 before the first.
  int _index = -1;

  /// Steps the user saw, in order; a step taken automatically is not here,
  /// so going back skips it.
  final List<int> _shown = [];

  bool _loading = true;
  String? _error;
  int _retryFrom = -1;

  /// Bumped on back so a request still running cannot move the wizard.
  int _generation = 0;

  final _search = TextEditingController();
  String _query = '';

  List<Server> _servers = const [];
  Server? _server;
  List<Destination> _destinations = const [];
  Destination? _destination;
  List<ListGithubApps200ResponseInner> _githubApps = const [];
  ListGithubApps200ResponseInner? _githubApp;
  List<GithubRepository> _repositories = const [];
  GithubRepository? _repository;
  List<PrivateKey> _keys = const [];
  PrivateKey? _key;
  List<ListGiteaApps200ResponseInner> _giteaApps = const [];
  ListGiteaApps200ResponseInner? _giteaApp;
  String? _databaseImage;

  /// The request that creates the database is on its way; leaving now would
  /// hide what comes of it.
  bool _creating = false;

  List<_Step> get _sequence => [
    _Step.server,
    _Step.destination,
    ...switch (widget.applicationType) {
      ApplicationCreateType.privateGithubApp => const [
        _Step.githubApp,
        _Step.repository,
      ],
      ApplicationCreateType.privateDeployKey => const [_Step.privateKey],
      ApplicationCreateType.privateGiteaApp => const [_Step.giteaApp],
      _ => const <_Step>[],
    },
    if (databaseImages.containsKey(widget.databaseType)) _Step.databaseImage,
  ];

  /// Databases and compose services cannot run on Docker Swarm in Coolify.
  bool get _standaloneOnly =>
      widget.databaseType != null ||
      widget.applicationType == ApplicationCreateType.dockerCompose;

  @override
  void initState() {
    super.initState();
    _advanceFrom(-1);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Servers that can host the resource, as Coolify's `Server::isUsable()`.
  List<Server> _usable(List<Server> servers) => [
    for (final server in servers)
      if (server.settings?.isReachable != false &&
          server.settings?.isUsable != false &&
          server.settings?.isBuildServer != true &&
          server.settings?.forceDisabled != true &&
          !(_standaloneOnly &&
              (server.settings?.isSwarmManager == true ||
                  server.settings?.isSwarmWorker == true)))
        server,
  ];

  Future<void> _load(CoolifyApi api, _Step step) async {
    switch (step) {
      case _Step.server:
        _servers = _usable(await api.servers.listServers() ?? const []);
      case _Step.destination:
        final all =
            await api.destinations.listServerDestinations(_server!.uuid!) ??
            const <Destination>[];
        _destinations = [
          for (final destination in all)
            if (!_standaloneOnly ||
                destination.type != DestinationTypeEnum.swarm)
              destination,
        ];
      case _Step.githubApp:
        _githubApps = await api.githubApps.listGithubApps() ?? const [];
      case _Step.repository:
        final response = await api.githubApps.loadRepositories(_githubApp!.id!);
        final raw = response?.repositories;
        _repositories = [
          if (raw is List)
            for (final entry in raw) ?GithubRepository.fromJson(entry),
        ];
      case _Step.privateKey:
        _keys = await api.privateKeys.listPrivateKeys() ?? const [];
      case _Step.giteaApp:
        _giteaApps = await api.giteaApps.listGiteaApps() ?? const [];
      case _Step.databaseImage:
        break;
    }
  }

  /// A server or destination that is the only choice needs no step.
  bool _takeOnlyChoice(_Step step) {
    switch (step) {
      case _Step.server when _servers.length == 1:
        _server = _servers.single;
        return true;
      case _Step.destination when _destinations.length == 1:
        _destination = _destinations.single;
        return true;
      default:
        return false;
    }
  }

  Future<void> _advanceFrom(int from) async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _error = null;
      _retryFrom = from;
    });
    try {
      final api = await CoolifyScope.of(context).client();
      for (var i = from + 1; i < _sequence.length; i++) {
        final step = _sequence[i];
        await _load(api, step);
        if (!mounted || generation != _generation) return;
        if (_takeOnlyChoice(step)) continue;
        setState(() {
          _index = i;
          _shown.add(i);
          _loading = false;
          _search.clear();
          _query = '';
        });
        return;
      }
      if (widget.databaseType case final type?) {
        _creating = true;
        final uuid = await createDatabase(api, type, {
          'project_uuid': widget.projectUuid,
          'environment_uuid': widget.environment.uuid ?? '',
          'environment_name': widget.environment.displayName,
          'server_uuid': _server!.uuid ?? '',
          'destination_uuid': _destination!.uuid ?? '',
          'image': ?_databaseImage,
        });
        _creating = false;
        if (!mounted) return;
        Navigator.of(context).pop(CreatedDatabase(uuid, type));
        return;
      }
    } catch (error) {
      _creating = false;
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _error = apiErrorMessage(error);
      });
      return;
    }
    if (!mounted || generation != _generation) return;
    setState(() => _loading = false);
    await _openForm(widget.applicationType!);
  }

  void _pick(_Step step, Object choice) {
    switch (step) {
      case _Step.server:
        _server = choice as Server;
      case _Step.destination:
        _destination = choice as Destination;
      case _Step.githubApp:
        _githubApp = choice as ListGithubApps200ResponseInner;
      case _Step.repository:
        _repository = choice as GithubRepository;
      case _Step.privateKey:
        _key = choice as PrivateKey;
      case _Step.giteaApp:
        _giteaApp = choice as ListGiteaApps200ResponseInner;
      case _Step.databaseImage:
        _databaseImage = choice as String;
    }
    _advanceFrom(_index);
  }

  Future<void> _openForm(ApplicationCreateType type) async {
    final placement = ResourcePlacement(
      serverUuid: _server!.uuid ?? '',
      serverName: _server!.name ?? '',
      destinationUuid: _destination!.uuid ?? '',
      destinationName: _destination!.name ?? '',
      network: _destination!.network ?? '',
    );

    final created = await Navigator.of(context).push<CreatedResource>(
      MaterialPageRoute(
        builder: (_) => ApplicationCreatePage(
          type: type,
          projectUuid: widget.projectUuid,
          projectName: widget.projectName,
          environment: widget.environment,
          placement: placement,
          source: ApplicationSource(
            githubAppUuid: _githubApp?.uuid,
            githubAppId: _githubApp?.id,
            githubAppName: _githubApp?.name,
            repository: _repository?.fullName,
            defaultBranch: _repository?.defaultBranch,
            privateKeyUuid: _key?.uuid,
            privateKeyName: _keyLabel(_key),
            giteaAppUuid: _giteaApp?.uuid,
            giteaAppName: _giteaApp?.name,
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (created != null) {
      Navigator.of(context).pop(created);
    } else if (_shown.isEmpty) {
      // Every step was taken automatically: nothing to go back to here.
      Navigator.of(context).pop();
    }
  }

  void _back() {
    if (_creating) return;
    _generation++;
    if (_loading || _error != null) {
      if (_shown.isEmpty) {
        Navigator.of(context).pop();
        return;
      }
      // Show the step the request started from again.
      setState(() {
        _loading = false;
        _error = null;
      });
      return;
    }
    _shown.removeLast();
    if (_shown.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _index = _shown.last;
      _search.clear();
      _query = '';
    });
  }

  static String _keyLabel(PrivateKey? key) {
    if (key == null) return '';
    final name = (key.name ?? '').trim();
    return name.isNotEmpty ? name : key.uuid ?? '';
  }

  static String _appLabel(String? name, String? organization) {
    final label = name ?? '';
    final org = organization ?? '';
    return org.isEmpty ? label : '$label ($org)';
  }

  /// Choices made so far, so a later step shows where the resource goes.
  String? get _trail {
    final parts = [
      if (_server != null && _index > _sequence.indexOf(_Step.server))
        _server!.name ?? '',
      if (_destination != null && _index > _sequence.indexOf(_Step.destination))
        _destination!.network ?? _destination!.name ?? '',
      if (_githubApp != null && _sequence.contains(_Step.repository))
        if (_index > _sequence.indexOf(_Step.githubApp)) _githubApp!.name ?? '',
    ].where((part) => part.isNotEmpty);
    return parts.isEmpty ? null : parts.join('  ›  ');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        endDrawer: const AppSidebarDrawer(),
        appBar: AppPageHeader(),
        body: SafeArea(top: false, child: _body(context)),
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (_loading) return LoadingStateView(title: widget.title);
    if (_error != null) {
      return ErrorStateView(
        title: widget.title,
        message: _error!,
        onRetry: () => _advanceFrom(_retryFrom),
      );
    }
    if (_index < 0) return const SizedBox.shrink();

    final step = _sequence[_index];
    final t = CoolifyTokens.of(context);
    final trail = _trail;
    final rows = _rows(step);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CoolPageTitle(title: widget.title),
        const SizedBox(height: 20),
        if (trail != null) ...[
          Text(
            trail,
            style: TextStyle(fontSize: 13, color: t.fgDim),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
        ],
        if (step == _Step.repository && _repositories.length > 5) ...[
          ShadInput(
            controller: _search,
            placeholder: const Text('Search repositories'),
            leading: const Icon(LucideIcons.search, size: 18),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 16),
        ],
        CoolCard(
          title: _title(step),
          description: _description(step),
          flush: rows.isNotEmpty,
          child: rows.isEmpty
              ? _empty(step)
              : Column(
                  children: [
                    for (final (i, row) in rows.indexed)
                      CoolListRow(
                        leading: CoolNavTile(icon: _icon(step)),
                        title: row.title,
                        subtitle: row.subtitle,
                        meta: row.meta,
                        trailing: Icon(
                          LucideIcons.chevronRight,
                          size: 16,
                          color: t.fgFaint,
                        ),
                        showDivider: i < rows.length - 1,
                        onTap: () => _pick(step, row.value),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  List<_Choice> _rows(_Step step) => switch (step) {
    _Step.server => [
      for (final server in _servers)
        _Choice(
          server,
          title: server.name ?? server.uuid ?? '',
          subtitle: server.ip,
          meta: (server.description ?? '').trim().isEmpty
              ? null
              : server.description,
        ),
    ],
    _Step.destination => [
      for (final destination in _destinations)
        _Choice(
          destination,
          title: destination.name ?? destination.uuid ?? '',
          subtitle: 'Network: ${destination.network ?? '-'}',
          meta: destination.type == DestinationTypeEnum.swarm ? 'Swarm' : null,
        ),
    ],
    _Step.githubApp => [
      for (final app in _githubApps)
        _Choice(
          app,
          title: _appLabel(app.name, app.organization),
          subtitle: app.htmlUrl,
        ),
    ],
    _Step.repository => [
      for (final repository in _repositories)
        if (_query.trim().isEmpty ||
            repository.fullName.toLowerCase().contains(
              _query.trim().toLowerCase(),
            ))
          _Choice(
            repository,
            title: repository.fullName,
            subtitle: repository.description,
            meta: repository.isPrivate ? 'Private' : 'Public',
          ),
    ],
    _Step.privateKey => [
      for (final key in _keys)
        _Choice(
          key,
          title: _keyLabel(key),
          subtitle: (key.description ?? '').trim().isEmpty
              ? null
              : key.description,
          meta: key.fingerprint,
        ),
    ],
    _Step.giteaApp => [
      for (final app in _giteaApps)
        _Choice(
          app,
          title: _appLabel(app.name, app.organization),
          subtitle: app.htmlUrl,
        ),
    ],
    _Step.databaseImage => [
      for (final (image, name, description)
          in databaseImages[widget.databaseType]!)
        _Choice(image, title: name, subtitle: description, meta: image),
    ],
  };

  String _title(_Step step) => switch (step) {
    _Step.server => 'Select a server',
    _Step.destination => 'Select a destination',
    _Step.githubApp => 'Choose GitHub App',
    _Step.repository => 'Choose repository',
    _Step.privateKey => 'Select a private key',
    _Step.giteaApp => 'Choose Gitea / Forgejo App',
    _Step.databaseImage => 'Select an image',
  };

  String _description(_Step step) => switch (step) {
    _Step.server => 'The server the resource runs on.',
    _Step.destination =>
      'The Docker network on ${_server?.name ?? 'the server'} the resource '
          'joins. It cannot be changed after the resource is created.',
    _Step.githubApp =>
      'Select the installation that can access the repository you want '
          'to deploy.',
    _Step.repository =>
      'Repositories ${_githubApp?.name ?? 'the GitHub App'} can access.',
    _Step.privateKey => 'The deploy key that can read the repository.',
    _Step.giteaApp =>
      'Select the app that can access the repository you want to deploy.',
    _Step.databaseImage => 'The database is created with your choice.',
  };

  IconData _icon(_Step step) => switch (step) {
    _Step.server => LucideIcons.server,
    _Step.destination => LucideIcons.network,
    _Step.githubApp || _Step.giteaApp => LucideIcons.gitBranch,
    _Step.repository => LucideIcons.folderGit2,
    _Step.privateKey => LucideIcons.keyRound,
    _Step.databaseImage => LucideIcons.database,
  };

  Widget _empty(_Step step) => switch (step) {
    _Step.server => const CoolEmptyState(
      icon: LucideIcons.server,
      title: 'No usable server',
      description:
          'Add a server in Coolify and validate it before you create '
          'resources on it.',
    ),
    _Step.destination => const CoolEmptyState(
      icon: LucideIcons.network,
      title: 'No destination on this server',
      description: 'Create a Docker network for this server in Coolify.',
    ),
    _Step.githubApp => const CoolEmptyState(
      icon: LucideIcons.gitBranch,
      title: 'No GitHub App',
      description: 'Connect a GitHub App in Coolify under Sources.',
    ),
    _Step.repository => CoolEmptyState(
      icon: LucideIcons.folderGit2,
      title: _query.trim().isEmpty
          ? 'No repositories'
          : 'No repository matches your search.',
      description: _query.trim().isEmpty
          ? 'Give the GitHub App access to a repository on GitHub.'
          : null,
    ),
    _Step.privateKey => const CoolEmptyState(
      icon: LucideIcons.keyRound,
      title: 'No private key',
      description: 'Add a deploy key under Keys & Tokens.',
    ),
    _Step.giteaApp => const CoolEmptyState(
      icon: LucideIcons.gitBranch,
      title: 'No Gitea / Forgejo App',
      description: 'Connect a Gitea or Forgejo App in Coolify under Sources.',
    ),
    // Built into the app, so there are always some.
    _Step.databaseImage => const SizedBox.shrink(), // coverage:ignore-line
  };
}

class _Choice {
  const _Choice(this.value, {required this.title, this.subtitle, this.meta});

  final Object value;
  final String title;
  final String? subtitle;
  final String? meta;
}
