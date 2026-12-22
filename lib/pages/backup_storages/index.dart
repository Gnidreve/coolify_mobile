import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/coolify_primary_button.dart';
import '../../components/coolify_scope.dart';
import '../../components/record_list.dart';
import '../../design/coolify_widgets.dart';
import 'backup_storage_page.dart';

/// "Storage" in the sidebar: the destinations for backups. Not the volumes of
/// a resource, which Coolify calls "Persistent Storage".
class BackupStoragesPage extends StatefulWidget {
  const BackupStoragesPage({super.key});

  @override
  State<BackupStoragesPage> createState() => _BackupStoragesPageState();
}

class _BackupStoragesPageState extends State<BackupStoragesPage> {
  List<BackupStorage>? _storages;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = await CoolifyScope.of(context).client();
      final storages = await api.listBackupStorages();
      if (!mounted) return;
      setState(() {
        _storages = storages;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _storages = null;
        _error = apiErrorMessage(error);
      });
    }
  }

  Future<void> _open([BackupStorage? storage]) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => BackupStoragePage(storage: storage)),
    );
    // Also after going back: a check alone changes the status.
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      CoolPageTitle(
        title: 'Storage',
        summary: switch (_storages?.length) {
          null => 'Storage destinations for backups',
          1 => '1 storage destination for backups',
          final count => '$count storage destinations for backups',
        },
        trailing: CoolifyPrimaryButton(label: 'New storage', onPressed: _open),
      ),
      const SizedBox(height: 20),
      CoolCard(flush: true, child: _list()),
    ],
  );

  Widget _list() {
    if (_error case final error?) {
      return RecordListError(
        title: 'Could not load the storages',
        message: error,
        onRetry: () {
          setState(() => _error = null);
          _load();
        },
      );
    }
    final storages = _storages;
    if (storages == null) return const RecordListSkeleton();
    if (storages.isEmpty) {
      return const CoolEmptyState(
        icon: LucideIcons.package,
        title: 'No storage yet',
        description:
            'Add an S3-compatible, SFTP, FTPS, or WebDAV destination to store '
            'backups outside your servers.',
      );
    }
    return Column(
      children: [
        for (final (i, storage) in storages.indexed)
          CoolListRow(
            leading: const CoolNavTile(icon: LucideIcons.package),
            title: storage.name,
            subtitle: storage.description.isEmpty
                ? storage.kind
                : storage.description,
            trailing: storageStatus(storage),
            showDivider: i < storages.length - 1,
            onTap: () => _open(storage),
          ),
      ],
    );
  }
}

Widget storageStatus(BackupStorage storage) => CoolStatus(
  label: storage.isUsable ? 'Connected' : 'Not usable',
  tone: storage.isUsable ? CoolTone.success : CoolTone.error,
);
