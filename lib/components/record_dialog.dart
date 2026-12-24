import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../design/coolify_tokens.dart';
import 'coolify_scope.dart';

/// Asks before something that cannot be taken back.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String description,
  required String action,
  String cancel = 'Cancel',
}) async {
  final confirmed = await showShadDialog<bool>(
    context: context,
    builder: (context) => ShadDialog.alert(
      title: Text(title),
      description: Text(description),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancel),
        ),
        ShadButton.destructive(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// For a dialog that saves one record by itself: it closes with a sentence
/// about what was done, and stays open with the reason when that failed.
mixin RecordDialog<T extends StatefulWidget> on State<T> {
  bool busy = false;
  String? problem;

  void refuse(String reason) => setState(() => problem = reason);

  Future<void> submit(
    Future<void> Function(CoolifyApi api) send,
    String done,
  ) async {
    if (busy) return;
    setState(() {
      busy = true;
      problem = null;
    });
    try {
      await send(await CoolifyScope.of(context).client());
      if (mounted) Navigator.of(context).pop(done);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        busy = false;
        problem = apiErrorMessage(error);
      });
    }
  }

  /// The problem, if any, above Cancel and [label]; only Close without
  /// [onSave].
  Widget footer({required String label, VoidCallback? onSave}) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (problem case final problem?)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              problem,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: CoolifyTokens.of(context).error,
              ),
            ),
          ),
        // The buttons stack when a label is too long for one line.
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: [
            ShadButton.ghost(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(onSave == null ? 'Close' : 'Cancel'),
            ),
            if (onSave != null)
              ShadButton(
                key: const Key('record-save'),
                enabled: !busy,
                onPressed: busy ? null : onSave,
                child: Text(busy ? 'Saving...' : label),
              ),
          ],
        ),
      ],
    ),
  );
}

/// A small icon in the title row of a dialog.
class RecordDialogIcon extends StatelessWidget {
  const RecordDialogIcon({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.destructive = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
      icon: Icon(icon, size: 17, color: destructive ? t.error : t.fgDim),
    );
  }
}

/// Quiet text that explains a field or a state.
class HintText extends StatelessWidget {
  const HintText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 12,
      height: 1.4,
      color: CoolifyTokens.of(context).fgFaint,
    ),
  );
}
