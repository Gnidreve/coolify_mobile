import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../design/coolify_widgets.dart';
import 'choice_field.dart';
import 'record_dialog.dart';

/// Adds, changes or deletes one storage. Resolves to what was done, or null
/// when nothing was.
class StorageDialog extends StatefulWidget {
  const StorageDialog({
    super.key,
    required this.owner,
    required this.kind,
    this.storage,
    this.fromCompose = false,
    this.hasPreviews = false,
  });

  final ResourceOwner owner;
  final StorageKind kind;

  /// Null to add one.
  final StorageMount? storage;
  final bool fromCompose;
  final bool hasPreviews;

  @override
  State<StorageDialog> createState() => _StorageDialogState();
}

class _StorageDialogState extends State<StorageDialog> with RecordDialog {
  late final StorageMount? _old = widget.storage;
  late final _source = TextEditingController(text: _old?.source);
  late final _mountPath = TextEditingController(text: _old?.mountPath);
  late final _content = TextEditingController(text: _old?.content);
  late bool _previewSuffix = _old?.hasPreviewSuffix ?? true;

  StorageKind get _kind => widget.kind;
  bool get _isVolume => _kind == StorageKind.volume;

  /// Fixed once it exists. For a volume the API would take a new name, but
  /// that is a new, empty volume and not a renamed one.
  bool get _canEditSource => _old == null;

  /// Coolify only lets volumes move, and only those it manages itself.
  bool get _canEditMountPath =>
      _old == null || (_isVolume && !widget.fromCompose);

  /// Why the content is not shown, or null.
  String? get _contentHidden {
    final old = _old;
    if (old == null) return null;
    if (old.isTooLarge) {
      return 'The file is larger than 5 MB. Edit it on the server.';
    }
    if (old.isBinary) return 'A binary file cannot be edited.';
    if (old.content == null) {
      return 'The API token has no read:sensitive permission, so the content '
          'is hidden.';
    }
    return null;
  }

  bool get _hasContent => _kind == StorageKind.file && _contentHidden == null;

  bool get _canSave =>
      _canEditMountPath || _hasContent || (_old != null && widget.hasPreviews);

  @override
  void dispose() {
    _source.dispose();
    _mountPath.dispose();
    _content.dispose();
    super.dispose();
  }

  String get _sourceLabel => switch (_kind) {
    StorageKind.volume => 'Name',
    StorageKind.file => 'Source Path',
    StorageKind.hostFile => 'Host File Path',
    StorageKind.directory => 'Source Directory',
  };

  String get _destinationLabel => _kind == StorageKind.directory
      ? 'Destination Directory'
      : 'Destination Path';

  Future<void> _save() async {
    final old = _old;
    final source = _source.text.trim();
    final mountPath = _mountPath.text.trim();
    if (_canEditSource && source.isEmpty && _kind != StorageKind.file) {
      return refuse('$_sourceLabel must not be empty.');
    }
    if (_canEditMountPath && mountPath.isEmpty) {
      return refuse('$_destinationLabel must not be empty.');
    }

    if (old == null) {
      final body = <String, dynamic>{
        'type': _isVolume ? 'persistent' : 'file',
        if (_isVolume)
          'name': source
        else if (source.isNotEmpty)
          'fs_path': source,
        'mount_path': mountPath,
        if (_kind == StorageKind.directory) 'is_directory': true,
        if (_kind == StorageKind.hostFile) 'is_host_file': true,
        if (_kind == StorageKind.file && _content.text.isNotEmpty)
          'content': _content.text,
      };
      return submit(
        (api) => api.createStorage(widget.owner, body),
        '${_kind.label} added.',
      );
    }

    final changes = <String, dynamic>{
      if (_canEditMountPath && mountPath != old.mountPath)
        'mount_path': mountPath,
      if (_hasContent && _content.text != old.content) 'content': _content.text,
      if (widget.hasPreviews && _previewSuffix != old.hasPreviewSuffix)
        'is_preview_suffix_enabled': _previewSuffix,
    };
    if (changes.isEmpty) return Navigator.of(context).pop();
    return submit(
      (api) => api.updateStorage(widget.owner, {
        'uuid': old.uuid,
        'type': old.type,
        ...changes,
      }),
      '${_kind.label} saved.',
    );
  }

