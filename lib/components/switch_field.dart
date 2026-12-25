import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design/coolify_widgets.dart';
import 'record_dialog.dart';

/// A label with a hint below it, and a switch at the end of the row.
class SwitchField extends StatelessWidget {
  const SwitchField({
    super.key,
    this.switchKey,
    required this.label,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  final Key? switchKey;
  final String label;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [CoolFieldLabel(label), HintText(hint)],
        ),
      ),
      const SizedBox(width: 12),
      ShadSwitch(key: switchKey, value: value, onChanged: onChanged),
    ],
  );
}
