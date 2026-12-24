/// The unsaved edits to one server or resource, and what they send.
///
/// A [Draft] holds the values the instance last reported next to the values
/// being edited, and [Draft.changeSet] turns the difference into the JSON for
/// the API. Plain Dart on purpose: no widgets, no controllers, no toasts, so
/// every rule for empty values, numbers and booleans is tested here and not
/// through a page.
library;

import 'dart:convert';

import 'coolify_labels.dart';

/// How a field travels in the JSON.
enum DraftType {
  /// A string; also what a multi-line input or a select holds.
  text,

  /// Text the API takes base64 encoded, such as a Dockerfile or a database
  /// configuration. It is edited as plain text. The API refuses both `null`
  /// and an empty value for most of them, see [DraftField.clearable].
  base64Text,

  /// A whole number the user types as text.
  integer,

  /// A number that may have decimals, with a point or a comma.
  decimal,

  /// `true` or `false`.
  boolean,

  /// A JSON array of objects the user types as text.
  jsonList,
}

/// What an empty value means for a field.
enum Blank {
  /// Editing: the field is cleared, sent as `null`. Creating: left out.
  toNull,

  /// Never sent empty, in either mode. Emptying it is not a way to clear it.
  omit,

  /// An empty value is a mistake the user has to fix.
  error,
}

class DraftField {
  const DraftField(
    this.key,
    this.type, {
    this.blank = Blank.toNull,
    this.clearable = false,
    String? label,
  }) : _label = label;

  final String key;
  final DraftType type;
  final Blank blank;

  /// Only for [DraftType.base64Text]: the API takes `null` to clear it.
  final bool clearable;
  final String? _label;

  /// What an error says about this field; `build_pack` reads "Build strategy".
  String get label => _label ?? labelFor(key);
}

class DraftError {
  const DraftError(this.key, this.message);

  final String key;
  final String message;

  @override
  String toString() => message;
}

/// What a [Draft] sends when it is saved.
class ChangeSet {
  const ChangeSet(this.body, this.errors);

  /// The JSON body. A key with a `null` value is cleared on purpose; a key
  /// that is missing is left as it is. Send it with
  /// `requestFromMap(..., explicitNulls: true)`.
  final Map<String, Object?> body;

  final List<DraftError> errors;

  bool get isValid => errors.isEmpty;

  /// Nothing to send.
  bool get isEmpty => body.isEmpty;

  /// The errors as one text, for a toast.
  String get message => errors.map((error) => error.message).join('\n');
}

class Draft {
  Draft(Iterable<DraftField> fields, {Map<String, Object?> initial = const {}})
    : _fields = {for (final field in fields) field.key: field} {
    load(initial);
  }

  final Map<String, DraftField> _fields;
  final Map<String, Object> _initial = {};
  final Map<String, Object> _current = {};

  Iterable<DraftField> get fields => _fields.values;

  bool has(String key) => _fields.containsKey(key);

  DraftField field(String key) => _fields[key] ?? (throw _unknown(key));

  /// The value being edited: a `String`, or a `bool` for a boolean field.
  Object operator [](String key) => _current[key] ?? (throw _unknown(key));

  /// Text of a field; empty when it has none.
  String text(String key) => this[key] as String;

  bool flag(String key) => this[key] as bool;

  void operator []=(String key, Object? value) {
    final field = this.field(key);
    _current[key] = _normalize(field, value);
  }

  /// Makes [values] both what the instance reported and what is edited.
  /// Fields not in [values] start empty (or `false`).
  void load(Map<String, Object?> values) {
    for (final field in _fields.values) {
      final value = _normalize(field, values[field.key]);
      _initial[field.key] = value;
      _current[field.key] = value;
    }
  }

  /// Takes what the instance reports now, without losing edits: a field the
  /// user changed keeps its edit, any other shows the new value.
  ///
  /// [fields] replaces the fields, when which ones there are depends on the
  /// instance. [sent] is what was edited when a save began: only what changed
  /// after that is still an edit.
  void report(
    Map<String, Object?> values, {
    Iterable<DraftField>? fields,
    Map<String, Object>? sent,
  }) {
    if (fields != null) {
      final next = {for (final field in fields) field.key: field};
      _initial.removeWhere((key, _) => !next.containsKey(key));
      _current.removeWhere((key, _) => !next.containsKey(key));
      _fields
        ..clear()
        ..addAll(next);
    }
    for (final MapEntry(:key, value: field) in _fields.entries) {
      final fresh = _normalize(field, values[key]);
      final base = sent?[key] ?? _initial[key];
      final edited = base != null && _compare(_current[key]!) != _compare(base);
      _initial[key] = fresh;
      if (!edited) _current[key] = fresh;
    }
  }

