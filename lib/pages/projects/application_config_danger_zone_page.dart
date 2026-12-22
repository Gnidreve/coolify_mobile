import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/coolify_scope.dart';
import '../../core/services/app_toast.dart';
import '../../design/coolify_widgets.dart';

/// What else goes with the application. Labels and defaults are Coolify's.
class _DeleteOptions {
  bool volumes = true;
  bool networks = true;
  bool configurations = true;
  bool dockerCleanup = true;
  bool backups = false;
}

class ApplicationConfigDangerZonePage extends StatefulWidget {
  const ApplicationConfigDangerZonePage({
    super.key,
    required this.application,
    required this.onDeleted,
  });

  final ApplicationDetails application;

  /// The application is gone; its page has nothing left to show.
  final VoidCallback onDeleted;

  @override
  State<ApplicationConfigDangerZonePage> createState() =>
      _ApplicationConfigDangerZonePageState();
}

class _ApplicationConfigDangerZonePageState
    extends State<ApplicationConfigDangerZonePage> {
  bool _deleting = false;

  Future<void> _delete() async {
    final options = await showShadDialog<_DeleteOptions>(
      context: context,
      builder: (_) => _DeleteDialog(name: widget.application.name),
    );
    if (options == null || !mounted) return;

    setState(() => _deleting = true);
    try {
      final api = await CoolifyScope.of(context).client();
      final response = await api.applications.deleteApplicationByUuid(
        widget.application.uuid,
        deleteVolumes: options.volumes,
        deleteConnectedNetworks: options.networks,
        deleteConfigurations: options.configurations,
        dockerCleanup: options.dockerCleanup,
        deleteBackups: options.backups,
      );
      if (!mounted) return;
      AppToast.success(context, response?.message ?? 'Application deleted.');
      widget.onDeleted();
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Delete failed');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CoolCard(
      title: 'Delete application',
      description:
          'Stops the containers and removes the application. It cannot be '
          'restored from Coolify after deletion.',
      child: Align(
        alignment: Alignment.centerLeft,
        child: ShadButton.destructive(
          enabled: !_deleting,
          onPressed: _deleting ? null : _delete,
          child: Text(_deleting ? 'Deleting...' : 'Delete application'),
        ),
      ),
    );
  }
}

/// Asks what to delete along with the application and, as Coolify does, for
/// its name before the button works.
class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog({required this.name});

  final String name;

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  final _options = _DeleteOptions();
  final _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Widget _option(String label, bool value, ValueChanged<bool> onChanged) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: ShadCheckbox(
          value: value,
          onChanged: (value) => setState(() => onChanged(value)),
          label: Text(label),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final confirmed = _name.text.trim() == widget.name.trim();
    return ShadDialog.alert(
      title: Text('Delete ${widget.name}?'),
      description: const Text(
        'This operation is permanent and cannot be undone.',
      ),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ShadButton.destructive(
          enabled: confirmed,
          onPressed: confirmed
              ? () => Navigator.of(context).pop(_options)
              : null,
          child: const Text('Delete permanently'),
        ),
      ],
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _option(
                'Delete all volumes of this application',
                _options.volumes,
                (value) => _options.volumes = value,
              ),
              _option(
                'Delete all its non-predefined networks',
                _options.networks,
                (value) => _options.networks = value,
              ),
              _option(
                'Delete all configuration files from the server',
                _options.configurations,
                (value) => _options.configurations = value,
              ),
              _option(
                'Run Docker cleanup (unused images and builder cache)',
                _options.dockerCleanup,
                (value) => _options.dockerCleanup = value,
              ),
              _option(
                'Delete all backups, on the server and on S3',
                _options.backups,
                (value) => _options.backups = value,
              ),
              const SizedBox(height: 4),
              ShadInputFormField(
                id: 'confirm_name',
                controller: _name,
                label: Text('Enter "${widget.name}" to confirm'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
