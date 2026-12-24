import 'package:flutter/widgets.dart';

import '../../api/coolify_api.dart';
import 'draft.dart';

/// How a save ended.
enum SaveOutcome {
  /// Something is wrong with the values; nothing was sent.
  refused,

  /// There was nothing to send.
  unchanged,

  /// The user decided against it when asked.
  cancelled,

  /// The instance did not take it. The edits are still there.
  failed,

  saved,

  /// Saved, but what the instance has now could not be read.
  savedUnread;

  bool get isSaved => this == saved || this == savedUnread;
}

/// [message] says what was wrong, for [SaveOutcome.refused] and
/// [SaveOutcome.failed].
typedef SaveResult = ({SaveOutcome outcome, String message});

/// A [Draft] on screen: with a text controller per field, listeners, and the
/// way through a save.
///
/// Whatever is set here shows in the inputs, and the other way round. What
/// the user types while a save is under way stays, as the next edit.
class DraftEditor extends Draft with ChangeNotifier {
  DraftEditor(super.fields, {super.initial});

  final Map<String, TextEditingController> _controllers = {};
  Map<String, Object>? _sent;
  bool _reported = false;
  bool _saving = false;
  bool _disposed = false;

  bool get saving => _saving;

  /// The text controller of a field that is not a boolean.
  TextEditingController controller(String key) =>
      _controllers[key] ??
      (throw ArgumentError.value(key, 'key', 'has no text controller'));

  @override
  void operator []=(String key, Object? value) {
    super[key] = value;
    _sync();
  }

  @override
  void load(Map<String, Object?> values) {
    super.load(values);
    _sync();
  }

  @override
  void preset(String key, Object? value) {
    super.preset(key, value);
    _sync();
  }

  @override
  void reset() {
    super.reset();
    _sync();
  }

  /// Knows by itself what was sent when a save is under way.
  @override
  void report(
    Map<String, Object?> values, {
    Iterable<DraftField>? fields,
    Map<String, Object>? sent,
  }) {
    super.report(values, fields: fields, sent: sent ?? _sent);
    _reported = true;
    _sync();
  }

  /// Sends the edits.
  ///
  /// [changes] is what to send, by default the change set; it adds its own
  /// errors for what a field alone cannot tell. [confirm] asks before anything
  /// is sent; it and [send] answer `false` when the user decided against it. [reload] reads what the instance has now
  /// and hands it to [report]; when it fails the save still counts.
  Future<SaveResult> save({
    ChangeSet Function()? changes,
    Future<bool> Function()? confirm,
    required Future<bool> Function(JsonMap body) send,
    Future<void> Function()? reload,
  }) async {
    if (_saving) return (outcome: SaveOutcome.cancelled, message: '');
    final set = changes?.call() ?? changeSet();
    if (!set.isValid) {
      return (outcome: SaveOutcome.refused, message: set.message);
    }
    if (set.isEmpty) return (outcome: SaveOutcome.unchanged, message: '');
    if (confirm != null && (!await confirm() || _saving || _disposed)) {
      return (outcome: SaveOutcome.cancelled, message: '');
    }

    final sent = values;
    _saving = true;
    _notify();
    try {
      if (!await send(set.body.cast<String, dynamic>())) {
        return (outcome: SaveOutcome.cancelled, message: '');
      }
      if (_disposed) return (outcome: SaveOutcome.saved, message: '');
      _sent = sent;
      _reported = false;
      try {
        await reload?.call();
      } catch (_) {
        if (!_reported) rebase(sent);
        return (outcome: SaveOutcome.savedUnread, message: '');
      }
      if (!_reported) rebase(sent);
      return (outcome: SaveOutcome.saved, message: '');
    } catch (error) {
      return (outcome: SaveOutcome.failed, message: apiErrorMessage(error));
    } finally {
      _sent = null;
      _saving = false;
      _notify();
    }
  }

  /// Brings the controllers in line with the values, and tells listeners.
  void _sync() {
    if (_disposed) return;
    for (final field in fields) {
      if (field.type == DraftType.boolean) continue;
      final key = field.key;
      final controller = _controllers[key];
      if (controller == null) {
        final added = TextEditingController(text: text(key));
        added.addListener(() => _typed(key, added));
        _controllers[key] = added;
      } else if (controller.text != text(key)) {
        controller.text = text(key);
      }
    }
    final gone = [
      for (final key in _controllers.keys.toList())
        if (!has(key)) _controllers.remove(key)!,
    ];
    if (gone.isNotEmpty) {
      // Their inputs are gone only after this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final controller in gone) {
          controller.dispose();
        }
      });
    }
    _notify();
  }

  void _typed(String key, TextEditingController controller) {
    // A move of the cursor notifies too; only text is a change. A field that
    // is gone keeps its input until the next frame.
    if (_controllers[key] != controller || text(key) == controller.text) return;
    super[key] = controller.text;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
