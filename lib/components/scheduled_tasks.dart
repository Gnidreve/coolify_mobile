import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../design/coolify_widgets.dart';
import '../pages/scheduled_task_page.dart';
import 'coolify_scope.dart';
import 'record_list.dart';

/// The scheduled tasks of an application or service.
class ScheduledTasksSection extends StatefulWidget {
  const ScheduledTasksSection({
    super.key,
    required this.owner,
    this.containers,
    this.parentCrumbs = const [],
  });

  final ResourceOwner owner;

  /// The names to choose from; null when there is only one container.
  final List<String>? containers;
  final List<String> parentCrumbs;

  @override
  State<ScheduledTasksSection> createState() => _ScheduledTasksSectionState();
}

class _ScheduledTasksSectionState extends State<ScheduledTasksSection> {
  List<CronTask>? _tasks;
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
      final tasks = await api.listCronTasks(widget.owner);
      if (mounted) setState(() => _tasks = tasks);
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error));
    }
  }

  Future<void> _open([CronTask? task]) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ScheduledTaskPage(
          owner: widget.owner,
          task: task,
          containers: widget.containers,
          parentCrumbs: widget.parentCrumbs,
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) => CoolCard(
    title: 'Scheduled Tasks',
    actions: [
      ShadButton.outline(
        key: const Key('task-add'),
        size: ShadButtonSize.sm,
        enabled: _tasks != null,
        onPressed: _open,
        leading: const Icon(LucideIcons.plus, size: 14),
        child: const Text('Add'),
      ),
    ],
    flush: true,
    child: _content(),
  );

  Widget _content() {
    if (_error case final error?) {
      return RecordListError(
        title: 'Could not load the tasks',
        message: error,
        onRetry: _load,
      );
    }
    final tasks = _tasks;
    if (tasks == null) return const RecordListSkeleton();
    if (tasks.isEmpty) {
      return const CoolEmptyState(
        icon: LucideIcons.calendarClock,
        title: 'No scheduled tasks',
        description: 'Run a command in the container on a schedule.',
      );
    }
    return Column(
      children: [
        for (final (i, task) in tasks.indexed)
          CoolListRow(
            title: task.name,
            subtitle: [
              task.frequency,
              if (task.container.isNotEmpty) task.container,
            ].join(' · '),
            showDivider: i < tasks.length - 1,
            onTap: () => _open(task),
            trailing: CoolStatus(
              label: task.isEnabled
                  ? 'Enabled'
                  : task.disabledReason.isEmpty
                  ? 'Disabled'
                  : 'Failing',
              tone: task.isEnabled
                  ? CoolTone.success
                  : task.disabledReason.isEmpty
                  ? CoolTone.neutral
                  : CoolTone.error,
            ),
          ),
      ],
    );
  }
}
