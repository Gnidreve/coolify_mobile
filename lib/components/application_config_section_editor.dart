import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import '../core/services/coolify_client_service.dart';
import '../design/coolify_widgets.dart';
import '../pages/projects/application_config_schema.dart';
import 'domains_editor.dart';

class ApplicationConfigSectionEditor extends StatefulWidget {
  const ApplicationConfigSectionEditor({
    super.key,
    required this.application,
    this.fields = const [],
    this.groups = const [],
    this.onUpdated,
  });

  final ApplicationDetails application;
  final List<ApplicationConfigFieldDefinition> fields;
  final List<ApplicationConfigFieldGroup> groups;
  final ValueChanged<ApplicationDetails>? onUpdated;

  List<ApplicationConfigFieldDefinition> get _effectiveFields =>
      groups.isNotEmpty ? groups.expand((g) => g.fields).toList() : fields;

  @override
  State<ApplicationConfigSectionEditor> createState() =>
      _ApplicationConfigSectionEditorState();
}

class _ApplicationConfigSectionEditorState
    extends State<ApplicationConfigSectionEditor> {
  late ApplicationDetails _application;
  late final Map<String, TextEditingController> _controllers;
  late final Map<String, bool> _boolValues;
  late final Map<String, String?> _dropdownValues;

  /// Values as loaded from the server; only fields that differ are saved, so
  /// untouched (and read-only on the API side) fields are never sent.
  final Map<String, Object?> _initialValues = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _application = widget.application;
    _controllers = {
      for (final field in widget._effectiveFields)
        if (field.type != ApplicationConfigFieldType.boolean &&
            field.type != ApplicationConfigFieldType.dropdown)
          field.key: TextEditingController(),
    };
    _boolValues = {
      for (final field in widget._effectiveFields)
        if (field.type == ApplicationConfigFieldType.boolean) field.key: false,
    };
    _dropdownValues = {
      for (final field in widget._effectiveFields)
        if (field.type == ApplicationConfigFieldType.dropdown) field.key: null,
    };
    _seedFromApplication(_application);
  }

  @override
  void didUpdateWidget(covariant ApplicationConfigSectionEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.application.uuid != widget.application.uuid ||
        oldWidget.application.raw != widget.application.raw) {
      _application = widget.application;
      _seedFromApplication(_application);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _seedFromApplication(ApplicationDetails application) {
    final raw = application.raw;
    final patchDefaults = ApplicationConfigSchema.patchOnlyDefaults(raw);

    for (final field in widget._effectiveFields) {
      if (field.type == ApplicationConfigFieldType.boolean) {
        _boolValues[field.key] = ApplicationConfigSchema.readBool(
          field,
          raw,
          patchDefaults,
        );
        continue;
      }

      if (field.type == ApplicationConfigFieldType.dropdown) {
        final value = ApplicationConfigSchema.readText(
          field,
          raw,
          patchDefaults,
        );
        _dropdownValues[field.key] = value.isEmpty ? null : value;
        continue;
      }

      _controllers[field.key]!.text = ApplicationConfigSchema.readText(
        field,
        raw,
        patchDefaults,
      );
    }

    _initialValues
      ..clear()
      ..addEntries(
        widget._effectiveFields.map((f) => MapEntry(f.key, _currentValue(f))),
      );
  }

  /// Comparable representation of what the user currently sees for [field].
  Object? _currentValue(ApplicationConfigFieldDefinition field) {
    switch (field.type) {
      case ApplicationConfigFieldType.boolean:
        return _boolValues[field.key] ?? false;
      case ApplicationConfigFieldType.dropdown:
        return _dropdownValues[field.key] ?? '';
      default:
        return _controllers[field.key]?.text.trim() ?? '';
    }
  }

  Future<void> _save() async {
    if (_saving) return;

    setState(() => _saving = true);

    try {
      final body = <String, dynamic>{};

      for (final field in widget._effectiveFields.where(
        (field) =>
            field.editable &&
            !field.hidden &&
            _currentValue(field) != _initialValues[field.key],
      )) {
        switch (field.type) {
          case ApplicationConfigFieldType.boolean:
            body[field.key] = _boolValues[field.key] ?? false;
            break;
          case ApplicationConfigFieldType.integer:
            body[field.key] =
                int.tryParse(_controllers[field.key]!.text.trim()) ?? 0;
            break;
          case ApplicationConfigFieldType.jsonArray:
            body[field.key] = _parseJsonArray(_controllers[field.key]!.text);
            break;
          case ApplicationConfigFieldType.dropdown:
            body[field.key] = _dropdownValues[field.key] ?? '';
            break;
          case ApplicationConfigFieldType.text:
          case ApplicationConfigFieldType.multiline:
            body[field.key] = _controllers[field.key]!.text.trim();
            break;
        }
      }

      if (body.isEmpty) {
        AppToast.info(context, 'Nothing to save.');
        return;
      }

      final api = await CoolifyClientService.createClient();
      final updated = await api.updateApplication(_application.uuid, body);

      if (!mounted) return;
      setState(() => _application = updated);
      _seedFromApplication(updated);
      widget.onUpdated?.call(updated);
      AppToast.success(context, 'Application updated.');
    } on FormatException catch (error) {
      if (!mounted) return;
      AppToast.error(context, error.message, title: 'Validation failed');
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Save failed');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  List<Map<String, dynamic>> _parseJsonArray(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(trimmed);
    if (decoded is! List) {
      throw const FormatException(
        'docker_compose_domains must be a JSON array.',
      );
    }

    return decoded
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final allVisible = widget._effectiveFields
        .where((f) => f.editable && !f.hidden)
        .toSet();

    if (allVisible.isEmpty) {
      return const CoolCard(
        child: CoolEmptyState(
          icon: LucideIcons.slidersHorizontal,
          title: 'Nothing to configure',
          description: 'This section has no fields the API can change.',
        ),
      );
    }

    // Each group is a card, as the sections of Coolify's settings pages.
    final cards = <Widget>[];
    List<Widget> fieldsOf(Iterable<ApplicationConfigFieldDefinition> fields) =>
        [
          for (final (i, field) in fields.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            _buildField(field),
          ],
        ];

    if (widget.groups.isNotEmpty) {
      for (final group in widget.groups) {
        final groupFields = group.fields.where(allVisible.contains).toList();
        if (groupFields.isEmpty) continue;
        cards.add(
          CoolCard(
            title: group.title,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: fieldsOf(groupFields),
            ),
          ),
        );
      }
    } else {
      cards.add(
        CoolCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: fieldsOf(allVisible),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards) ...[card, const SizedBox(height: 16)],
        Align(
          alignment: Alignment.centerRight,
          child: ShadButton(
            enabled: !(_saving),
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Save'),
          ),
        ),
      ],
    );
  }

  /// `build_pack` reads as "Build pack", as the labels of Coolify's forms.
  static String _label(String key) {
    final words = key.replaceAll('_', ' ').trim();
    if (words.isEmpty) return key;
    return '${words[0].toUpperCase()}${words.substring(1)}';
  }

  Widget _buildField(ApplicationConfigFieldDefinition field) {
    if (field.type == ApplicationConfigFieldType.boolean) {
      return Row(
        children: [
          Expanded(child: CoolFieldLabel(_label(field.key))),
          ShadSwitch(
            value: _boolValues[field.key] ?? false,
            onChanged: field.editable
                ? (value) => setState(() => _boolValues[field.key] = value)
                : null,
          ),
        ],
      );
    }

    if (field.type == ApplicationConfigFieldType.dropdown) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CoolFieldLabel(_label(field.key)),
          const SizedBox(height: 8),
          ShadSelect<String>(
            initialValue: _dropdownValues[field.key],
            // Required by ShadSelect whenever no value is selected.
            placeholder: const Text('Select…'),
            enabled: field.editable,
            onChanged: field.editable
                ? (value) => setState(() => _dropdownValues[field.key] = value)
                : null,
            options: field.options
                .map((opt) => ShadOption(value: opt, child: Text(opt)))
                .toList(),
            selectedOptionBuilder: (context, value) => Text(value),
          ),
        ],
      );
    }

    final controller = _controllers[field.key]!;

    if (field.key == 'domains') {
      final buildPack =
          _dropdownValues['build_pack'] ??
          ApplicationConfigSchema.stringValue(_application.raw['build_pack']);
      // The API refuses `domains` for Compose apps: they are set per service.
      final compose = buildPack == 'dockercompose';
      return DomainsField(
        value: controller.text,
        enabled: field.editable && !compose,
        disabledHint: 'Compose applications set domains per service, under '
            'Advanced > Docker compose domains.',
        dirty: controller.text.trim() != _initialValues[field.key],
        onChanged: (value) => setState(() => controller.text = value),
      );
    }

    return ShadInputFormField(
      id: field.key,
      controller: controller,
      label: Text(_label(field.key)),
      enabled: field.editable,
      keyboardType: field.type == ApplicationConfigFieldType.integer
          ? TextInputType.number
          : TextInputType.multiline,
      minLines:
          field.type == ApplicationConfigFieldType.multiline ||
              field.type == ApplicationConfigFieldType.jsonArray
          ? 3
          : 1,
      maxLines:
          field.type == ApplicationConfigFieldType.multiline ||
              field.type == ApplicationConfigFieldType.jsonArray
          ? 8
          : 1,
    );
  }
}
