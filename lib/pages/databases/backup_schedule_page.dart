import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/backup_schedules.dart';
import '../../components/chips_field.dart';
import '../../components/choice_field.dart';
import '../../components/coolify_scope.dart';
import '../../components/draft_controllers.dart';
import '../../components/frequency_field.dart';
import '../../components/record_dialog.dart';
import '../../components/record_list.dart';
import '../../core/services/app_toast.dart';
import '../../core/utils/draft.dart';
import '../../core/utils/format_bytes.dart';
import '../../core/utils/relative_time.dart';
import '../../design/coolify_widgets.dart';
import '../../components/live_log.dart';
import 'database_form_page.dart';
import '../../components/unsaved_changes.dart';

/// One backup schedule: its settings and its runs.
class BackupSchedulePage extends StatefulWidget {
  const BackupSchedulePage({
    super.key,
    required this.databaseUuid,
    required this.type,
    required this.isRunning,
    required this.schedule,
    this.parentCrumbs = const [],
  });

  final String databaseUuid;
  final DatabaseServiceType type;

  /// Coolify only backs up a database that runs.
  final bool isRunning;
  final BackupSchedule schedule;
  final List<String> parentCrumbs;

  @override
  State<BackupSchedulePage> createState() => _BackupSchedulePageState();
}

class _BackupSchedulePageState extends State<BackupSchedulePage> {
  static const _pollEvery = Duration(seconds: 5);
  static const _shownAtFirst = 20;

  static const _local = [
    ('database_backup_retention_amount_locally', 'Backups to keep'),
    ('database_backup_retention_days_locally', 'Days to keep'),
    ('database_backup_retention_max_storage_locally', 'Maximum storage (GB)'),
  ];
  static const _s3 = [
    ('database_backup_retention_amount_s3', 'Backups to keep'),
    ('database_backup_retention_days_s3', 'Days to keep'),
    ('database_backup_retention_max_storage_s3', 'Maximum storage (GB)'),
  ];

  late BackupSchedule _schedule = widget.schedule;

  bool _takes(String field) => CoolifyScope.of(
    context,
  ).server.takes('PATCH', '/databases/{}/backups/{}', field);

  /// An older Coolify uploads to one storage only, and does not tell which.
  late final bool _manyStorages = _takes('s3_storage_uuids');
  bool get _storageUnknown => !_manyStorages && _schedule.savesToS3;
  late final Draft _draft = Draft([
    const DraftField(
      'frequency',
      DraftType.text,
      blank: Blank.error,
      label: 'Frequency',
    ),
    const DraftField('enabled', DraftType.boolean),
    const DraftField('dump_all', DraftType.boolean),
    const DraftField('databases_to_backup', DraftType.text),
    const DraftField(
      'timeout',
      DraftType.integer,
      blank: Blank.error,
      label: 'Timeout',
    ),
    const DraftField(
      'missing_backup_notification_days',
      DraftType.integer,
      blank: Blank.error,
      label: 'Missing backup alert after',
    ),
    const DraftField('save_s3', DraftType.boolean),
    if (_takes('disable_local_backup'))
      const DraftField('disable_local_backup', DraftType.boolean),
    for (final (place, fields) in [('Local', _local), ('S3', _s3)])
      for (final (key, label) in fields)
        DraftField(
          key,
          key.contains('max_storage') ? DraftType.decimal : DraftType.integer,
          blank: Blank.error,
          label: '$place: $label',
        ),
  ], initial: _schedule.formValues);
  late final DraftControllers _controllers = DraftControllers(_draft);

  /// The chosen storages, the primary one first.
  late List<String> _chosen = _schedule.storageUuids;
  List<BackupStorage>? _storages;
  String? _storagesError;

  /// Counts loads, to give the chips what was loaded.
  int _loads = 0;
  bool _busy = false;
  bool _showAll = false;
  Timer? _poll;

  /// Until when to look for the run that was just started, and the newest run
  /// there was before it.
  DateTime? _awaitUntil;
  String? _newestBefore;

  bool get _hasDumpAll => switch (widget.type) {
    DatabaseServiceType.postgresql ||
    DatabaseServiceType.mysql ||
    DatabaseServiceType.mariadb => true,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    _loadStorages();
    _pollWhileRunning();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _controllers.dispose();
    super.dispose();
  }

