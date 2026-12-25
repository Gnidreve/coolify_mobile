import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/browser_link_row.dart';
import '../../components/record_dialog.dart';
import '../../components/switch_field.dart';
import '../../core/services/credentials_service.dart';
import '../../design/coolify_widgets.dart';

/// A provider sends the browser back to Coolify when it is connected, so that
/// cannot be done in here.
class NewSourceDialog extends StatelessWidget {
  const NewSourceDialog({super.key});

  @override
  Widget build(BuildContext context) => const CoolDialog(
    title: 'New source',
    children: [
      HintText(
        'You connect a GitHub, GitLab, Gitea or Forgejo App in the browser, '
        'where you are signed in to the provider. It then shows up here.',
      ),
      _OpenSources(),
    ],
  );
}

class _OpenSources extends StatelessWidget {
  const _OpenSources();

  @override
  Widget build(BuildContext context) => BrowserLinkRow(
    icon: LucideIcons.gitBranch,
    title: 'Open the sources in Coolify',
    url: () async =>
        '${await CredentialsService.instance.getBaseUrl()}/sources',
    isLast: true,
  );
}

/// Changes or deletes [source]. Resolves to what was done, or null.
class SourceDialog extends StatefulWidget {
  const SourceDialog({super.key, required this.source});

  final GitSource source;

  @override
  State<SourceDialog> createState() => _SourceDialogState();
}

class _SourceDialogState extends State<SourceDialog> with RecordDialog {
  late final _source = widget.source;
  late final _name = TextEditingController(text: _source.name);
  late final _owner = TextEditingController(text: _source.owner);
  late final _user = TextEditingController(text: _source.customUser);
  late final _port = TextEditingController(text: _source.customPort);
  late bool _systemWide = _source.isSystemWide;

  @override
  void dispose() {
    for (final controller in [_name, _owner, _user, _port]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final owner = _owner.text.trim();
    final user = _user.text.trim();
    final port = int.tryParse(_port.text.trim());
    if (name.isEmpty || user.isEmpty) {
      return refuse('Enter a name and a Git user.');
    }
    if (port == null || port < 1 || port > 65535) {
      return refuse('The Git port must be between 1 and 65535.');
    }
    final body = <String, Object>{
      if (name != _source.name) 'name': name,
      if (owner != _source.owner) _source.ownerField: owner,
      if (user != _source.customUser) 'custom_user': user,
      if ('$port' != _source.customPort) 'custom_port': port,
      if (_systemWide != _source.isSystemWide) 'is_system_wide': _systemWide,
    };
    if (body.isEmpty) return Navigator.of(context).pop();
    await submit((api) => api.updateSource(_source, body), '$name saved.');
  }

  Future<void> _delete() async {
    final confirmed = await confirmDestructive(
      context,
      title: 'Delete ${_source.name}?',
      description:
          'This only works while no application uses the source. The app at '
          '${_source.provider.label} stays.',
      action: 'Delete source',
    );
    if (!confirmed || !mounted) return;
    await submit(
      (api) => api.deleteSource(_source),
      '${_source.name} deleted.',
    );
  }

  Widget _input(
    String id,
    String label,
    TextEditingController controller, {
    String? placeholder,
    TextInputType? keyboardType,
  }) => CoolField(
    label: label,
    child: ShadInputFormField(
      id: id,
      controller: controller,
      readOnly: !_source.provider.isEditable,
      placeholder: placeholder == null ? null : Text(placeholder),
      keyboardType: keyboardType,
      autocorrect: false,
      enableSuggestions: false,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final provider = _source.provider;
    final isEditable = provider.isEditable;
    return CoolDialog(
      title: _source.name,
      subtitle: _source.htmlUrl,
      problem: problem,
      leading: isEditable
          ? RecordDialogIcon(
              icon: LucideIcons.trash2,
              tooltip: 'Delete source',
              onPressed: busy ? null : _delete,
              destructive: true,
            )
          : null,
      actions: [if (isEditable) saveButton('Save', _save)],
      children: [
        _input('source_name', 'Name', _name),
        _input(
          'source_owner',
          provider == GitProvider.gitlab ? 'Group name' : 'Organization',
          _owner,
          placeholder: provider == GitProvider.github
              ? 'Personal account when empty'
              : 'All accessible repositories when empty',
        ),
        _input('source_user', 'Custom Git user', _user),
        _input(
          'source_port',
          'Custom Git port',
          _port,
          keyboardType: TextInputType.number,
        ),
        if (isEditable)
          SwitchField(
            switchKey: const Key('source-system-wide'),
            label: 'System wide',
            hint: 'Available for everyone in this Coolify instance.',
            value: _systemWide,
            onChanged: (value) => setState(() => _systemWide = value),
          )
        else ...[
          const HintText(
            'Sources of this provider can only be changed in the browser.',
          ),
          const _OpenSources(),
        ],
      ],
    );
  }
}