  Future<void> _delete() async {
    final old = _old!;
    final confirmed = await confirmDestructive(
      context,
      title: 'Delete ${old.mountPath}?',
      description: switch (_kind) {
        StorageKind.volume =>
          'The mount is removed. The Docker volume and its data stay on the '
              'server.',
        StorageKind.hostFile =>
          'The mount is removed. The file on the server stays.',
        StorageKind.file =>
          'The mount is removed and the file is deleted on the server, unless '
              'it is outside the directory of this resource.',
        StorageKind.directory =>
          'The mount is removed and the directory is deleted on the server '
              'with everything in it, unless it is outside the directory of '
              'this resource.',
      },
      action: 'Delete storage',
    );
    if (!confirmed || !mounted) return;
    await submit(
      (api) => api.deleteStorage(widget.owner, old.uuid),
      '${_kind.label} deleted.',
    );
  }

  String? get _note {
    final old = _old;
    if (old == null) {
      return switch (_kind) {
        StorageKind.volume =>
          'Coolify puts the ID of the resource in front of the name.',
        StorageKind.file =>
          'Without a source path Coolify keeps the file in the directory of '
              'the resource.',
        StorageKind.hostFile =>
          'Mounts a file that is already on the server. Coolify never changes '
              'it.',
        StorageKind.directory =>
          'An absolute path on the server, or one relative to the directory '
              'of the resource. Created when it is missing.',
      };
    }
    if (_isVolume) {
      return widget.fromCompose
          ? 'Defined in the compose file. Change it there.'
          : null;
    }
    if (_kind != StorageKind.file) return null;
    return _contentHidden ??
        (old.isFromGit
            ? 'Comes from the repository: the next deployment overwrites '
                  'changes.'
            : 'This is what Coolify saved last. Saving overwrites changes '
                  'made on the server since then.');
  }

  @override
  Widget build(BuildContext context) {
    final old = _old;
    final note = _note;
    return CoolMenuDialog(
      title: old == null
          ? 'Add ${_kind.mountLabel.toLowerCase()}'
          : _kind.mountLabel,
      maxWidth: 440,
      trailing: old == null || (_isVolume && widget.fromCompose)
          ? null
          : RecordDialogIcon(
              icon: LucideIcons.trash2,
              tooltip: 'Delete storage',
              onPressed: busy ? null : _delete,
              destructive: true,
            ),
      footer: footer(
        label: old == null ? 'Add ${_kind.label.toLowerCase()}' : 'Save',
        onSave: _canSave ? _save : null,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ShadInputFormField(
                id: 'storage_source',
                controller: _source,
                label: Text(_sourceLabel),
                placeholder: Text(switch (_kind) {
                  StorageKind.volume => 'data',
                  StorageKind.file => 'Optional',
                  StorageKind.hostFile => '/etc/nginx/nginx.conf',
                  StorageKind.directory => '/srv/uploads',
                }),
                readOnly: !_canEditSource,
                autocorrect: false,
                enableSuggestions: false,
              ),
              const SizedBox(height: 12),
              ShadInputFormField(
                id: 'storage_mount_path',
                controller: _mountPath,
                label: Text(_destinationLabel),
                placeholder: Text(switch (_kind) {
                  StorageKind.volume || StorageKind.directory => '/app/data',
                  _ => '/etc/nginx/nginx.conf',
                }),
                readOnly: !_canEditMountPath,
                autocorrect: false,
                enableSuggestions: false,
              ),
              if (_hasContent) ...[
                const SizedBox(height: 12),
                ShadInputFormField(
                  id: 'storage_content',
                  controller: _content,
                  label: const Text('Content'),
                  autocorrect: false,
                  enableSuggestions: false,
                  keyboardType: TextInputType.multiline,
                  minLines: 5,
                  maxLines: 12,
                ),
              ],
              if (note != null) ...[const SizedBox(height: 8), HintText(note)],
              if (old != null && widget.hasPreviews) ...[
                const SizedBox(height: 14),
                ChoiceField<bool>(
                  key: const Key('preview-suffix'),
                  label: _isVolume ? 'PR suffix' : 'PR deployment suffix',
                  value: _previewSuffix,
                  options: [
                    (true, 'Add suffix'),
                    (false, _isVolume ? 'Share volume' : 'Share path'),
                  ],
                  onChanged: (value) => setState(() => _previewSuffix = value),
                ),
                const SizedBox(height: 8),
                const HintText(
                  'With a suffix each preview has its own data. Without one '
                  'previews use the data of production.',
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
