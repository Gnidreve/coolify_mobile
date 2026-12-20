import 'package:flutter/widgets.dart';

import '../core/utils/draft.dart';

/// One [TextEditingController] per text-like field of a [Draft], kept in sync
/// with it: typing writes to the draft, and [pull] writes the draft back.
/// A page renders the fields with these and keeps no copy of the values.
class DraftControllers {
  DraftControllers(this.draft, {this.onChanged}) {
    for (final field in draft.fields) {
      if (field.type == DraftType.boolean) continue;
      final controller = TextEditingController(text: draft.text(field.key));
      controller.addListener(() => _typed(field.key, controller));
      _controllers[field.key] = controller;
    }
  }

  final Draft draft;

  /// Called when typing changed the draft, e.g. `setState`.
  final VoidCallback? onChanged;

  final Map<String, TextEditingController> _controllers = {};

  TextEditingController operator [](String key) =>
      _controllers[key] ??
      (throw ArgumentError.value(key, 'key', 'has no text controller'));

  void _typed(String key, TextEditingController controller) {
    // A move of the cursor notifies too; only text is a change.
    if (draft.text(key) == controller.text) return;
    draft[key] = controller.text;
    onChanged?.call();
  }

  /// Shows what the draft holds, after [Draft.load] or after setting a field
  /// from code.
  void pull() {
    for (final entry in _controllers.entries) {
      final text = draft.text(entry.key);
      if (entry.value.text != text) entry.value.text = text;
    }
  }

  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
  }
}
