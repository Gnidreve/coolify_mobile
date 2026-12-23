import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';
import 'coolify_scope.dart';

/// What else goes with the resource. Labels and defaults are Coolify's.
class DeleteOptions {
  bool volumes = true;
  bool networks = true;
  bool configurations = true;
  bool dockerCleanup = true;

  /// Null where Coolify does not ask.
  bool? backups = false;
}

/// Deletes an application, database or service after Coolify's questions.
class ResourceDangerZone extends StatefulWidget {
  const ResourceDangerZone({
    super.key,
    required this.kind,
    required this.name,
    required this.delete,
    required this.onDeleted,
  });

  /// `application`, `database` or `service`.
  final String kind;
  final String name;

  /// Sends the request; resolves to the message of the instance.
  final Future<String?> Function(CoolifyApi api, DeleteOptions options) delete;

  /// The resource is gone; its page has nothing left to show.
  final VoidCallback onDeleted;

  @override
  State<ResourceDangerZone> createState() => _ResourceDangerZoneState();
}

class _ResourceDangerZoneState extends State<ResourceDangerZone> {
  bool _deleting = false;

  Future<void> _delete() async {
    final options = await showShadDialog<DeleteOptions>(
      context: context,
      builder: (_) => _DeleteDialog(kind: widget.kind, name: widget.name),
    );
    if (options == null || !mounted) return;

    setState(() => _deleting = true);
    try {
      final api = await CoolifyScope.of(context).client();
      final message = await widget.delete(api, options);
      if (!mounted) return;
      AppToast.success(context, message ?? 'Deletion requested.');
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
      title: 'Delete ${widget.kind}',
      description:
          'Stops the containers and removes the ${widget.kind}. It cannot be '
          'restored from Coolify after deletion.',
      child: Align(
        alignment: Alignment.centerLeft,
        child: ShadButton.destructive(
          enabled: !_deleting,
          onPressed: _deleting ? null : _delete,
          child: Text(_deleting ? 'Deleting...' : 'Delete ${widget.kind}'),
        ),
      ),
    );
  }
}

/// Asks what to delete along with the resource and, as Coolify does, for
/// its name before the button works.
class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog({required this.kind, required this.name});

  final String kind;
  final String name;

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  final _options = DeleteOptions();

  /// Before, storage backups always went with the resource.
  late final bool _asksForBackups = CoolifyScope.of(
    context,
  ).server.takes('DELETE', '/${widget.kind}s/{}', '?delete_backups');
  final _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (!_asksForBackups) _options.backups = null;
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
                'Permanently delete all volumes associated with this resource.',
                _options.volumes,
                (value) => _options.volumes = value,
              ),
              _option(
                'Permanently delete all non-predefined networks associated with '
                'this resource.',
                _options.networks,
                (value) => _options.networks = value,
              ),
              _option(
                'Permanently delete all configuration files from the server.',
                _options.configurations,
                (value) => _options.configurations = value,
              ),
              _option(
                'Run Docker Cleanup (remove unused images and builder cache).',
                _options.dockerCleanup,
                (value) => _options.dockerCleanup = value,
              ),
              if (_options.backups case final backups?)
                _option(
                  'Permanently delete all database and storage backups of this '
                  'resource, on the server and on S3.',
                  backups,
                  (value) => _options.backups = value,
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'This version of Coolify always deletes the storage '
                    'backups of this resource too, on the server and on S3.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: CoolifyTokens.of(context).warning,
                    ),
                  ),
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
