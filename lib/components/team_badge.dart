import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_shell_service.dart';
import '../core/services/coolify_connection.dart';
import '../design/coolify_widgets.dart';
import 'coolify_scope.dart';

/// Names of the teams the user belongs to.
typedef TeamLoader = Future<List<String>> Function();

Future<List<String>> _loadTeamNames(CoolifyConnection connection) async {
  final api = await connection.client();
  final teams = await api.teams.listTeams() ?? const <Team>[];
  return [
    for (final team in teams)
      if ((team.name ?? '').trim().isNotEmpty) team.name!.trim(),
  ];
}

/// Button with the current team and a dropdown that lists the user's teams.
///
/// A Coolify API token is bound to exactly one team, so the app cannot switch
/// teams: the current one is marked and the others are shown greyed out.
/// There is deliberately no "New team" entry.
class TeamBadge extends StatefulWidget {
  const TeamBadge({super.key, this.info, this.loadTeams});

  /// Injected by tests, the app listens to [AppShellService].
  final ValueListenable<InstanceInfo>? info;
  final TeamLoader? loadTeams;

  @override
  State<TeamBadge> createState() => _TeamBadgeState();
}

class _TeamBadgeState extends State<TeamBadge> {
  final _popover = ShadPopoverController();
  Future<List<String>>? _teams;

  @override
  void dispose() {
    _popover.dispose();
    super.dispose();
  }

  /// A failed lookup must not break the dropdown, the current team stays.
  Future<List<String>> _safeLoad() async {
    try {
      final loader =
          widget.loadTeams ?? (() => _loadTeamNames(CoolifyScope.of(context)));
      return await loader();
    } catch (_) {
      return const [];
    }
  }

  void _toggle() {
    if (!_popover.isOpen) {
      _teams = _safeLoad();
    }
    _popover.toggle();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return ValueListenableBuilder<InstanceInfo>(
      valueListenable:
          widget.info ?? AppShellService.instance.instanceInfoListenable,
      builder: (context, info, _) {
        final current = info.teamName;
        if (current == null || current.trim().isEmpty) {
          return info.isLoadingTeam
              ? const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: CoolSkeleton(width: 96, height: 32),
                )
              : const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.only(right: 4),
          child: ShadPopover(
            controller: _popover,
            padding: EdgeInsets.zero,
            popover: (_) => SizedBox(
              width: 264,
              child: _TeamList(current: current, teams: _teams),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: _toggle,
              child: Container(
                padding: const EdgeInsets.fromLTRB(6, 4, 8, 4),
                // Leaves room for the brand on the left of the bar.
                constraints: BoxConstraints(
                  maxWidth: (MediaQuery.sizeOf(context).width - 240).clamp(
                    72,
                    190,
                  ),
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.background,
                  border: Border.all(color: theme.colorScheme.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Initial(name: current),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        current,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.small.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      LucideIcons.chevronsUpDown,
                      size: 14,
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TeamList extends StatelessWidget {
  const _TeamList({required this.current, required this.teams});

  final String current;
  final Future<List<String>>? teams;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return FutureBuilder<List<String>>(
      future: teams,
      builder: (context, snapshot) {
        // While loading, or if the list cannot be read, the current team is
        // still shown.
        final names = {current, ...?snapshot.data}.toList();
        final others = names.length > 1;

        return Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Text(
                  'TEAMS',
                  style: theme.textTheme.small.copyWith(
                    color: theme.colorScheme.mutedForeground,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              for (final name in names)
                Opacity(
                  opacity: name == current ? 1 : 0.5,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        _Initial(name: name),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.p,
                          ),
                        ),
                        if (name == current)
                          const Icon(LucideIcons.check, size: 18),
                      ],
                    ),
                  ),
                ),
              if (others) ...[
                Divider(height: 17, color: theme.colorScheme.border),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: Text(
                    'The API token belongs to one team. To use another team, '
                    'sign in with a token of that team.',
                    style: theme.textTheme.muted.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.colorScheme.muted,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        name.trim()[0].toUpperCase(),
        style: theme.textTheme.small.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
