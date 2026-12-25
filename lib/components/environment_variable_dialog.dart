import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';
import 'record_dialog.dart';
import 'switch_field.dart';

final _keyPattern = RegExp(r'^[A-Za-z_][A-Za-z0-9_.]*$');

/// Adds, changes, locks or deletes one variable. Resolves to what was done,
/// or null when nothing was.
class EnvironmentVariableDialog extends StatefulWidget {
  const EnvironmentVariableDialog({
    super.key,
    required this.scope,
    this.variable,
    this.preview = false,
    this.credential = false,
    this.taken = const {},
  });

  final VariableScope scope;

  /// Null to add one.
  final EnvVariable? variable;

  /// Belongs to the preview deployments of an application.
  final bool preview;

  /// The resource needs it: it cannot be empty and has no options.
  final bool credential;

  /// Names in use.
  final Set<String> taken;

  @override
  State<EnvironmentVariableDialog> createState() =>
      _EnvironmentVariableDialogState();
}

class _EnvironmentVariableDialogState extends State<EnvironmentVariableDialog>
    with RecordDialog {
  VariableScope get _scope => widget.scope;
  late final EnvVariable? _old = widget.variable;
  late final _key = TextEditingController(text: _old?.key);
  late final _value = TextEditingController(text: _old?.value);
  late final _comment = TextEditingController(text: _old?.comment);

  /// The options as the API names them, with Coolify's defaults.
  late final Map<String, bool> _options = {
    'is_multiline': _old?.isMultiline ?? false,
    'is_literal': _old?.isLiteral ?? false,
    if (_scope.hasStages) ...{
      'is_buildtime': _old?.isBuildtime ?? true,
      'is_runtime': _old?.isRuntime ?? true,
    },
  };
  late final Map<String, bool> _oldOptions;

  late bool _obscured = _old != null;

  bool get _managed => _old != null && _scope.manages(_old.key);

  /// Coolify finds the variable of a resource by its name, which is fixed.
  bool get _canName => _old == null || (_scope.isShared && !_managed);

  /// The value is there but the API does not tell it.
  bool get _hidden => _old != null && _old.value == null;

  @override
  void initState() {
    super.initState();
    // Before anything can change them.
    _oldOptions = {..._options};
  }

  @override
  void dispose() {
    _key.dispose();
    _value.dispose();
    _comment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final old = _old;
    final key = _key.text.trim();
    // Never trimmed: blanks and line breaks can be part of a value.
    final value = _value.text;
    final comment = _comment.text.trim();

    final renamed = _canName && key != old?.key;
    final problem = renamed && !_keyPattern.hasMatch(key)
        ? 'The name may have letters, digits, _ and . and must not start '
              'with a digit.'
        : renamed && widget.taken.contains(key)
        ? '$key already exists.'
        : widget.credential && value.isEmpty && !_hidden
        ? '$key must not be empty.'
        : null;
    if (problem != null) {
      refuse(problem);
      return;
    }

    if (old == null) {
      final body = {
        'key': key,
        if (widget.preview) 'is_preview': true,
        'value': value,
        ..._options,
        if (comment.isNotEmpty) 'comment': comment,
      };
      return submit(
        (api) => api.createEnvVariable(_scope, body),
        '$key added.',
      );
    }

    final changes = <String, Object?>{
      if (renamed) 'key': key,
      if (_hidden ? value.isNotEmpty : value != old.value) 'value': value,
      for (final MapEntry(:key, :value) in _options.entries)
        if (value != _oldOptions[key]) key: value,
      if (comment != old.comment) 'comment': comment.isEmpty ? null : comment,
    };
    if (changes.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    return submit(
      (api) => api.updateEnvVariable(_scope, old, changes),
      '$key saved.',
    );
  }

  Future<void> _lock() async {
    final old = _old!;
    final key = old.key;
    if (!await confirmDestructive(
      context,
      title: 'Lock $key?',
      description:
          'The value will be hidden for good, here and in Coolify. It can still '
          'be replaced, but not unlocked. Unsaved changes are not saved.',
      action: 'Lock',
    )) {
      return;
    }
    if (!mounted) return;
    await submit(
      (api) => api.updateEnvVariable(_scope, old, {'is_shown_once': true}),
      '$key locked.',
    );
  }

  Future<void> _delete() async {
    final old = _old!;
    if (!await confirmDestructive(
      context,
      title: 'Delete ${old.key}?',
      description: _scope.isShared
          ? 'The variable will be permanently deleted. Resources that use '
                '${_scope.reference(old.key)} no longer get a value from it.'
          : 'The variable will be permanently deleted.',
      action: 'Delete variable',
    )) {
      return;
    }
    if (!mounted) return;
    await submit(
      (api) => api.deleteEnvVariable(_scope, old),
      '${old.key} deleted.',
    );
  }

  Future<void> _copyReference(String key) async {
    final reference = _scope.reference(key);
    await Clipboard.setData(ClipboardData(text: reference));
    if (mounted) AppToast.success(context, '$reference copied.');
  }

  @override
  Widget build(BuildContext context) {
    final old = _old;
    final note = _managed
        ? 'Coolify sets this variable ${_scope.isShared ? 'itself' : 'from the domains'}. '
              'It cannot be changed here.'
        : (old?.isLocked ?? false)
        ? 'Locked: the value cannot be shown. Leave it empty to keep it.'
        : _hidden
        ? 'The API token may not read the value. Leave it empty to keep it.'
        : old == null && _scope.hasStages && !widget.preview
        ? 'Coolify also adds a copy for preview deployments.'
        : null;
    final canChange = !_managed;
    return CoolDialog(
      title: old != null
          ? old.key
          : _scope.isShared
          ? 'New Shared Variable'
          : 'New Environment Variable',
      subtitle: switch (_scope.sharedBy) {
        final sharedBy? => 'Shared by the $sharedBy',
        _ when widget.preview => 'Preview deployments',
        _ when _scope.hasStages => 'Production',
        _ => null,
      },
      problem: problem,
      leading: old == null || _managed
          ? null
          : RecordDialogIcon(
              icon: LucideIcons.trash2,
              tooltip: 'Delete variable',
              onPressed: busy ? null : _delete,
              destructive: true,
            ),
      actions: [
        if (canChange) saveButton(old == null ? 'Add variable' : 'Save', _save),
      ],
      children: [
        if (_canName)
          CoolField(
            label: 'Name',
            child: ShadInputFormField(
              id: 'env_key',
              controller: _key,
              onChanged: (_) => setState(() {}),
              placeholder: const Text('NODE_ENV'),
              style: _mono,
              autocorrect: false,
              enableSuggestions: false,
            ),
          ),
        if (old != null && _scope.isShared) _reference(old.key),
        _valueField(note),
        if (canChange) ...[
          CoolField(
            label: 'Comment',
            child: ShadInputFormField(
              id: 'env_comment',
              controller: _comment,
              placeholder: const Text('Optional note'),
              maxLength: 256,
            ),
          ),
          if (!widget.credential) ...[
            _choice('is_multiline', 'Value type', const {
              false: 'Single line',
              true: 'Multiline',
            }),
            _choice('is_literal', 'Interpolation', const {
              false: r'Interpolate $VARIABLES',
              true: 'Literal',
            }),
            if (_scope.hasStages) ...[
              _stage(
                'is_buildtime',
                'Build time',
                'Available during build (a change needs a rebuild)',
                'Not available during build',
              ),
              _stage(
                'is_runtime',
                'Runtime',
                'Available in the container',
                'Not available in the container',
              ),
            ],
          ],
        ],
      ],
    );
  }

  static const _mono = TextStyle(
    fontFamily: CoolifyTokens.fontMono,
    fontSize: 13,
  );

  /// What resources write to use the variable, to copy.
  Widget _reference(String key) {
    final t = CoolifyTokens.of(context);
    final reference = _scope.reference(key);
    return CoolField(
      label: 'Use it in a resource as',
      // Only once it matters.
      hint: _key.text.trim() == key
          ? null
          : 'Resources that use the old name are not changed.',
      child: Material(
        color: t.log,
        shape: RoundedRectangleBorder(
          borderRadius: CoolifyTokens.radiusControl,
          side: BorderSide(color: t.wellBorder),
        ),
        child: Tooltip(
          message: 'Copy $reference',
          child: InkWell(
            borderRadius: CoolifyTokens.radiusControl,
            onTap: () => _copyReference(key),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      reference,
                      style: _mono.copyWith(color: t.fgDim),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(LucideIcons.copy, size: 16, color: t.fgFaint),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _valueField(String? note) {
    final t = CoolifyTokens.of(context);
    final old = _old;
    // A single line would drop the line breaks of the value.
    final multiline = _options['is_multiline']! || _value.text.contains('\n');
    final obscured = _obscured && !_hidden;
    final eye = old == null || _hidden
        ? null
        : Tooltip(
            message: _obscured ? 'Show value' : 'Hide value',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _obscured = !_obscured),
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Icon(
                  _obscured ? LucideIcons.eye : LucideIcons.eyeOff,
                  size: 18,
                  color: t.fgDim,
                ),
              ),
            ),
          );
    return CoolField(
      label: 'Value',
      hint: note,
      trailing: old == null || old.isLocked || _managed
          ? null
          : Tooltip(
              message: 'Lock variable',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: busy ? null : _lock,
                child: Row(
                  spacing: 5,
                  children: [
                    Icon(LucideIcons.lock, size: 13, color: t.fgFaint),
                    Text(
                      'Lock',
                      style: TextStyle(fontSize: 13, color: t.fgFaint),
                    ),
                  ],
                ),
              ),
            ),
      child: obscured
          // Not the value itself, whose length would show.
          ? ShadInputFormField(
              key: const ValueKey('env-obscured'),
              id: 'env_obscured',
              initialValue: _value.text.isEmpty ? '' : '••••••••',
              placeholder: const Text('Empty'),
              readOnly: true,
              onPressed: () => setState(() => _obscured = false),
              trailing: eye,
            )
          : ShadInputFormField(
              key: const ValueKey('env-value'),
              id: 'env_value',
              controller: _value,
              readOnly: _managed,
              placeholder: _hidden ? const Text('Enter a new value') : null,
              style: _mono,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: multiline
                  ? TextInputType.multiline
                  : TextInputType.text,
              minLines: multiline ? 4 : 1,
              maxLines: multiline ? 10 : 1,
              trailing: eye,
            ),
    );
  }

  Widget _choice(String key, String label, Map<bool, String> options) =>
      CoolField(
        label: label,
        child: CoolSegmented<bool>(
          key: Key(key),
          label: label,
          value: _options[key]!,
          options: options,
          expand: true,
          onChanged: (value) => setState(() => _options[key] = value),
        ),
      );

  Widget _stage(String key, String label, String on, String off) => SwitchField(
    switchKey: Key(key),
    label: label,
    hint: _options[key]! ? on : off,
    value: _options[key]!,
    onChanged: (value) => setState(() => _options[key] = value),
  );
}
