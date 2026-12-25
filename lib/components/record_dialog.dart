import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';
import 'coolify_scope.dart';

/// Asks before something that cannot be taken back.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String description,
  required String action,
  String cancel = 'Cancel',
  List<Widget> details = const [],
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => ConfirmDialog(
      title: title,
      description: description,
      action: action,
      cancel: cancel,
      details: details,
      onConfirm: () => Navigator.of(context).pop(true),
    ),
  );
  return confirmed == true;
}

/// What [confirmDestructive] shows; by itself when there is more to answer
/// than yes or no.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.description,
    required this.action,
    this.cancel = 'Cancel',
    this.details = const [],
    required this.onConfirm,
  });

  final String title;
  final String description;
  final String action;
  final String cancel;

  /// Below the description, e.g. options.
  final List<Widget> details;

  /// Null while it may not be confirmed yet.
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) => CoolDialog(
    title: title,
    actions: [
      ShadButton.outline(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(cancel),
      ),
      ShadButton.destructive(
        enabled: onConfirm != null,
        onPressed: onConfirm,
        child: Text(action),
      ),
    ],
    children: [
      Text(
        description,
        style: TextStyle(
          fontSize: 14,
          height: 1.45,
          color: CoolifyTokens.of(context).fgDim,
        ),
      ),
      ...details,
    ],
  );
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

  Widget saveButton(String label, VoidCallback onSave) => ShadButton(
    key: const Key('record-save'),
    enabled: !busy,
    onPressed: onSave,
    child: Text(busy ? 'Saving...' : label),
  );
}

/// A small icon in the bottom row of a dialog.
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