  Future<void> _loadStorages() async {
    if (_storagesError != null) setState(() => _storagesError = null);
    try {
      final api = await CoolifyScope.of(context).client();
      final storages = await api.listBackupStorages();
      if (mounted) setState(() => _storages = storages);
    } catch (error) {
      if (mounted) setState(() => _storagesError = apiErrorMessage(error));
    }
  }

  void _pollWhileRunning() {
    _poll?.cancel();
    final newest = _schedule.executions.firstOrNull;
    if (newest?.uuid != _newestBefore) _awaitUntil = null;
    final awaiting = _awaitUntil?.isAfter(DateTime.now()) ?? false;
    if (awaiting || (newest?.isRunning ?? false)) {
      _poll = Timer(_pollEvery, _refresh);
    }
  }

  Future<BackupSchedule> _fetch(CoolifyApi api) async {
    final schedules = await api.listBackupSchedules(widget.databaseUuid);
    return schedules.firstWhere(
      (schedule) => schedule.uuid == _schedule.uuid,
      orElse: () => throw ApiException(404, 'The schedule no longer exists.'),
    );
  }

  /// Only the runs, so what was typed stays. A failure keeps what is there.
  Future<void> _refresh() async {
    try {
      final schedule = await _fetch(await CoolifyScope.of(context).client());
      if (mounted) setState(() => _schedule = schedule);
    } catch (_) {
      // Tried again while something runs.
    }
    if (mounted) _pollWhileRunning();
  }

