/// Saving a draft from a page: the bar with its button, and what it says.
library;

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import '../core/utils/draft.dart';
import '../core/utils/draft_editor.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';
import 'coolify_scope.dart';
import 'token_permissions.dart';
import 'unsaved_changes.dart';

/// A form that edits [draft]: rebuilds with it, and asks before unsaved
/// changes go away.
class DraftForm extends StatelessWidget {
  const DraftForm({super.key, required this.draft, required this.builder});

  final DraftEditor draft;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => UnsavedChanges(
    isDirty: () => draft.isDirty,
    child: ListenableBuilder(
      listenable: draft,
      builder: (context, _) => builder(context),
    ),
  );
}

/// What to say when a save worked and reading the result did not.
const savedUnreadNotice = 'What Coolify has now could not be loaded.';

/// Saves [draft] and tells the user how that went.
///
/// [done] is what a success says; without it the page says it. For the others
/// see [DraftEditor.save].
Future<SaveOutcome> saveDraft(
  BuildContext context,
  DraftEditor draft, {
  String? done,
  String failed = 'Save failed',
  ChangeSet Function()? changes,
  Future<bool> Function()? confirm,
  required Future<bool> Function(CoolifyApi api, JsonMap body) send,
  Future<void> Function(CoolifyApi api)? reload,
}) async {
  final connection = CoolifyScope.of(context);
  final result = await draft.save(
    changes: changes,
    confirm: confirm,
    send: (body) async => send(await connection.client(), body),
    reload: reload == null
        ? null
        : () async => reload(await connection.client()),
  );
  if (!context.mounted) return result.outcome;
  switch (result.outcome) {
    case SaveOutcome.refused:
      AppToast.error(context, result.message, title: 'Validation failed');
    case SaveOutcome.unchanged:
      AppToast.info(context, 'Nothing to save.');
    case SaveOutcome.failed:
      AppToast.error(context, result.message, title: failed);
    case SaveOutcome.saved:
      if (done != null) AppToast.success(context, done);
    case SaveOutcome.savedUnread:
      if (done != null) AppToast.success(context, '$done\n$savedUnreadNotice');
    case SaveOutcome.cancelled:
  }
  return result.outcome;
}

/// The bar at the bottom of a form, as in Coolify: it appears with the first
/// change. With [create] it is always there and only has that button.
class DraftSaveBar extends StatelessWidget {
  const DraftSaveBar({
    super.key,
    required this.draft,
    required this.onSave,
    this.onReset,
    this.create,
    this.busy = false,
  });

  final DraftEditor draft;
  final VoidCallback onSave;

  /// After the edits were dropped, for what a page keeps besides the draft.
  final VoidCallback? onReset;

  /// The label of the button on a page that adds something.
  final String? create;

  /// Something else is under way that a save must wait for.
  final bool busy;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      if (create == null && !draft.isDirty && !draft.saving) {
        return const SizedBox.shrink();
      }
      final ready = !draft.saving && !busy;
      final save = NeedsPermission.write(
        child: ShadButton(
          key: const Key('draft-save'),
          enabled: ready,
          onPressed: ready ? onSave : null,
          leading: draft.saving
              ? const SizedBox.square(
                  dimension: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : null,
          // The button gives its label no limit; a large system font would push
          // it off the screen.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width - 72,
            ),
            child: Text(
              draft.saving ? 'Saving…' : create ?? 'Save changes',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );
      if (create != null) return CoolSaveBar(child: save);
      return CoolSaveBar(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "You have changes that haven't been saved yet.",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: CoolifyTokens.of(context).fg,
              ),
            ),
            const SizedBox(height: 8),
            // The buttons do not shrink; a large font puts them in two rows.
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                ShadButton.outline(
                  key: const Key('draft-reset'),
                  enabled: ready,
                  onPressed: ready
                      ? () {
                          draft.reset();
                          onReset?.call();
                        }
                      : null,
                  child: const Text('Reset'),
                ),
                save,
              ],
            ),
          ],
        ),
      );
    },
  );
}
