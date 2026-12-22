/// The environment variables of an application, database or service.
library;

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';
import 'coolify_scope.dart';
import 'environment_variable_dialog.dart';
import 'record_dialog.dart';
import 'record_list.dart';

/// Lists the variables of [owner]; each is edited in its own dialog and saved
/// from there.
class EnvironmentVariablesSection extends StatefulWidget {
  const EnvironmentVariablesSection({
    super.key,
    required this.owner,
    this.credentials = const {},
  });

  final ResourceOwner owner;

  /// Names the resource cannot do without, such as the password of a Redis.
  final Set<String> credentials;

  @override
  State<EnvironmentVariablesSection> createState() =>
      _EnvironmentVariablesSectionState();
}

class _EnvironmentVariablesSectionState
    extends State<EnvironmentVariablesSection> {
  List<EnvVariable>? _variables;
  String? _error;
  bool _preview = false;
  String _search = '';

  bool get _isApplication => widget.owner.kind == OwnerKind.application;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_error != null) setState(() => _error = null);
    try {
      final api = await CoolifyScope.of(context).client();
      final variables = await api.listEnvVariables(widget.owner);
      if (mounted) setState(() => _variables = variables);
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error));
    }
  }

  Future<void> _open([EnvVariable? variable]) async {
    final done = await showDialog<String>(
      context: context,
      builder: (_) => EnvironmentVariableDialog(
        owner: widget.owner,
        variable: variable,
        preview: _preview,
        credential: widget.credentials.contains(variable?.key),
        taken: {for (final other in _shown) other.key},
      ),
    );
    if (done == null || !mounted) return;
    AppToast.success(
      context,
      '$done ${_isApplication ? 'Redeploy' : 'Restart'} to apply.',
    );
    await _load();
  }

  /// Those of the chosen environment, before the search.
  List<EnvVariable> get _shown => [
    for (final variable in _variables ?? const <EnvVariable>[])
      if (variable.isPreview == _preview) variable,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isApplication) ...[
          ShadTabs<bool>(
            value: _preview,
            onChanged: (value) => setState(() => _preview = value),
            tabs: const [
              ShadTab(
                value: false,
                content: SizedBox.shrink(),
                child: CoolTabLabel('Production'),
              ),
              ShadTab(
                value: true,
                content: SizedBox.shrink(),
                child: CoolTabLabel('Preview deployments'),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        CoolCard(
          title: 'Environment variables',
          actions: [
            ShadButton.outline(
              key: const Key('env-add'),
              size: ShadButtonSize.sm,
              enabled: _variables != null,
              onPressed: _open,
              leading: const Icon(LucideIcons.plus, size: 14),
              child: const Text('Add variable'),
            ),
          ],
          flush: true,
          child: _content(context),
        ),
      ],
    );
  }

  Widget _content(BuildContext context) {
    if (_error case final error?) {
      return RecordListError(
        title: 'Could not load the variables',
        message: error,
        onRetry: _load,
      );
    }
    if (_variables == null) return const RecordListSkeleton(rows: 4);
    final all = _shown;
    if (all.isEmpty) {
      return CoolEmptyState(
        icon: LucideIcons.variable,
        title: 'No environment variables',
        description: _preview
            ? 'Preview deployments have no variables of their own.'
            : 'Add the first one.',
      );
    }
    final needle = _search.trim().toLowerCase();
    final variables = [
      for (final variable in all)
        if ('${variable.key} ${variable.comment}'.toLowerCase().contains(
          needle,
        ))
          variable,
    ];
    final unreadable = all.any((v) => v.value == null && !v.isLocked);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (unreadable)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: const HintText(
              'Values are hidden: the API token has no read:sensitive '
              'permission. They can still be replaced.',
            ),
          ),
        // Short lists need no search; once used it has to stay.
        if (all.length > 8 || needle.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
            child: ShadInput(
              key: const Key('env-search'),
              placeholder: const Text('Search'),
              autocorrect: false,
              onChanged: (value) => setState(() => _search = value),
            ),
          ),
        if (variables.isEmpty)
          const CoolEmptyState(title: 'Nothing found')
        else
          for (final (i, variable) in variables.indexed)
            _VariableRow(
              variable: variable,
              showStages: _isApplication,
              showDivider: i < variables.length - 1,
              onTap: () => _open(variable),
            ),
      ],
    );
  }
}

class _VariableRow extends StatelessWidget {
  const _VariableRow({
    required this.variable,
    required this.showStages,
    required this.showDivider,
    required this.onTap,
  });

  final EnvVariable variable;

  /// Build time and runtime only exist for applications.
  final bool showStages;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final traits = [
      if (variable.isManaged)
        'Managed by Coolify'
      else ...[
        if (showStages && variable.isBuildtime) 'Build time',
        if (showStages && variable.isRuntime) 'Runtime',
        if (variable.isLiteral) 'Literal',
        if (variable.isMultiline) 'Multiline',
      ],
    ].join(' · ');
    return CoolListRow(
      title: variable.key,
      subtitle: variable.comment,
      meta: traits,
      showDivider: showDivider,
      onTap: onTap,
      trailing: variable.isMissing
          ? Text('Required', style: TextStyle(fontSize: 12, color: t.error))
          : Icon(
              variable.isLocked ? LucideIcons.lock : LucideIcons.chevronRight,
              size: 16,
              color: t.fgFaint,
              semanticLabel: variable.isLocked ? 'Locked' : null,
            ),
    );
  }
}
