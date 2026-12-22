import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../components/app_page_header.dart';
import '../components/app_sidebar_drawer.dart';
import '../components/coolify_scope.dart';
import '../components/draft_controllers.dart';
import '../components/record_dialog.dart';
import '../components/record_list.dart';
import '../core/services/app_toast.dart';
import '../core/utils/draft.dart';
import '../core/utils/relative_time.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';
import 'projects/deployment_log_sheet.dart';

/// Adds a scheduled task, or shows one with its settings and its runs.
class ScheduledTaskPage extends StatefulWidget {
  const ScheduledTaskPage({
    super.key,
    required this.owner,
    this.task,
    this.containers,
    this.parentCrumbs = const [],
  });

  final ResourceOwner owner;

  /// Null to add one.
  final CronTask? task;

  /// The names to choose from; null when there is only one container.
  final List<String>? containers;
  final List<String> parentCrumbs;

  @override
  State<ScheduledTaskPage> createState() => _ScheduledTaskPageState();
}

class _ScheduledTaskPageState extends State<ScheduledTaskPage> {
  static const _presets = ['hourly', 'daily', 'weekly', 'monthly'];
  static const _pollEvery = Duration(seconds: 3);
  static const _shownAtFirst = 20;

  late CronTask? _task = widget.task;
  late final Draft _draft = Draft([
    const DraftField('name', DraftType.text, blank: Blank.error),
    DraftField(
      'command',
      DraftType.text,
      // Hidden from the token: empty then means unchanged.
      blank: _task?.hasCommand ?? true ? Blank.error : Blank.omit,
    ),
    const DraftField(
      'frequency',
      DraftType.text,
      blank: Blank.error,
      label: 'Schedule',
    ),
    DraftField(
      'container',
      DraftType.text,
      blank: _containerNames.length > 1 ? Blank.error : Blank.toNull,
    ),
    const DraftField('timeout', DraftType.integer, blank: Blank.error),
    const DraftField('use_shell', DraftType.boolean),
    const DraftField('enabled', DraftType.boolean),
  ], initial: _task?.raw ?? const {});
  late final DraftControllers _controllers = DraftControllers(_draft);
  bool _busy = false;

  List<CronExecution>? _executions;
  String? _executionsError;
  bool _showAll = false;
  Timer? _poll;

  /// Until when to look for the run that was just queued, and the newest run
  /// there was before it.
  DateTime? _awaitUntil;
  String? _newestBefore;

  List<String> get _containerNames => widget.containers ?? const [];

