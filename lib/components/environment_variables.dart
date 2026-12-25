/// The environment variables of a resource, or shared by several.
library;

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'token_permissions.dart';
import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';
import 'coolify_scope.dart';
import 'environment_variable_dialog.dart';
import 'record_dialog.dart';
import 'record_list.dart';

/// Lists the variables of [scope]; each is edited in its own dialog and saved
/// from there.
class EnvironmentVariablesSection extends StatefulWidget {
  EnvironmentVariablesSection({
    super.key,
    required ResourceOwner owner,
    this.credentials = const {},
  }) : scope = VariableScope.resource(owner);

  const EnvironmentVariablesSection.shared({super.key, required this.scope})
    : credentials = const {};

  final VariableScope scope;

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

  VariableScope get _scope => widget.scope;

  /// Coolify's API took the fields of shared variables later than the list.
  bool get _canAdd =>
      !_scope.isShared ||
      CoolifyScope.of(context).server.takes('POST', _scope.path, 'key');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_error != null) setState(() => _error = null);
    try {
      final api = await CoolifyScope.of(context).client();
      final variables = await api.listEnvVariables(_scope);
      if (mounted) setState(() => _variables = variables);
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error));
    }
  }

  Future<void> _open([EnvVariable? variable]) async {
    final done = await showDialog<String>(
      context: context,
      builder: (_) => EnvironmentVariableDialog(
        scope: _scope,
        variable: variable,
        preview: _preview,
        credential: widget.credentials.contains(variable?.key),
        taken: {for (final other in _shown) other.key},
      ),
    );
    if (done == null || !mounted) return;
    AppToast.success(
      context,
      '$done ${_scope.isShared
          ? 'Redeploy the resources that use it'
          : _scope.hasStages
          ? 'Redeploy'
          : 'Restart'} to apply.',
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
        if (_scope.hasStages) ...[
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
        if (!_canAdd) ...[
          const HintText('Adding and changing them here needs Coolify 4.6.0.'),
          const SizedBox(height: 12),
        ],
        CoolCard(
          title: _scope.isShared ? 'Variables' : 'Environment variables',
          actions: [
            NeedsPermission.write(
              child: ShadButton.outline(
                key: const Key('env-add'),
                size: ShadButtonSize.sm,
                enabled: _variables != null && _canAdd,
                onPressed: _open,
                leading: const Icon(LucideIcons.plus, size: 14),
                child: const Text('Add variable'),
              ),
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
        title: _scope.isShared
            ? 'No shared variables'
            : 'No environment variables',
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
              scope: _scope,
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
    required this.scope,
    required this.showDivider,
    required this.onTap,
  });

  final EnvVariable variable;

  final VariableScope scope;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final traits = [
      if (scope.manages(variable.key))
        'Managed by Coolify'
      else ...[
        if (scope.hasStages && variable.isBuildtime) 'Build time',
        if (scope.hasStages && variable.isRuntime) 'Runtime',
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
