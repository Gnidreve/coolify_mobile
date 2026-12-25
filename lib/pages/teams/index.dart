import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/token_permissions.dart';
import '../../api/coolify_api.dart';
import '../../components/browser_link_row.dart';
import '../../components/coolify_scope.dart';
import '../../components/record_loader.dart';
import '../../components/switch_field.dart';
import '../../core/services/app_toast.dart';
import '../../core/services/credentials_service.dart';
import '../../design/coolify_widgets.dart';

/// The team of the API token.
class TeamPage extends StatelessWidget {
  const TeamPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const CoolPageTitle(title: 'Team', summary: 'The team of your API token'),
      const SizedBox(height: 20),
      RecordLoader(
        load: (api) async {
          final (team, members) = await (
            api.getTeam(),
            api.listTeamMembers(),
          ).wait;
          return (team: team, members: members, server: api.server);
        },
        errorTitle: 'Could not load the team',
        builder: (context, value) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            CoolCard(
              title: value.team.name,
              description: value.team.description.isEmpty
                  ? null
                  : value.team.description,
              child: Column(
                spacing: 20,
                children: [
                  _TeamSwitch(
                    team: value.team,
                    field: 'is_build_server_fallback_enabled',
                    label: 'Build server fallback',
                    on:
                        'Builds on the deployment server when no build server '
                        'is available.',
                    off:
                        'The deployment fails when no build server is '
                        'available.',
                  ),
                  if (value.server.takes(
                    'PATCH',
                    '/team',
                    'scan_images_on_new_servers',
                  ))
                    _TeamSwitch(
                      team: value.team,
                      field: 'scan_images_on_new_servers',
                      label: 'Scan images on new servers',
                      on: 'New servers scan images for vulnerabilities.',
                      off: 'New servers do not scan images.',
                    ),
                ],
              ),
            ),
            _Members(value.members),
          ],
        ),
      ),
    ],
  );
}

class _Members extends StatelessWidget {
  const _Members(this.members);

  final List<TeamMember> members;

  @override
  Widget build(BuildContext context) => CoolCard(
    title: 'Members',
    flush: true,
    child: Column(
      children: [
        for (final member in members)
          CoolListRow(
            leading: const CoolNavTile(icon: LucideIcons.user),
            title: member.name,
            subtitle: member.email,
            trailing: switch (member.hasTwoFactor) {
              true => const CoolStatus(label: '2FA', tone: CoolTone.success),
              false => const CoolStatus(
                label: 'No 2FA',
                tone: CoolTone.warning,
              ),
              null => null,
            },
          ),
        BrowserLinkRow(
          icon: LucideIcons.userPlus,
          title: 'Manage members in Coolify',
          subtitle: 'Invite, remove and change roles in the browser.',
          url: () async =>
              '${await CredentialsService.instance.getBaseUrl()}/team/members',
          isLast: true,
        ),
      ],
    ),
  );
}

/// Saves by itself, and goes back when that failed.
class _TeamSwitch extends StatefulWidget {
  const _TeamSwitch({
    required this.team,
    required this.field,
    required this.label,
    required this.on,
    required this.off,
  });

  final TeamDetails team;
  final String field;
  final String label;
  final String on;
  final String off;

  @override
  State<_TeamSwitch> createState() => _TeamSwitchState();
}

class _TeamSwitchState extends State<_TeamSwitch> {
  late bool _value = widget.team.raw[widget.field] == true;
  bool _busy = false;

  Future<void> _change(bool value) async {
    if (_busy) return;
    _busy = true;
    setState(() => _value = value);
    try {
      final api = await CoolifyScope.of(context).client();
      await api.updateTeam({widget.field: value});
    } catch (error) {
      if (!mounted) return;
      setState(() => _value = !value);
      AppToast.error(context, apiErrorMessage(error), title: 'Not saved');
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => NeedsPermission.write(
    child: SwitchField(
      switchKey: Key(widget.field),
      label: widget.label,
      hint: _value ? widget.on : widget.off,
      value: _value,
      onChanged: _change,
    ),
  );
}
