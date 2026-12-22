import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design/coolify_widgets.dart';

/// A labelled select, as the listboxes in Coolify's forms.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;

  /// Null, or a value that is no option, while nothing is chosen.
  final T? value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  String _labelOf(T value) =>
      options.where((option) => option.$1 == value).firstOrNull?.$2 ?? '$value';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CoolFieldLabel(label),
      const SizedBox(height: 8),
      ShadSelect<T>(
        initialValue: value,
        // Required by ShadSelect whenever no value is selected.
        placeholder: const Text('Select…'),
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
        options: [
          for (final (value, label) in options)
            ShadOption(value: value, child: Text(label)),
        ],
        selectedOptionBuilder: (context, value) =>
            Text(_labelOf(value), maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    ],
  );
}
