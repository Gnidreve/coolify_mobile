import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';

/// A list of names that the API takes as one text with commas.
class ChipsField extends StatefulWidget {
  const ChipsField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.placeholder,
  });

  final String label;

  /// Only read once; give the field another key to replace what is in it.
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? placeholder;

  @override
  State<ChipsField> createState() => _ChipsFieldState();
}

class _ChipsFieldState extends State<ChipsField> {
  late List<String> _names = _split(widget.initialValue);
  final _input = TextEditingController();

  static List<String> _split(String text) => {
    for (final name in text.split(','))
      if (name.trim().isNotEmpty) name.trim(),
  }.toList();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// What is typed but not added yet counts, or saving would lose it.
  void _report() =>
      widget.onChanged(_split([..._names, _input.text].join(',')).join(','));

  void _add() {
    setState(() => _names = _split([..._names, _input.text].join(',')));
    _input.clear();
    _report();
  }

  void _remove(String name) {
    setState(() => _names = [..._names]..remove(name));
    _report();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CoolFieldLabel(widget.label),
      const SizedBox(height: 8),
      if (_names.isNotEmpty) ...[
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (final name in _names) _chip(name)],
        ),
        const SizedBox(height: 8),
      ],
      Row(
        children: [
          Expanded(
            child: ShadInput(
              key: const Key('chips-input'),
              controller: _input,
              autocorrect: false,
              enableSuggestions: false,
              placeholder: widget.placeholder == null
                  ? null
                  : Text(widget.placeholder!),
              onChanged: (text) => text.contains(',') ? _add() : _report(),
              onSubmitted: (_) => _add(),
            ),
          ),
          const SizedBox(width: 8),
          ShadButton.outline(
            key: const Key('chips-add'),
            onPressed: _add,
            child: const Text('Add'),
          ),
        ],
      ),
    ],
  );

  Widget _chip(String name) {
    final t = CoolifyTokens.of(context);
    return Container(
      padding: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        color: t.hover,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: t.fg),
            ),
          ),
          IconButton(
            tooltip: 'Remove $name',
            visualDensity: VisualDensity.compact,
            onPressed: () => _remove(name),
            icon: Icon(LucideIcons.x, size: 14, color: t.fgDim),
          ),
        ],
      ),
    );
  }
}
