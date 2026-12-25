/// The storages of an application, database or service.
library;

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'token_permissions.dart';
import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import '../design/coolify_widgets.dart';
import 'coolify_scope.dart';
import 'record_list.dart';
import 'storage_dialog.dart';

IconData _iconOf(StorageKind kind) => switch (kind) {
  StorageKind.volume => LucideIcons.hardDrive,
  StorageKind.file => LucideIcons.fileText,
  StorageKind.hostFile => LucideIcons.fileSymlink,
  StorageKind.directory => LucideIcons.folder,
};

class StoragesSection extends StatefulWidget {
  const StoragesSection({
    super.key,
    required this.owner,
    this.fromCompose = false,
    this.hasPreviews = false,
    this.containers = const {},
  });

  final ResourceOwner owner;

  /// The compose file decides which mounts there are, so none are added here.
  final bool fromCompose;

  /// Preview deployments can get storages of their own.
  final bool hasPreviews;

  /// The containers of a service, name by UUID.
  final Map<String, String> containers;

  @override
  State<StoragesSection> createState() => _StoragesSectionState();
}

class _StoragesSectionState extends State<StoragesSection> {
  List<StorageMount>? _storages;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_error != null) setState(() => _error = null);
    try {
      final api = await CoolifyScope.of(context).client();
      final storages = await api.listStorages(widget.owner);
      if (mounted) setState(() => _storages = storages);
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error));
    }
  }

  Future<void> _add() async {
    final kind = await showDialog<StorageKind>(
      context: context,
      builder: (context) => CoolDialog.menu(
        title: 'Add mount',
        children: [
          for (final kind in StorageKind.values)
            CoolMenuOption(
              icon: _iconOf(kind),
              label: kind.mountLabel,
              onTap: () => Navigator.of(context).pop(kind),
            ),
        ],
      ),
    );
    if (kind != null && mounted) await _open(kind);
  }

  Future<void> _open(StorageKind kind, [StorageMount? storage]) async {
    final done = await showDialog<String>(
      context: context,
      builder: (_) => StorageDialog(
        owner: widget.owner,
        kind: kind,
        storage: storage,
        fromCompose: widget.fromCompose,
        hasPreviews: widget.hasPreviews,
      ),
    );
    if (done == null || !mounted) return;
    final apply = widget.owner.kind == OwnerKind.application
        ? 'Redeploy'
        : 'Restart';
    AppToast.success(context, '$done $apply to apply.');
    await _load();
  }

  @override
  Widget build(BuildContext context) => CoolCard(
    title: 'Persistent storage',
    description: widget.fromCompose
        ? 'Read from the compose file. Edit it there to add or change mounts.'
        : null,
    actions: [
      if (!widget.fromCompose)
        NeedsPermission.write(
          child: ShadButton.outline(
            key: const Key('storage-add'),
            size: ShadButtonSize.sm,
            enabled: _storages != null,
            onPressed: _add,
            leading: const Icon(LucideIcons.plus, size: 14),
            child: const Text('Add mount'),
          ),
        ),
    ],
    flush: true,
    child: _content(),
  );

  Widget _content() {
    if (_error case final error?) {
      return RecordListError(
        title: 'Could not load the storages',
        message: error,
        onRetry: _load,
      );
    }
    final storages = _storages;
    if (storages == null) return const RecordListSkeleton();
    if (storages.isEmpty) {
      return CoolEmptyState(
        icon: LucideIcons.hardDrive,
        title: 'No persistent storage',
        description: widget.fromCompose
            ? 'The compose file mounts nothing.'
            : 'Data in the container is lost with the next deployment.',
      );
    }
    return Column(
      children: [
        for (final (i, storage) in storages.indexed)
          CoolListRow(
            leading: CoolNavTile(icon: _iconOf(storage.kind)),
            title: storage.mountPath,
            subtitle: storage.source,
            meta: [
              storage.kind.mountLabel,
              ?widget.containers[storage.containerUuid],
            ].join(' · '),
            showDivider: i < storages.length - 1,
            onTap: () => _open(storage.kind, storage),
            trailing: const Icon(LucideIcons.chevronRight, size: 16),
          ),
      ],
    );
  }
}
