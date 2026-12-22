import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import 'build_pack.dart';
import 'coolify_scope.dart';
import '../core/utils/draft.dart';
import '../design/coolify_widgets.dart';
import '../pages/projects/application_config_schema.dart';
import 'domains_editor.dart';
import 'draft_controllers.dart';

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
  late final Draft _draft;
  late final DraftControllers _controllers;
  bool _saving = false;

  /// What the user can change here; read-only and hidden fields never are.
  static DraftField _draftField(ApplicationConfigFieldDefinition field) =>
      DraftField(
        field.key,
        switch (field.type) {
          ApplicationConfigFieldType.integer => DraftType.integer,
          ApplicationConfigFieldType.boolean => DraftType.boolean,
          ApplicationConfigFieldType.jsonArray => DraftType.jsonList,
          ApplicationConfigFieldType.encoded => DraftType.base64Text,
          _ => DraftType.text,
        },
        // Coolify cannot do without a name.
        blank: field.key == 'name' ? Blank.error : Blank.toNull,
      );

  @override
  void initState() {
    super.initState();
    _application = widget.application;
    _draft = Draft([
      for (final field in widget._effectiveFields)
        if (field.editable && !field.hidden) _draftField(field),
    ]);
    _controllers = DraftControllers(_draft);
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
    _controllers.dispose();
    super.dispose();
  }

  /// What the instance reports becomes both baseline and edits.
  void _seedFromApplication(ApplicationDetails application) {
    final raw = application.raw;

    _draft.load({
      for (final field in widget._effectiveFields)
        if (_draft.has(field.key))
          field.key: field.type == ApplicationConfigFieldType.boolean
              ? ApplicationConfigSchema.readBool(field, raw)
              : ApplicationConfigSchema.readText(field, raw),
    });
    _controllers.pull();
  }

  Future<void> _save() async {
    if (_saving) return;

    final changes = _draft.changeSet();
    if (!changes.isValid) {
      AppToast.error(context, changes.message, title: 'Validation failed');
      return;
    }
    if (changes.isEmpty) {
      AppToast.info(context, 'Nothing to save.');
      return;
    }

    setState(() => _saving = true);
    try {
      final api = await CoolifyScope.of(context).client();
      final updated = await api.updateApplication(
        _application.uuid,
        changes.body.cast<String, dynamic>(),
      );

      if (!mounted) return;
      setState(() => _application = updated);
      _seedFromApplication(updated);
      widget.onUpdated?.call(updated);
      AppToast.success(context, 'Application updated.');
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Save failed');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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

  Widget _buildField(ApplicationConfigFieldDefinition field) {
    final label = labelFor(field.key);

    if (field.type == ApplicationConfigFieldType.boolean) {
      return Row(
        children: [
          Expanded(child: CoolFieldLabel(label)),
          ShadSwitch(
            value: _draft.flag(field.key),
            onChanged: field.editable
                ? (value) => setState(() => _draft[field.key] = value)
                : null,
          ),
        ],
      );
    }

    if (field.key == 'build_pack') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CoolFieldLabel(label),
          const SizedBox(height: 8),
          BuildPackSelect(
            value: _draft.text(field.key),
            onChanged: (value) => setState(() => _draft[field.key] = value),
          ),
        ],
      );
    }

    if (field.type == ApplicationConfigFieldType.dropdown) {
      final value = _draft.text(field.key);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CoolFieldLabel(label),
          const SizedBox(height: 8),
          ShadSelect<String>(
            initialValue: value.isEmpty ? null : value,
            // Required by ShadSelect whenever no value is selected.
            placeholder: const Text('Select…'),
            enabled: field.editable,
            onChanged: field.editable
                ? (value) => setState(() => _draft[field.key] = value)
                : null,
            options: field.options
                .map((opt) => ShadOption(value: opt, child: Text(opt)))
                .toList(),
            selectedOptionBuilder: (context, value) => Text(value),
          ),
        ],
      );
    }

    if (field.key == 'domains') {
      final buildPack = _draft.has('build_pack')
          ? _draft.text('build_pack')
          : ApplicationConfigSchema.stringValue(_application.raw['build_pack']);
      // The API refuses `domains` for Compose apps: they are set per service.
      final compose = buildPack == 'dockercompose';
      return DomainsField(
        value: _draft.text('domains'),
        enabled: field.editable && !compose,
        disabledHint:
            'Compose applications set domains per service, under '
            'Advanced > Docker compose domains.',
        dirty: _draft.isChanged('domains'),
        onChanged: (value) => setState(() {
          _draft['domains'] = value;
          _controllers.pull();
        }),
      );
    }

    final multiline =
        field.type == ApplicationConfigFieldType.multiline ||
        field.type == ApplicationConfigFieldType.encoded ||
        field.type == ApplicationConfigFieldType.jsonArray;
    return ShadInputFormField(
      id: field.key,
      controller: _controllers[field.key],
      label: Text(label),
      enabled: field.editable,
      keyboardType: field.type == ApplicationConfigFieldType.integer
          ? TextInputType.number
          : TextInputType.multiline,
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? 8 : 1,
    );
  }
}
