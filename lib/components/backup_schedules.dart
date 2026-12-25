import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'token_permissions.dart';
import '../api/coolify_api.dart';
import '../core/utils/relative_time.dart';
import '../design/coolify_widgets.dart';
import '../pages/databases/backup_schedule_page.dart';
import '../pages/databases/database_form_page.dart';
import 'coolify_scope.dart';
import 'frequency_field.dart';
import 'record_dialog.dart';
import 'record_list.dart';

CoolStatus backupExecutionStatus(BackupExecution execution) =>
    switch (execution.status) {
      'success' when execution.isUploaded == false => const CoolStatus(
        label: 'S3 warning',
        tone: CoolTone.warning,
      ),
      'success' => const CoolStatus(label: 'Success', tone: CoolTone.success),
      'failed' => const CoolStatus(label: 'Failed', tone: CoolTone.error),
      'running' => const CoolStatus(
        label: 'In progress',
        tone: CoolTone.progress,
      ),
      final other => CoolStatus(label: other, tone: CoolTone.neutral),
    };

/// The backup schedules of a database.
class BackupSchedulesSection extends StatefulWidget {
  const BackupSchedulesSection({
    super.key,
    required this.databaseUuid,
    required this.type,
    required this.isRunning,
    this.parentCrumbs = const [],
  });

  final String databaseUuid;
  final DatabaseServiceType type;

  /// Coolify only backs up a database that runs.
  final bool isRunning;
  final List<String> parentCrumbs;

  @override
  State<BackupSchedulesSection> createState() => _BackupSchedulesSectionState();
}

class _BackupSchedulesSectionState extends State<BackupSchedulesSection> {
  List<BackupSchedule>? _schedules;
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
      final schedules = await api.listBackupSchedules(widget.databaseUuid);
      if (mounted) setState(() => _schedules = schedules);
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error));
    }
  }

  /// Asks only when to run, then opens the new schedule, as Coolify does.
  Future<void> _add() async {
    final uuid = await showDialog<String>(
      context: context,
      builder: (_) => _AddScheduleDialog(databaseUuid: widget.databaseUuid),
    );
    if (uuid == null || !mounted) return;
    await _load();
    final added = _schedules?.where((s) => s.uuid == uuid).firstOrNull;
    if (added != null && mounted) await _open(added);
  }

  Future<void> _open(BackupSchedule schedule) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BackupSchedulePage(
          databaseUuid: widget.databaseUuid,
          type: widget.type,
          isRunning: widget.isRunning,
          schedule: schedule,
          parentCrumbs: widget.parentCrumbs,
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) => CoolCard(
    title: 'Schedules',
    actions: [
      NeedsPermission.write(
        child: ShadButton.outline(
          key: const Key('schedule-add'),
          size: ShadButtonSize.sm,
          enabled: _schedules != null,
          onPressed: _add,
          leading: const Icon(LucideIcons.plus, size: 14),
          child: const Text('Add schedule'),
        ),
      ),
    ],
    flush: true,
    child: _content(),
  );

  Widget _content() {
    if (_error case final error?) {
      return RecordListError(
        title: 'Could not load the schedules',
        message: error,
        onRetry: _load,
      );
    }
    final schedules = _schedules;
    if (schedules == null) return const RecordListSkeleton();
    if (schedules.isEmpty) {
      return const CoolEmptyState(
        icon: LucideIcons.databaseBackup,
        title: 'No scheduled backups',
        description: 'Create a schedule to start protecting this database.',
      );
    }
    return Column(
      children: [
        for (final (i, schedule) in schedules.indexed)
          CoolListRow(
            title: schedule.frequency,
            subtitle: [
              if (schedule.executions.firstOrNull case final last?)
                last.isRunning
                    ? 'Running now'
                    : 'Last run ${relativeTime(last.startedAt)}'
              else
                'Never run',
              if (schedule.savesToS3) 'S3',
            ].join(' · '),
            showDivider: i < schedules.length - 1,
            onTap: () => _open(schedule),
            trailing: switch (schedule.executions.firstOrNull) {
              final last? when schedule.isEnabled => backupExecutionStatus(
                last,
              ),
              _ => CoolStatus(
                label: schedule.isEnabled ? 'Waiting' : 'Disabled',
                tone: CoolTone.neutral,
              ),
            },
          ),
      ],
    );
  }
}

class _AddScheduleDialog extends StatefulWidget {
  const _AddScheduleDialog({required this.databaseUuid});

  final String databaseUuid;

  @override
  State<_AddScheduleDialog> createState() => _AddScheduleDialogState();
}

class _AddScheduleDialogState extends State<_AddScheduleDialog>
    with RecordDialog {
  final _frequency = TextEditingController();

  @override
  void dispose() {
    _frequency.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final frequency = _frequency.text.trim();
    if (frequency.isEmpty) return refuse('Frequency must not be empty.');
    if (busy) return;
    setState(() {
      busy = true;
      problem = null;
    });
    try {
      final api = await CoolifyScope.of(context).client();
      final uuid = await api.createBackupSchedule(widget.databaseUuid, {
        'frequency': frequency,
      });
      if (mounted) Navigator.of(context).pop(uuid);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        busy = false;
        problem = apiErrorMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) => CoolDialog(
    title: 'Add schedule',
    problem: problem,
    actions: [saveButton('Add schedule', _save)],
    children: [FrequencyField(controller: _frequency)],
  );
}