  /// Runs [action] unless another one is under way; false when it failed.
  Future<bool> _do(
    Future<void> Function(CoolifyApi api) action,
    String failed,
  ) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await action(await CoolifyScope.of(context).client());
      return mounted;
    } catch (error) {
      if (mounted) {
        AppToast.error(context, apiErrorMessage(error), title: failed);
      }
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool get _storagesChanged {
    final before = _schedule.storageUuids;
    return before.length != _chosen.length || !before.every(_chosen.contains);
  }

  /// The changed settings, or null when something is wrong with them.
  Map<String, dynamic>? _changes() {
    final changes = _draft.changeSet();
    final saveS3 = _draft.flag('save_s3');
    final problems = [
      for (final error in changes.errors) error.message,
      if (saveS3 && _chosen.isEmpty && !_storageUnknown)
        'Select an S3 storage.',
    ];
    if (problems.isNotEmpty) {
      AppToast.error(context, problems.join('\n'), title: 'Validation failed');
      return null;
    }
    return {
      ...changes.body,
      // Turning S3 on needs the storages in the same request.
      if (_storagesChanged || (saveS3 && _draft.isChanged('save_s3')))
        if (_manyStorages)
          's3_storage_uuids': _chosen
        else if (_chosen.isNotEmpty) ...{
          // It asks for both together.
          'save_s3': saveS3,
          's3_storage_uuid': _chosen.first,
        },
    };
  }

  Future<void> _save() async {
    final body = _changes();
    if (body == null) return;
    if (body.isEmpty) {
      AppToast.info(context, 'Nothing to save.');
      return;
    }
    if (!await _do(
      (api) =>
          api.updateBackupSchedule(widget.databaseUuid, _schedule.uuid, body),
      'Save failed',
    )) {
      return;
    }
    if (!mounted) return;
    AppToast.success(context, 'Backup schedule saved.');
    // The answer has no values, and Coolify may have changed some.
    if (!await _do((api) async {
      final schedule = await _fetch(api);
      if (!mounted) return;
      setState(() {
        _schedule = schedule;
        _draft.load(schedule.formValues);
        _controllers.pull();
        _chosen = schedule.storageUuids;
        _loads++;
      });
    }, 'Could not reload the schedule')) {
      return;
    }
  }

  Future<void> _backupNow() async {
    if (!await _do(
      (api) => api.updateBackupSchedule(widget.databaseUuid, _schedule.uuid, {
        'backup_now': true,
      }),
      'Could not start the backup',
    )) {
      return;
    }
    if (!mounted) return;
    AppToast.success(context, 'Backup queued.');
    _newestBefore = _schedule.executions.firstOrNull?.uuid;
    _awaitUntil = DateTime.now().add(const Duration(seconds: 30));
    await _refresh();
  }

  Future<void> _delete() async {
    final deleteS3 = await _confirmDelete(
      title: 'Delete backup schedule?',
      description:
          'The schedule, its execution history and all of its backups on the '
          'server will be permanently deleted.',
      action: 'Delete schedule',
      s3Option: _schedule.executions.any((execution) => execution.isOnS3)
          ? 'Also delete its backups from every S3 storage'
          : null,
    );
    if (deleteS3 == null || !mounted) return;
    if (!await _do(
      (api) => api.deleteBackupSchedule(
        widget.databaseUuid,
        _schedule.uuid,
        deleteS3: deleteS3,
      ),
      'Delete failed',
    )) {
      return;
    }
    if (!mounted) return;
    AppToast.success(context, 'Backup schedule deleted.');
    Navigator.of(context).pop();
  }

  Future<void> _deleteExecution(BackupExecution execution) async {
    final deleteS3 = await _confirmDelete(
      title: 'Delete backup?',
      description: execution.isOnServer
          ? 'This backup will be permanently deleted from the server.'
          : 'This backup execution record will be deleted.',
      action: 'Delete backup',
      s3Option: execution.isOnS3
          ? 'Also delete it from every S3 storage'
          : null,
    );
    if (deleteS3 == null || !mounted) return;
    if (!await _do(
      (api) => api.deleteBackupExecution(
        widget.databaseUuid,
        _schedule.uuid,
        execution.uuid,
        deleteS3: deleteS3,
      ),
      'Delete failed',
    )) {
      return;
    }
    if (!mounted) return;
    AppToast.success(context, 'Backup deleted.');
    await _refresh();
  }

  /// Whether to delete from S3 as well; null when cancelled.
  Future<bool?> _confirmDelete({
    required String title,
    required String description,
    required String action,
    String? s3Option,
  }) {
    var deleteS3 = false;
    return showShadDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => ShadDialog.alert(
          title: Text(title),
          description: Text(description),
          actions: [
            ShadButton.outline(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ShadButton.destructive(
              onPressed: () => Navigator.of(context).pop(deleteS3),
              child: Text(action),
            ),
          ],
          child: s3Option == null
              ? null
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: ShadCheckbox(
                    key: const Key('delete-s3'),
                    value: deleteS3,
                    onChanged: (value) => setState(() => deleteS3 = value),
                    label: Text(s3Option),
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => UnsavedChanges(
    isDirty: () => _storagesChanged || _draft.isDirty,
    child: Scaffold(
      endDrawer: const AppSidebarDrawer(),
      appBar: AppPageHeader(),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  CoolPageTitle(title: 'Backups', summary: _schedule.frequency),
                  const SizedBox(height: 20),
                  _executions(),
                  const SizedBox(height: 16),
                  _scheduleCard(),
                  const SizedBox(height: 16),
                  _s3Card(),
                  const SizedBox(height: 16),
                  _retentionCard(),
                  const SizedBox(height: 16),
                  CoolCard(
                    title: 'Delete backup schedule',
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ShadButton.destructive(
                        key: const Key('schedule-delete'),
                        enabled: !_busy,
                        onPressed: _delete,
                        child: const Text('Delete schedule'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            CoolSaveBar(
              child: ShadButton(
                key: const Key('schedule-save'),
                enabled: !_busy,
                onPressed: _save,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  static const _gap = SizedBox(height: 12);

  Widget _scheduleCard() => CoolCard(
    title: 'Backup schedule',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _switch('enabled', 'Enabled', 'Runs on its schedule'),
        const SizedBox(height: 14),
        ..._databases(),
        _gap,
        FrequencyField(controller: _controllers['frequency']),
        _gap,
        _number('timeout', 'Timeout (seconds)'),
        _gap,
        _number(
          'missing_backup_notification_days',
          'Missing backup alert after (days)',
        ),
        const SizedBox(height: 8),
        const HintText(
          'Notifies after this many days without a backup. 0 turns it off.',
        ),
      ],
    ),
  );

  List<Widget> _databases() {
    if (widget.type == DatabaseServiceType.mongodb) {
      return [
        ShadInputFormField(
          id: 'databases_to_backup',
          controller: _controllers['databases_to_backup'],
          label: const Text('Databases to include'),
          autocorrect: false,
          enableSuggestions: false,
        ),
        const SizedBox(height: 8),
        const HintText(
          'Use database:collection1,collection2|database2 to exclude selected '
          'collections. Leave empty to include all databases and collections.',
        ),
      ];
    }
    final isSqlite = widget.type == DatabaseServiceType.sqlite;
    return [
      if (_hasDumpAll) ...[
        ChoiceField<bool>(
          label: 'Database selection',
          value: _draft.flag('dump_all'),
          options: const [
            (true, 'All databases'),
            (false, 'Specific databases'),
          ],
          onChanged: (value) => setState(() => _draft['dump_all'] = value),
        ),
        if (!_draft.flag('dump_all')) _gap,
      ],
      if (!_hasDumpAll || !_draft.flag('dump_all')) ...[
        ChipsField(
          key: ValueKey('databases-$_loads'),
          label: isSqlite
              ? 'Database files to back up'
              : 'Databases to back up',
          initialValue: _draft.text('databases_to_backup'),
          placeholder: isSqlite ? 'database.sqlite' : 'Database name',
          onChanged: (value) => _draft['databases_to_backup'] = value,
        ),
        const SizedBox(height: 8),
        HintText(
          isSqlite
              ? 'Leave empty to back up every configured file.'
              : 'Leave empty to include the default database.',
        ),
      ],
    ];
  }

  Widget _s3Card() => CoolCard(
    title: 'S3 storage',
    description: _manyStorages
        ? 'Each backup is uploaded to every selected storage.'
        : 'Each backup is uploaded to the selected storage.',
    child: _s3Content(),
  );

  Widget _s3Content() {
    if (_storagesError case final error?) {
      return RecordListError(
        title: 'Could not load the storages',
        message: error,
        onRetry: _loadStorages,
      );
    }
    final all = _storages;
    if (all == null) return const RecordListSkeleton(rows: 2);
    // One that stopped working stays in the list while it is selected.
    final storages = [
      for (final storage in all)
        if (storage.isUsable || _chosen.contains(storage.uuid)) storage,
    ];
    if (storages.isEmpty) {
      return const CoolEmptyState(
        icon: LucideIcons.hardDrive,
        title: 'No validated S3 storage',
        description: 'Add one under Integrations > Storage first.',
      );
    }
    final enabled = _draft.flag('save_s3');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _switch(
          'save_s3',
          'Save to S3',
          'Uploads each backup',
          onChanged: (value) {
            // As Coolify preselects one.
            if (value && _chosen.isEmpty && !_storageUnknown) {
              _chosen = [storages.first.uuid];
            }
            if (!value && _draft.has('disable_local_backup')) {
              _draft['disable_local_backup'] = false;
            }
          },
        ),
        if (enabled) ...[
          const SizedBox(height: 14),
          CoolFieldLabel(_manyStorages ? 'S3 storages' : 'S3 storage'),
          const SizedBox(height: 8),
          if (_storageUnknown && _chosen.isEmpty) ...[
            const HintText(
              'This version of Coolify does not tell which storage is in use. '
              'Select one only to change it.',
            ),
            const SizedBox(height: 10),
          ],
          for (final storage in storages)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ShadCheckbox(
                key: Key('storage-${storage.uuid}'),
                value: _chosen.contains(storage.uuid),
                onChanged: (value) => setState(() {
                  _chosen = [
                    if (_manyStorages)
                      for (final uuid in _chosen)
                        if (uuid != storage.uuid) uuid,
                    if (value) storage.uuid,
                  ];
                }),
                label: Text(
                  storage.isUsable
                      ? storage.name
                      : '${storage.name} (unavailable)',
                ),
              ),
            ),
          if (_draft.has('disable_local_backup')) ...[
            const SizedBox(height: 4),
            ChoiceField<bool>(
              label: 'Local copy',
              value: _draft.flag('disable_local_backup'),
              options: const [
                (false, 'Keep local backup'),
                (true, 'Delete after S3 upload'),
              ],
              onChanged: (value) =>
                  setState(() => _draft['disable_local_backup'] = value),
            ),
          ],
        ],
      ],
    );
  }

  Widget _retentionCard() => CoolCard(
    title: 'Retention',
    description:
        'The first reached limit removes the oldest backup. Use 0 for '
        'unlimited retention.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CoolFieldLabel('Local backups'),
        for (final (key, label) in _local) ...[_gap, _number(key, label)],
        const SizedBox(height: 20),
        const CoolFieldLabel('S3 backups'),
        for (final (key, label) in _s3) ...[_gap, _number(key, label)],
      ],
    ),
  );

  Widget _number(String key, String label) => ShadInputFormField(
    id: key,
    controller: _controllers[key],
    label: Text(label),
    keyboardType: TextInputType.numberWithOptions(
      decimal: _draft.field(key).type == DraftType.decimal,
    ),
  );

  Widget _switch(
    String key,
    String title,
    String subtitle, {
    ValueChanged<bool>? onChanged,
  }) => Row(
    children: [
      Expanded(
        child: CoolTitleBlock(title: title, subtitle: subtitle),
      ),
      const SizedBox(width: 12),
      ShadSwitch(
        key: Key(key),
        value: _draft.flag(key),
        onChanged: (value) => setState(() {
          _draft[key] = value;
          onChanged?.call(value);
        }),
      ),
    ],
  );

  Widget _executions() => CoolCard(
    title: 'Executions',
    description: widget.isRunning
        ? null
        : 'The database must be running to start a backup.',
    actions: [
      ShadButton.outline(
        key: const Key('backup-now'),
        size: ShadButtonSize.sm,
        enabled: !_busy && widget.isRunning,
        onPressed: _backupNow,
        leading: const Icon(LucideIcons.play, size: 14),
        child: const Text('Back up now'),
      ),
    ],
    flush: true,
    child: _executionList(),
  );

  Widget _executionList() {
    final executions = _schedule.executions;
    if (executions.isEmpty) {
      return const CoolEmptyState(
        icon: LucideIcons.history,
        title: 'No backup executions',
        description: 'Execution history appears here after the schedule runs.',
      );
    }
    final shown = _showAll
        ? executions
        : executions.take(_shownAtFirst).toList();
    final more = executions.length - shown.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, execution) in shown.indexed)
          CoolListRow(
            title: execution.database.isNotEmpty
                ? execution.database
                : _schedule.raw['dump_all'] == true
                ? 'All databases'
                : 'Backup',
            subtitle: [
              relativeTime(execution.startedAt),
              if (execution.size > 0) formatBytes(execution.size),
              if (execution.duration case final duration?
                  when !execution.isRunning)
                '${duration.inSeconds} s',
            ].join(' · '),
            meta: [
              // A failed run left no archive.
              if (execution.status == 'success')
                execution.isOnServer ? 'Local' : 'Local deleted',
              if (execution.isOnS3)
                'S3'
              else if (execution.isUploaded == true)
                'S3 deleted'
              else if (execution.isUploaded == false)
                'S3 failed',
            ].join(' · '),
            showDivider: more > 0 || i < shown.length - 1,
            onTap: () => _showExecution(execution),
            trailing: backupExecutionStatus(execution),
          ),
        if (more > 0)
          ShadButton.ghost(
            onPressed: () => setState(() => _showAll = true),
            child: Text('Show $more more'),
          ),
      ],
    );
  }

  void _showExecution(BackupExecution execution) => showLogSheet(
    context,
    (sheet) => Padding(
      padding: const EdgeInsets.all(12),
      child: CoolLogView(
        title: execution.filename.isEmpty
            ? 'Output'
            : execution.filename.split('/').last,
        text: execution.output ?? '',
        expand: true,
        emptyText: execution.isRunning
            ? 'Waiting for output…'
            : 'There is no output, or the API token has no read:sensitive '
                  'permission.',
        actions: [
          if (!execution.isRunning)
            ShadButton.ghost(
              key: const Key('execution-delete'),
              size: ShadButtonSize.sm,
              onPressed: () {
                Navigator.of(sheet).pop();
                _deleteExecution(execution);
              },
              child: const Icon(LucideIcons.trash2, size: 16),
            ),
          ShadButton.ghost(
            size: ShadButtonSize.sm,
            onPressed: () => Navigator.of(sheet).pop(),
            child: const Icon(LucideIcons.x, size: 16),
          ),
        ],
      ),
    ),
  );
}