  /// Sets a value the app picks by itself, which is not an edit.
  void preset(String key, Object? value) {
    final normalized = _normalize(field(key), value);
    _initial[key] = normalized;
    _current[key] = normalized;
  }

  /// All values as edited now.
  Map<String, Object> get values => Map.of(_current);

  /// Drops the edits.
  void reset() => _current
    ..clear()
    ..addAll(_initial);

  /// After a save without an answer from the instance: what was [sent] is now
  /// what the instance has.
  void rebase(Map<String, Object> sent) => _initial
    ..clear()
    ..addAll(sent);

  bool isChanged(String key) {
    field(key);
    return _compare(_current[key]!) != _compare(_initial[key]!);
  }

  Iterable<String> get changedKeys =>
      _fields.keys.where(isChanged).toList(growable: false);

  bool get isDirty => changedKeys.isNotEmpty;

  /// What to send.
  ///
  /// Editing (the default) sends only the fields that changed. With
  /// [creating] every field in [only] (default: all) is sent unless it is
  /// empty, and [fixed] is added to it, for values the user never edits.
  ChangeSet changeSet({
    bool creating = false,
    Set<String>? only,
    Map<String, Object?> fixed = const {},
  }) {
    final body = <String, Object?>{};
    final errors = <DraftError>[];

    for (final field in _fields.values) {
      if (only != null && !only.contains(field.key)) continue;
      if (!creating && !isChanged(field.key)) continue;

      final value = _current[field.key]!;
      if (field.type == DraftType.boolean) {
        body[field.key] = value;
        continue;
      }

      final text = (value as String).trim();
      if (text.isEmpty && field.type == DraftType.jsonList && !creating) {
        // Emptied while editing: the list is now empty.
        body[field.key] = const <Map<String, dynamic>>[];
        continue;
      }
      if (text.isEmpty &&
          field.type == DraftType.base64Text &&
          !field.clearable &&
          !creating) {
        errors.add(
          DraftError(
            field.key,
            "${field.label} cannot be emptied through Coolify's API.",
          ),
        );
        continue;
      }
      if (text.isEmpty) {
        switch (field.blank) {
          case Blank.error:
            errors.add(
              DraftError(field.key, '${field.label} must not be empty.'),
            );
          case Blank.omit:
            break;
          case Blank.toNull:
            if (!creating) body[field.key] = null;
        }
        continue;
      }

      switch (field.type) {
        case DraftType.text:
          body[field.key] = text;
        case DraftType.base64Text:
          body[field.key] = base64Encode(utf8.encode(text));
        case DraftType.integer:
          final number = int.tryParse(text);
          if (number == null) {
            errors.add(
              DraftError(field.key, '${field.label} must be a whole number.'),
            );
          } else {
            body[field.key] = number;
          }
        case DraftType.decimal:
          final number = num.tryParse(text.replaceAll(',', '.'));
          if (number == null || !number.isFinite) {
            errors.add(
              DraftError(field.key, '${field.label} must be a number.'),
            );
          } else {
            body[field.key] = number;
          }
        case DraftType.jsonList:
          final list = _parseList(field, text, errors);
          if (list != null) body[field.key] = list;
        case DraftType.boolean:
          break;
      }
    }

    if (creating) body.addAll(fixed);
    return ChangeSet(body, errors);
  }

  static List<Map<String, dynamic>>? _parseList(
    DraftField field,
    String text,
    List<DraftError> errors,
  ) {
    Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      errors.add(DraftError(field.key, '${field.label} must be valid JSON.'));
      return null;
    }
    if (decoded is! List || decoded.any((item) => item is! Map)) {
      errors.add(
        DraftError(
          field.key,
          '${field.label} must be a JSON array of objects.',
        ),
      );
      return null;
    }
    return [for (final item in decoded) Map<String, dynamic>.from(item as Map)];
  }

  static Object _normalize(DraftField field, Object? value) {
    if (field.type == DraftType.boolean) {
      if (value is bool) return value;
      if (value is num) return value != 0;
      if (value is String) {
        final normalized = value.toLowerCase();
        return normalized == 'true' || normalized == '1';
      }
      return false;
    }
    if (value == null) return '';
    return value is String ? value : '$value';
  }

  /// What two values are compared by: text ignores surrounding blanks.
  static Object _compare(Object value) =>
      value is String ? value.trim() : value;

  static ArgumentError _unknown(String key) =>
      ArgumentError.value(key, 'key', 'is not a field of this draft');
}
