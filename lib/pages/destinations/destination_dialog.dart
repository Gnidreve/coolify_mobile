import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/choice_field.dart';
import '../../components/record_dialog.dart';
import '../../design/coolify_widgets.dart';

/// Adds a destination to one of [servers], or renames or deletes
/// [destination]. Resolves to what was done, or null.
class DestinationDialog extends StatefulWidget {
  const DestinationDialog({super.key, this.destination, required this.servers});

  final Destination? destination;
  final List<Server> servers;

  @override
  State<DestinationDialog> createState() => _DestinationDialogState();
}

class _DestinationDialogState extends State<DestinationDialog>
    with RecordDialog {
  late final _old = widget.destination;
  late final _name = TextEditingController(text: _old?.name);
  late final _network = TextEditingController(text: _old?.network);
  late String? _server = widget.servers.firstOrNull?.uuid;

  @override
  void dispose() {
    _name.dispose();
    _network.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (_old case final old?) {
      if (name.isEmpty) return refuse('Enter a name.');
      return submit(
        (api) => api.renameDestination(old.uuid!, name),
        'Renamed to $name.',
      );
    }
    final network = _network.text.trim();
    final server = _server;
    if (network.isEmpty) return refuse('Enter a network.');
    if (server == null) return refuse('Add a server first.');
    await submit(
      (api) => api.createDestination(server, {
        if (name.isNotEmpty) 'name': name,
        'network': network,
      }),
      'Destination created.',
    );
  }

  Future<void> _delete() async {
    final old = _old!;
    final confirmed = await confirmDestructive(
      context,
      title: 'Delete ${old.name}?',
      description:
          'The Docker network ${old.network} is removed from the server. This '
          'only works while no resource uses it.',
      action: 'Delete destination',
    );
    if (!confirmed || !mounted) return;
    await submit(
      (api) => api.deleteDestination(old.uuid!),
      '${old.name} deleted.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = _old == null;
    return CoolDialog(
      title: isNew ? 'New destination' : 'Destination',
      problem: problem,
      leading: isNew
          ? null
          : RecordDialogIcon(
              icon: LucideIcons.trash2,
              tooltip: 'Delete destination',
              onPressed: busy ? null : _delete,
              destructive: true,
            ),
      actions: [saveButton(isNew ? 'Create destination' : 'Save', _save)],
      children: [
        if (isNew)
          ChoiceField<String>(
            label: 'Server',
            value: _server,
            options: [
              for (final server in widget.servers)
                (server.uuid!, server.name ?? ''),
            ],
            onChanged: (value) => _server = value,
          ),
        CoolField(
          label: 'Name',
          child: ShadInputFormField(
            id: 'destination_name',
            controller: _name,
            placeholder: isNew ? const Text('Optional') : null,
          ),
        ),
        CoolField(
          label: 'Network',
          hint: isNew
              ? 'Coolify creates this Docker network on the server.'
              : 'The network cannot be changed.',
          child: ShadInputFormField(
            id: 'destination_network',
            controller: _network,
            readOnly: !isNew,
            placeholder: const Text('my-network'),
            autocorrect: false,
            enableSuggestions: false,
          ),
        ),
      ],
    );
  }
}
