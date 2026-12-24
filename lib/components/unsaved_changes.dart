import 'package:flutter/material.dart';

import 'record_dialog.dart';

/// Asks before a form that holds unsaved changes goes away.
///
/// The back button is handled here. Code that leaves in another way, such as
/// the sidebar, asks [confirmLeave] first: `popUntil` passes every
/// [PopScope] by. Closing a page with `Navigator.pop`, as after saving, never
/// asks.
class UnsavedChanges extends StatefulWidget {
  const UnsavedChanges({super.key, required this.isDirty, required this.child});

  /// Read at the moment of leaving, so typing needs no rebuild.
  final bool Function() isDirty;
  final Widget child;

  static final List<_UnsavedChangesState> _open = [];

  /// Whether the forms may go away: at once when there is nothing to lose,
  /// else as the user decides. [samePage] looks only at the page of [context],
  /// for switching between its sections.
  static Future<bool> confirmLeave(
    BuildContext context, {
    bool samePage = false,
  }) async {
    final route = samePage ? ModalRoute.of(context) : null;
    final dirty = _open.any(
      (form) =>
          (!samePage || form._route == route) &&
          form.mounted &&
          form.widget.isDirty(),
    );
    if (!dirty) return true;
    return confirmDestructive(
      context,
      title: 'Discard changes?',
      description: 'Your changes have not been saved.',
      action: 'Discard',
      cancel: 'Keep editing',
    );
  }

  @override
  State<UnsavedChanges> createState() => _UnsavedChangesState();
}

class _UnsavedChangesState extends State<UnsavedChanges> {
  ModalRoute<Object?>? _route;

  @override
  void initState() {
    super.initState();
    UnsavedChanges._open.add(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    UnsavedChanges._open.remove(this);
    super.dispose();
  }

  Future<void> _back(bool didPop, Object? result) async {
    if (didPop) return;
    // Every form of a page is told; one of them asks for all.
    final first = UnsavedChanges._open.firstWhere(
      (form) => form._route == _route,
    );
    if (first != this) return;
    final navigator = Navigator.of(context);
    // An open sidebar is what the back button closes first.
    if (!(_route?.willHandlePopInternally ?? false)) {
      if (!await UnsavedChanges.confirmLeave(context, samePage: true)) return;
      if (!mounted) return;
    }
    navigator.pop(result);
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: false,
    onPopInvokedWithResult: _back,
    child: widget.child,
  );
}
