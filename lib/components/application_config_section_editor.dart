import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_toast.dart';
import 'build_pack.dart';
import 'choice_field.dart';
import 'coolify_scope.dart';
import '../core/utils/compose_domains.dart';
import '../core/utils/coolify_labels.dart';
import '../core/utils/draft.dart';
import '../core/utils/never_empty_fields.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';
import '../pages/projects/application_config_schema.dart';
import 'domain_conflict_dialog.dart';
import 'domains_editor.dart';
import 'draft_controllers.dart';
import 'unsaved_changes.dart';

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
  /// Without the settings the connected Coolify does not have yet.
  late final List<ApplicationConfigFieldDefinition> _fields;
  late ApplicationDetails _application;
  late final Draft _draft;
  late final DraftControllers _controllers;
  bool _saving = false;

  /// The port before a static site took it over, to give it back.
  String? _portBeforeStatic;

  static const _nginx = 'custom_nginx_configuration';

  /// The Nginx configuration before the site type changed, to give it back.
  String? _nginxBeforeSwitch;

  ApplicationBuild get _build => ApplicationBuild.of(
    _application.raw,
    buildPack: _draft.has('build_pack') ? _draft.text('build_pack') : null,
    isStatic: _draft.has('is_static') ? _draft.flag('is_static') : null,
  );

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
        blank: neverEmptyFields.contains(field.key)
            ? Blank.error
            : Blank.toNull,
        clearable: field.key == _nginx,
      );

  @override
  void initState() {
    super.initState();
    final server = CoolifyScope.of(context).server;
    _fields = [
      for (final field in widget._effectiveFields)
        if (server.takes('PATCH', '/applications/{}', field.key)) field,
    ];
    _application = widget.application;
    _draft = Draft([
      for (final field in _fields)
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
      if (oldWidget.application.uuid != widget.application.uuid ||
          !_draft.isDirty) {
        _seedFromApplication(_application);
      }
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

    _portBeforeStatic = null;
    _nginxBeforeSwitch = null;
    _draft.load({
      for (final field in _fields)
        if (_draft.has(field.key))
          field.key: field.type == ApplicationConfigFieldType.boolean
              ? ApplicationConfigSchema.readBool(field, raw)
              : ApplicationConfigSchema.readText(field, raw),
    });
    _controllers.pull();
  }

  Future<void> _save() async {
    if (_saving) return;

    final build = _build;
    final changes = _draft.changeSet(
      only: {
        for (final field in _draft.fields)
          // What another build pack uses is not sent, but the site type is
          // also reset by a build pack that has none.
          if (build.shows(field.key) ||
              field.key == 'is_static' ||
              field.key == 'is_spa' ||
              (field.key == _nginx && _draft.text(_nginx).isEmpty))
            field.key,
      },
    );
    if (!changes.isValid) {
      AppToast.error(context, changes.message, title: 'Validation failed');
      return;
    }
    if (changes.isEmpty) {
      AppToast.info(context, 'Nothing to save.');
      return;
    }

    final lost = build.lostOnSwitch(_application.raw);
    if (lost != null && !await _confirmSwitch(build, lost)) return;
    if (!mounted || _saving) return;

    setState(() => _saving = true);
    try {
      final api = await CoolifyScope.of(context).client();
      if (!mounted) return;
      final updated = await sendWithDomainCheck(
        context,
        changes.body.cast<String, dynamic>(),
        (body) => api.updateApplication(_application.uuid, body),
      );

      if (!mounted || updated == null) return;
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

  Future<bool> _confirmSwitch(ApplicationBuild build, String lost) async {
    final to = BuildPackSelect.labelOf(build.buildPack);
    final confirmed = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: Text('Switch to $to?'),
        description: Text(lost),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Switch and delete'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  /// One domains field per service, like the one of other applications.
  Widget _buildComposeDomains() {
    const key = 'docker_compose_domains';
    final raw = _application.raw;
    final saved = readComposeDomains(raw);
    final entries = [
      for (final entry in jsonDecode(_draft.text(key)) as List)
        ComposeEntry.from(entry as Map),
    ];
    final services = composeServicesOf(raw);
    final hint =
        composeServicesHint(raw) ??
        (services.isEmpty ? 'No service of this file takes a domain.' : null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, service) in services.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          DomainsField(
            id: 'domains-$service',
            label: service,
            dialogTitle: 'Domains for $service',
            emptyHint: 'Make this service available from a URL',
            value: composeDomainOf(entries, service),
            dirty:
                composeDomainOf(entries, service) !=
                composeDomainOf(saved, service),
            onChanged: (value) => setState(() {
              _draft[key] = jsonEncode(
                withComposeDomain(entries, service, value),
              );
            }),
          ),
        ],
        if (hint != null) ...[
          if (services.isNotEmpty) const SizedBox(height: 12),
          Text(
            hint,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: CoolifyTokens.of(context).fgFaint,
            ),
          ),
        ],
      ],
    );
  }

  /// What Coolify's form changes along with the build pack.
  void _setBuildPack(String value) => setState(() {
    _draft['build_pack'] = value;
    final build = _build;
    if (!build.hasCommands && _draft.has('is_static')) {
      _draft['is_static'] = false;
    }
    if (build.isCompose &&
        _draft.has('docker_compose_location') &&
        _draft.text('docker_compose_location').trim().isEmpty) {
      _draft['docker_compose_location'] = '/docker-compose.yaml';
    }
    _syncStaticPort();
  });

  void _setSiteType(String value) => setState(() {
    if (_draft.flag('is_spa') != (value == 'spa')) _switchNginx();
    _draft['is_static'] = value != 'dynamic';
    _draft['is_spa'] = value == 'spa';
    _syncStaticPort();
  });

  /// A configuration for one site type breaks the routes of the other. Coolify
  /// overwrites it with the default; empty means the default as well.
  void _switchNginx() {
    if (!_draft.has(_nginx)) return;
    final before = _nginxBeforeSwitch;
    _nginxBeforeSwitch = before == null ? _draft.text(_nginx) : null;
    _draft[_nginx] = before ?? '';
    _controllers.pull();
  }

  void _syncStaticPort() {
    if (_draft.has('ports_exposes')) {
      if (_build.servesStatic) {
        _portBeforeStatic ??= _draft.text('ports_exposes');
        _draft['ports_exposes'] = '80';
      } else if (_portBeforeStatic case final port?) {
        _draft['ports_exposes'] = port;
        _portBeforeStatic = null;
      }
    }
    _controllers.pull();
  }

  @override
  Widget build(BuildContext context) =>
      UnsavedChanges(isDirty: () => _draft.isDirty, child: _form(context));

  Widget _form(BuildContext context) {
    final build = _build;
    final allVisible = _fields
        .where((f) => f.editable && !f.hidden && build.shows(f.key))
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
            KeyedSubtree(key: ValueKey(field.key), child: _buildField(field)),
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

    if (field.key == 'is_static') {
      return ChoiceField<String>(
        label: label,
        value: !_draft.flag('is_static')
            ? 'dynamic'
            : _draft.flag('is_spa')
            ? 'spa'
            : 'static',
        options: const [
          ('dynamic', 'Dynamic'),
          ('static', 'Static'),
          ('spa', 'SPA (single-page application)'),
        ],
        onChanged: _setSiteType,
      );
    }

    if (field.key == 'redirect') {
      final value = _draft.text('redirect');
      return ChoiceField<String>(
        label: label,
        // Coolify redirects nothing until one is chosen.
        value: value.isEmpty ? 'both' : value,
        options: const [
          ('both', 'No redirect'),
          ('www', 'Redirect to www'),
          ('non-www', 'Redirect to non-www'),
        ],
        onChanged: (value) => setState(() => _draft['redirect'] = value),
      );
    }

    if (coolifyChoices[field.key] case final choices?) {
      return ChoiceField<bool>(
        label: label,
        value: _draft.flag(field.key),
        options: choices,
        onChanged: (value) => setState(() => _draft[field.key] = value),
      );
    }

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
            onChanged: _setBuildPack,
          ),
        ],
      );
    }

    if (field.type == ApplicationConfigFieldType.dropdown) {
      final value = _draft.text(field.key);
      return ChoiceField<String>(
        label: label,
        value: value.isEmpty ? null : value,
        options: [
          for (final option in field.options)
            (
              option,
              field.key == 'health_check_scheme'
                  ? option.toUpperCase()
                  : option,
            ),
        ],
        onChanged: (value) => setState(() => _draft[field.key] = value),
      );
    }

    if (field.key == 'docker_compose_domains') return _buildComposeDomains();

    if (field.key == 'domains') {
      return DomainsField(
        value: _draft.text('domains'),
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
      enabled:
          field.editable &&
          !(field.key == 'ports_exposes' && _build.servesStatic),
      keyboardType: field.type == ApplicationConfigFieldType.integer
          ? TextInputType.number
          : TextInputType.multiline,
      placeholder: field.key == _nginx
          ? Text(
              _application.raw.containsKey(_nginx)
                  ? 'Empty means default configuration will be used.'
                  : 'Hidden: the API token has no read:sensitive permission.',
            )
          : null,
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? 8 : 1,
    );
  }
}
