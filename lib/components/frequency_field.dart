import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'record_dialog.dart';

/// The presets and the input for when something runs.
class FrequencyField extends StatelessWidget {
  const FrequencyField({
    super.key,
    required this.controller,
    this.label = 'Frequency',
  });

  static const _presets = ['hourly', 'daily', 'weekly', 'monthly'];

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ShadInputFormField(
        id: 'frequency',
        controller: controller,
        label: Text(label),
        placeholder: const Text('0 0 * * * or daily'),
        autocorrect: false,
        enableSuggestions: false,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final preset in _presets)
            ShadButton.outline(
              size: ShadButtonSize.sm,
              onPressed: () => controller.text = preset,
              child: Text(preset),
            ),
        ],
      ),
      const SizedBox(height: 8),
      const HintText('Runs in the timezone of the server.'),
    ],
  );
}
