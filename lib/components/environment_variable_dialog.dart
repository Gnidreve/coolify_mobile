import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../design/coolify_widgets.dart';
import 'choice_field.dart';
import 'record_dialog.dart';

final _keyPattern = RegExp(r'^[A-Za-z_][A-Za-z0-9_.]*$');

/// Adds, changes, locks or deletes one variable. Resolves to what was done,
/// or null when nothing was.
class EnvironmentVariableDialog extends StatefulWidget {
  const EnvironmentVariableDialog({
    super.key,
    required this.owner,
    this.variable,
    this.preview = false,
    this.credential = false,
    this.taken = const {},
  });

  final ResourceOwner owner;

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
  late final EnvVariable? _old = widget.variable;
  late final _key = TextEditingController(text: _old?.key);
  late final _value = TextEditingController(text: _old?.value);
  late final _comment = TextEditingController(text: _old?.comment);

  /// The options as the API names them, with Coolify's defaults.
  late final Map<String, bool> _options = {
    'is_multiline': _old?.isMultiline ?? false,
    'is_literal': _old?.isLiteral ?? false,
    if (widget.owner.kind == OwnerKind.application) ...{
      'is_buildtime': _old?.isBuildtime ?? true,
      'is_runtime': _old?.isRuntime ?? true,
    },
  };
  late final Map<String, bool> _oldOptions;

  late bool _obscured = _old != null;

  bool get _managed => _old?.isManaged ?? false;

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

  JsonMap _named(String key, JsonMap body) => {
    'key': key,
    if (widget.preview) 'is_preview': true,
    ...body,
  };

  Future<void> _save() async {
    final old = _old;
    final key = _key.text.trim();
    // Never trimmed: blanks and line breaks can be part of a value.
    final value = _value.text;
    final comment = _comment.text.trim();

    final problem = old == null && !_keyPattern.hasMatch(key)
        ? 'The name may have letters, digits, _ and . and must not start '
              'with a digit.'
        : old == null && widget.taken.contains(key)
        ? '$key already exists.'
        : widget.credential && value.isEmpty && !_hidden
        ? '$key must not be empty.'
        : null;
    if (problem != null) {
      refuse(problem);
      return;
    }

    if (old == null) {
      final body = _named(key, {
        'value': value,
        ..._options,
        if (comment.isNotEmpty) 'comment': comment,
      });
      return submit(
        (api) => api.createEnvVariable(widget.owner, body),
        '$key added.',
      );
    }

    final changes = <String, Object?>{
      if (_hidden ? value.isNotEmpty : value != old.value) 'value': value,
      for (final MapEntry(:key, :value) in _options.entries)
        if (value != _oldOptions[key]) key: value,
      if (comment != old.comment) 'comment': comment.isEmpty ? null : comment,
    };
    if (changes.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    final body = _named(key, changes);
    return submit(
      (api) => api.updateEnvVariable(widget.owner, body),
      '$key saved.',
    );
  }

  Future<void> _lock() async {
    final key = _old!.key;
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
      (api) => api.updateEnvVariable(
        widget.owner,
        _named(key, {'is_shown_once': true}),
      ),
      '$key locked.',
    );
  }

