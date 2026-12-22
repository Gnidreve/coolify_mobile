import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';
import 'coolify_scope.dart';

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

  final EnvOwner owner;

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

class _EnvironmentVariableDialogState extends State<EnvironmentVariableDialog> {
  late final EnvVariable? _old = widget.variable;
  late final _key = TextEditingController(text: _old?.key);
  late final _value = TextEditingController(text: _old?.value);
  late final _comment = TextEditingController(text: _old?.comment);

  /// The options as the API names them, with Coolify's defaults.
  late final Map<String, bool> _options = {
    'is_multiline': _old?.isMultiline ?? false,
    'is_literal': _old?.isLiteral ?? false,
    if (widget.owner.kind == EnvOwnerKind.application) ...{
      'is_buildtime': _old?.isBuildtime ?? true,
      'is_runtime': _old?.isRuntime ?? true,
    },
  };
  late final Map<String, bool> _oldOptions;

  late bool _obscured = _old != null;
  bool _busy = false;
  String? _error;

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

  /// Runs [send] and closes with [done], or shows why it failed.
  Future<void> _run(
    Future<void> Function(CoolifyApi api) send,
    String done,
  ) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await send(await CoolifyScope.of(context).client());
      if (mounted) Navigator.of(context).pop(done);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = apiErrorMessage(error);
      });
    }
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
      setState(() => _error = problem);
      return;
    }

    if (old == null) {
      final body = _named(key, {
        'value': value,
        ..._options,
        if (comment.isNotEmpty) 'comment': comment,
      });
      return _run(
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
    return _run(
      (api) => api.updateEnvVariable(widget.owner, body),
      '$key saved.',
    );
  }

  Future<bool> _confirm(String title, String description, String action) async {
    final confirmed = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: Text(title),
        description: Text(description),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return confirmed == true && mounted;
  }

  Future<void> _lock() async {
    final key = _old!.key;
    if (!await _confirm(
      'Lock $key?',
      'The value will be hidden for good, here and in Coolify. It can still '
          'be replaced, but not unlocked. Unsaved changes are not saved.',
      'Lock',
    )) {
      return;
    }
    await _run(
      (api) => api.updateEnvVariable(
        widget.owner,
        _named(key, {'is_shown_once': true}),
      ),
      '$key locked.',
    );
  }

  Future<void> _delete() async {
    final old = _old!;
    if (!await _confirm(
      'Delete ${old.key}?',
      'The variable will be permanently deleted.',
      'Delete variable',
    )) {
      return;
    }
    await _run(
      (api) => api.deleteEnvVariable(widget.owner, old.uuid),
      '${old.key} deleted.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final old = _old;
    final note = _managed
        ? 'Coolify sets this variable from the domains. It cannot be changed '
              'here.'
        : (old?.isLocked ?? false)
        ? 'Locked: the value cannot be shown. Leave it empty to keep it.'
        : _hidden
        ? 'The API token may not read the value. Leave it empty to keep it.'
        : old == null &&
              widget.owner.kind == EnvOwnerKind.application &&
              !widget.preview
        ? 'Coolify also adds a copy for preview deployments.'
        : null;
    return CoolMenuDialog(
      title: old == null ? 'New variable' : old.key,
      maxWidth: 440,
      trailing: old == null || _managed
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!old.isLocked)
                  IconButton(
                    tooltip: 'Lock variable',
                    visualDensity: VisualDensity.compact,
                    onPressed: _busy ? null : _lock,
                    icon: Icon(LucideIcons.lock, size: 17, color: t.fgDim),
                  ),
                IconButton(
                  tooltip: 'Delete variable',
                  visualDensity: VisualDensity.compact,
                  onPressed: _busy ? null : _delete,
                  icon: Icon(LucideIcons.trash2, size: 17, color: t.error),
                ),
              ],
            ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  error,
                  style: TextStyle(fontSize: 12, height: 1.4, color: t.error),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ShadButton.ghost(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(_managed ? 'Close' : 'Cancel'),
                ),
                if (!_managed) ...[
                  const SizedBox(width: 8),
                  ShadButton(
                    key: const Key('env-save'),
                    enabled: !_busy,
                    onPressed: _busy ? null : _save,
                    child: Text(
                      _busy
                          ? 'Saving...'
                          : old == null
                          ? 'Add variable'
                          : 'Save',
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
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
              if (note != null) ...[
                const SizedBox(height: 8),
                Text(
                  note,
                  style: TextStyle(fontSize: 12, height: 1.4, color: t.fgFaint),
                ),
              ],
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

  static const _optionTexts = {
    'is_multiline': ('Multiline', 'The value has several lines'),
    'is_literal': ('Literal', r'Keep $ characters as they are'),
    'is_buildtime': ('Build time', 'Available during the build'),
    'is_runtime': ('Runtime', 'Available in the container'),
  };

  Widget _option(String key) {
    final (title, subtitle) = _optionTexts[key]!;
    return Row(
      children: [
        Expanded(
          child: CoolTitleBlock(title: title, subtitle: subtitle),
        ),
        const SizedBox(width: 12),
        ShadSwitch(
          key: Key(key),
          value: _options[key]!,
          onChanged: (value) => setState(() => _options[key] = value),
        ),
      ],
    );
  }
}