  @override
  void initState() {
    super.initState();
    if (_task == null) {
      // Coolify's defaults; edits, so that a new task sends them.
      _draft['timeout'] = '300';
      _draft['use_shell'] = true;
      _draft['enabled'] = true;
    } else {
      _loadExecutions();
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    _controllers.dispose();
    super.dispose();
  }

  Future<void> _loadExecutions() async {
    _poll?.cancel();
    try {
      final api = await CoolifyScope.of(context).client();
      final executions = await api.listCronExecutions(
        widget.owner,
        _task!.uuid,
      );
      if (!mounted) return;
      setState(() {
        _executions = executions;
        _executionsError = null;
      });
    } catch (error) {
      if (!mounted) return;
      // A failed refresh keeps what is on screen.
      if (_executions == null) {
        setState(() => _executionsError = apiErrorMessage(error));
      }
    }
    final newest = _executions?.firstOrNull;
    if (newest?.uuid != _newestBefore) _awaitUntil = null;
    final awaiting = _awaitUntil?.isAfter(DateTime.now()) ?? false;
    if (awaiting || (newest?.isRunning ?? false)) {
      _poll?.cancel();
      _poll = Timer(_pollEvery, _loadExecutions);
    }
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

  Future<void> _save() async {
    final task = _task;
    final changes = _draft.changeSet(creating: task == null);
    if (!changes.isValid) {
      AppToast.error(context, changes.message, title: 'Validation failed');
      return;
    }
    if (changes.isEmpty) {
      AppToast.info(context, 'Nothing to save.');
      return;
    }
    final body = changes.body.cast<String, dynamic>();
    late CronTask saved;
    final ok = await _do((api) async {
      saved = task == null
          ? await api.createCronTask(widget.owner, body)
          : await api.updateCronTask(widget.owner, task.uuid, body);
    }, 'Save failed');
    if (!ok || !mounted) return;
    AppToast.success(context, task == null ? 'Task added.' : 'Task saved.');
    if (task == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _task = saved;
      _draft.load(saved.raw);
      _controllers.pull();
    });
  }

  Future<void> _execute() async {
    final task = _task!;
    if (!await _do(
      (api) => api.executeCronTask(widget.owner, task.uuid),
      'Could not execute the task',
    )) {
      return;
    }
    if (!mounted) return;
    AppToast.success(context, 'Task queued.');
    _newestBefore = _executions?.firstOrNull?.uuid;
    _awaitUntil = DateTime.now().add(const Duration(seconds: 30));
    await _loadExecutions();
  }

  Future<void> _delete() async {
    final task = _task!;
    final confirmed = await confirmDestructive(
      context,
      title: 'Delete ${task.name}?',
      description:
          'The task and its execution history will be permanently deleted.',
      action: 'Delete task',
    );
    if (!confirmed || !mounted) return;
    if (!await _do(
      (api) => api.deleteCronTask(widget.owner, task.uuid),
      'Delete failed',
    )) {
      return;
    }
    if (!mounted) return;
    AppToast.success(context, 'Task deleted.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final task = _task;
    return Scaffold(
      endDrawer: const AppSidebarDrawer(),
      appBar: AppPageHeader(
        crumbs: [...widget.parentCrumbs, task?.name ?? 'New scheduled task'],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (task != null && task.disabledReason.isNotEmpty) ...[
                    _failing(task.disabledReason),
                    const SizedBox(height: 16),
                  ],
                  _form(),
                  if (task != null) ...[
                    const SizedBox(height: 16),
                    _runs(),
                    const SizedBox(height: 16),
                    CoolCard(
                      title: 'Delete scheduled task',
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ShadButton.destructive(
                          enabled: !_busy,
                          onPressed: _delete,
                          child: const Text('Delete task'),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            CoolSaveBar(
              child: ShadButton(
                key: const Key('task-save'),
                enabled: !_busy,
                onPressed: _save,
                child: Text(task == null ? 'Add task' : 'Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _failing(String reason) => CoolCard(
    title: 'Disabled because it keeps failing',
    child: Text(
      '$reason Fix the task, then enable it again.',
      style: TextStyle(
        fontSize: 13,
        height: 1.4,
        color: CoolifyTokens.of(context).error,
      ),
    ),
  );

  Widget _form() {
    const gap = SizedBox(height: 12);
    return CoolCard(
      title: 'Task configuration',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _input('name', 'Name', 'Database cleanup'),
          gap,
          _input(
            'command',
            'Command',
            _task?.hasCommand ?? true
                ? 'php artisan schedule:run'
                : 'Hidden: the token has no read:sensitive',
            maxLines: 4,
          ),
          gap,
          _input('frequency', 'Schedule', '0 0 * * * or daily'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final preset in _presets)
                ShadButton.outline(
                  size: ShadButtonSize.sm,
                  onPressed: () => _controllers['frequency'].text = preset,
                  child: Text(preset),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const HintText('Runs in the timezone of the server.'),
          if (widget.containers != null ||
              _draft.text('container').isNotEmpty) ...[
            gap,
            _container(),
          ],
          gap,
          _input('timeout', 'Timeout (seconds)', '300', number: true),
          const SizedBox(height: 14),
          _switch(
            'use_shell',
            'Run in a shell',
            'Needed for variables, pipes and redirects',
          ),
          const SizedBox(height: 14),
          _switch('enabled', 'Enabled', 'Runs on its schedule'),
        ],
      ),
    );
  }

  Widget _input(
    String key,
    String label,
    String placeholder, {
    int maxLines = 1,
    bool number = false,
  }) => ShadInputFormField(
    id: key,
    controller: _controllers[key],
    label: Text(label),
    placeholder: Text(placeholder),
    autocorrect: false,
    enableSuggestions: false,
    keyboardType: number ? TextInputType.number : null,
    minLines: 1,
    maxLines: maxLines,
  );

  Widget _container() {
    final value = _draft.text('container');
    final names = _containerNames;
    // The compose file could not be read, so there is nothing to choose from.
    if (names.isEmpty) return _input('container', 'Container', 'php');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CoolFieldLabel('Container'),
        const SizedBox(height: 8),
        ShadSelect<String>(
          key: const Key('task-container'),
          initialValue: value.isEmpty ? null : value,
          placeholder: const Text('Select…'),
          onChanged: (value) => setState(() => _draft['container'] = value),
          options: [
            for (final name in {...names, if (value.isNotEmpty) value})
              ShadOption(value: name, child: Text(name)),
          ],
          selectedOptionBuilder: (context, value) => Text(value),
        ),
      ],
    );
  }

  Widget _switch(String key, String title, String subtitle) => Row(
    children: [
      Expanded(
        child: CoolTitleBlock(title: title, subtitle: subtitle),
      ),
      const SizedBox(width: 12),
      ShadSwitch(
        key: Key(key),
        value: _draft.flag(key),
        onChanged: (value) => setState(() => _draft[key] = value),
      ),
    ],
  );

  Widget _runs() => CoolCard(
    title: 'Recent executions',
    actions: [
      ShadButton.outline(
        key: const Key('task-execute'),
        size: ShadButtonSize.sm,
        enabled: !_busy,
        onPressed: _execute,
        leading: const Icon(LucideIcons.play, size: 14),
        child: const Text('Execute now'),
      ),
    ],
    flush: true,
    child: _runList(),
  );

  Widget _runList() {
    if (_executionsError case final error?) {
      return RecordListError(
        title: 'Could not load the executions',
        message: error,
        onRetry: () {
          setState(() => _executionsError = null);
          _loadExecutions();
        },
      );
    }
    final executions = _executions;
    if (executions == null) return const RecordListSkeleton();
    if (executions.isEmpty) {
      return const CoolEmptyState(
        icon: LucideIcons.history,
        title: 'No executions yet',
        description:
            'Run this task now or wait for its next scheduled execution.',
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
            title: relativeTime(execution.startedAt),
            subtitle: switch (execution.seconds) {
              final seconds? when !execution.isRunning =>
                '${seconds.toStringAsFixed(1)} s',
              _ => null,
            },
            showDivider: more > 0 || i < shown.length - 1,
            onTap: () => _showOutput(execution),
            trailing: CoolStatus(
              label: switch (execution.status) {
                'success' => 'Success',
                'failed' => 'Failed',
                'running' => 'Running',
                final other => other,
              },
              tone: switch (execution.status) {
                'success' => CoolTone.success,
                'failed' => CoolTone.error,
                'running' => CoolTone.progress,
                _ => CoolTone.neutral,
              },
            ),
          ),
        if (more > 0)
          ShadButton.ghost(
            onPressed: () => setState(() => _showAll = true),
            child: Text('Show $more more'),
          ),
      ],
    );
  }

  void _showOutput(CronExecution execution) => showLogSheet(
    context,
    (context) => Padding(
      padding: const EdgeInsets.all(12),
      child: CoolLogView(
        title: 'Output',
        text: execution.output ?? '',
        expand: true,
        emptyText: execution.output == null
            ? 'Hidden: the API token has no read:sensitive permission.'
            : execution.isRunning
            ? 'Waiting for output…'
            : 'No output was recorded for this execution.',
        actions: [
          ShadButton.ghost(
            size: ShadButtonSize.sm,
            onPressed: () => Navigator.of(context).pop(),
            child: const Icon(LucideIcons.x, size: 16),
          ),
        ],
      ),
    ),
  );
}