  Future<void> _delete() async {
    final old = _old!;
    if (!await confirmDestructive(
      context,
      title: 'Delete ${old.key}?',
      description: 'The variable will be permanently deleted.',
      action: 'Delete variable',
    )) {
      return;
    }
    if (!mounted) return;
    await submit(
      (api) => api.deleteEnvVariable(widget.owner, old.uuid),
      '${old.key} deleted.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final old = _old;
    final note = _managed
        ? 'Coolify sets this variable from the domains. It cannot be changed '
              'here.'
        : (old?.isLocked ?? false)
        ? 'Locked: the value cannot be shown. Leave it empty to keep it.'
        : _hidden
        ? 'The API token may not read the value. Leave it empty to keep it.'
        : old == null &&
              widget.owner.kind == OwnerKind.application &&
              !widget.preview
        ? 'Coolify also adds a copy for preview deployments.'
        : null;
    return CoolMenuDialog(
      title: old == null ? 'New Environment Variable' : old.key,
      maxWidth: 440,
      trailing: old == null || _managed
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!old.isLocked)
                  RecordDialogIcon(
                    icon: LucideIcons.lock,
                    tooltip: 'Lock variable',
                    onPressed: busy ? null : _lock,
                  ),
                RecordDialogIcon(
                  icon: LucideIcons.trash2,
                  tooltip: 'Delete variable',
                  onPressed: busy ? null : _delete,
                  destructive: true,
                ),
              ],
            ),
      footer: footer(
        label: old == null ? 'Add variable' : 'Save',
        onSave: _managed ? null : _save,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (old == null) ...[
                ShadInputFormField(
                  id: 'env_key',
                  controller: _key,
                  label: const Text('Name'),
                  placeholder: const Text('NODE_ENV'),
                  autocorrect: false,
                  enableSuggestions: false,
                ),
                const SizedBox(height: 12),
              ],
              _valueField(),
              if (note != null) ...[const SizedBox(height: 8), HintText(note)],
              if (!_managed) ...[
                const SizedBox(height: 12),
                ShadInputFormField(
                  id: 'env_comment',
                  controller: _comment,
                  label: const Text('Comment'),
                  placeholder: const Text('Optional note'),
                  maxLength: 256,
                ),
                if (!widget.credential)
                  for (final key in _options.keys) ...[
                    const SizedBox(height: 14),
                    _option(key),
                  ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _valueField() {
    // A single line would drop the line breaks of the value.
    final multiline = _options['is_multiline']! || _value.text.contains('\n');
    final obscured = _obscured && !_hidden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: CoolFieldLabel('Value')),
            if (_old != null && !_hidden)
              IconButton(
                tooltip: _obscured ? 'Show value' : 'Hide value',
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() => _obscured = !_obscured),
                icon: Icon(
                  _obscured ? LucideIcons.eye : LucideIcons.eyeOff,
                  size: 16,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (obscured)
          // Not the value itself, whose length would show.
          ShadInputFormField(
            key: const ValueKey('env-obscured'),
            id: 'env_obscured',
            initialValue: _value.text.isEmpty ? '' : '••••••••',
            placeholder: const Text('Empty'),
            readOnly: true,
            onPressed: () => setState(() => _obscured = false),
          )
        else
          ShadInputFormField(
            key: const ValueKey('env-value'),
            id: 'env_value',
            controller: _value,
            readOnly: _managed,
            placeholder: _hidden ? const Text('Enter a new value') : null,
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: multiline
                ? TextInputType.multiline
                : TextInputType.text,
            minLines: multiline ? 4 : 1,
            maxLines: multiline ? 10 : 1,
          ),
      ],
    );
  }

  /// Coolify's listboxes for the options.
  static const _choices = <String, (String, List<(bool, String)>)>{
    'is_multiline': (
      'Value type',
      [(false, 'Single line'), (true, 'Multiline')],
    ),
    'is_literal': (
      'Interpolation',
      [
        (false, r'Interpolate $VARIABLES'),
        (true, r'Literal (keep $ characters as-is)'),
      ],
    ),
    'is_buildtime': (
      'Build time',
      [
        (true, 'Available during build (a change needs a rebuild)'),
        (false, 'Not available during build'),
      ],
    ),
    'is_runtime': (
      'Runtime',
      [
        (true, 'Available in the container'),
        (false, 'Not available in the container'),
      ],
    ),
  };

  Widget _option(String key) {
    final (label, options) = _choices[key]!;
    return ChoiceField<bool>(
      key: Key(key),
      label: label,
      value: _options[key]!,
      options: options,
      onChanged: (value) => setState(() => _options[key] = value),
    );
  }
}
