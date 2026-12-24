import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/backup_schedules.dart';
import '../../components/choice_field.dart';
import '../../components/draft_controllers.dart';
import '../../components/resource_action_menu_button.dart';
import '../../components/resource_danger_zone.dart';
import '../../components/runtime_logs.dart';
import '../../core/services/app_toast.dart';
import '../../components/coolify_scope.dart';
import '../../components/environment_variables.dart';
import '../../core/utils/coolify_labels.dart';
import '../../core/utils/draft.dart';
import '../../components/state_views.dart';
import '../../components/storages.dart';
import '../../design/coolify_widgets.dart';
import '../../components/unsaved_changes.dart';

enum DatabaseServiceType {
  postgresql,
  clickhouse,
  dragonfly,
  redis,
  keydb,
  mariadb,
  mysql,
  mongodb,
  sqlite;

  String get apiKey => switch (this) {
    DatabaseServiceType.postgresql => 'postgresql',
    DatabaseServiceType.clickhouse => 'clickhouse',
    DatabaseServiceType.dragonfly => 'dragonfly',
    DatabaseServiceType.redis => 'redis',
    DatabaseServiceType.keydb => 'keydb',
    DatabaseServiceType.mariadb => 'mariadb',
    DatabaseServiceType.mysql => 'mysql',
    DatabaseServiceType.mongodb => 'mongodb',
    DatabaseServiceType.sqlite => 'sqlite',
  };

  String get title => switch (this) {
    DatabaseServiceType.postgresql => 'PostgreSQL',
    DatabaseServiceType.clickhouse => 'ClickHouse',
    DatabaseServiceType.dragonfly => 'Dragonfly',
    DatabaseServiceType.redis => 'Redis',
    DatabaseServiceType.keydb => 'KeyDB',
    DatabaseServiceType.mariadb => 'MariaDB',
    DatabaseServiceType.mysql => 'MySQL',
    DatabaseServiceType.mongodb => 'MongoDB',
    DatabaseServiceType.sqlite => 'SQLite',
  };

  /// Coolify has no scheduled backups for the key-value stores.
  bool get hasBackups => switch (this) {
    DatabaseServiceType.redis ||
    DatabaseServiceType.keydb ||
    DatabaseServiceType.dragonfly => false,
    _ => true,
  };

  static DatabaseServiceType? fromApiValue(String value) {
    // `/databases` reports engines as `standalone-postgresql` and so on.
    final normalized = value
        .trim()
        .toLowerCase()
        .replaceFirst('standalone-', '')
        .replaceAll('_', '');
    return switch (normalized) {
      'postgresql' || 'postgres' => DatabaseServiceType.postgresql,
      'clickhouse' => DatabaseServiceType.clickhouse,
      'dragonfly' || 'dragonflydb' => DatabaseServiceType.dragonfly,
      'redis' => DatabaseServiceType.redis,
      'keydb' => DatabaseServiceType.keydb,
      'mariadb' => DatabaseServiceType.mariadb,
      'mysql' => DatabaseServiceType.mysql,
      'mongodb' || 'mongo' => DatabaseServiceType.mongodb,
      'sqlite' => DatabaseServiceType.sqlite,
      _ => null,
    };
  }
}

/// The configuration of one database.
class DatabaseFormPage extends StatefulWidget {
  const DatabaseFormPage({
    super.key,
    required this.serviceType,
    required this.databaseUuid,
    this.parentCrumbs = const ['Projects'],
  });

  /// Everything the page edits for a database of [type].
  static List<DraftField> fieldsOf(DatabaseServiceType type) =>
      _DatabaseFormPageState._fieldsOf(type);

  final DatabaseServiceType serviceType;
  final String databaseUuid;

  /// Breadcrumb labels of the pages above.
  final List<String> parentCrumbs;

  @override
  State<DatabaseFormPage> createState() => _DatabaseFormPageState();
}

class _DatabaseFormPageState extends State<DatabaseFormPage> {
  late final Draft _draft;
  late final DraftControllers _controllers;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  String _name = '';
  String _status = '';
  static const _tabs = ['Config', 'Logs'];

  String _tab = _tabs.first;
  _DatabaseSection _section = _DatabaseSection.general;

  static const _accessKeys = {
    'is_public',
    'public_port',
    'public_port_timeout',
  };
  static const _cpuKeys = {'limits_cpus', 'limits_cpuset', 'limits_cpu_shares'};
  static const _memoryKeys = {
    'limits_memory_reservation',
    'limits_memory',
    'limits_memory_swap',
    'limits_memory_swappiness',
  };
  static const List<DraftField> _commonPatchFields = [
    DraftField('name', DraftType.text, blank: Blank.error),
    DraftField('description', DraftType.text),
    DraftField('image', DraftType.text, blank: Blank.error),
    DraftField('is_public', DraftType.boolean),
    DraftField('public_port', DraftType.integer),
    DraftField('public_port_timeout', DraftType.integer),
    DraftField('limits_memory', DraftType.text, blank: Blank.error),
    DraftField('limits_memory_swap', DraftType.text, blank: Blank.error),
    DraftField(
      'limits_memory_swappiness',
      DraftType.integer,
      blank: Blank.error,
    ),
    DraftField('limits_memory_reservation', DraftType.text, blank: Blank.error),
    DraftField('limits_cpus', DraftType.text, blank: Blank.error),
    DraftField('limits_cpuset', DraftType.text, blank: Blank.error),
    DraftField('limits_cpu_shares', DraftType.integer, blank: Blank.error),
  ];

  static const Map<DatabaseServiceType, List<DraftField>> _serviceFields = {
    DatabaseServiceType.postgresql: [
      DraftField('postgres_user', DraftType.text),
      DraftField('postgres_password', DraftType.text),
      DraftField('postgres_db', DraftType.text),
      DraftField('postgres_initdb_args', DraftType.text, blank: Blank.error),
      DraftField(
        'postgres_host_auth_method',
        DraftType.text,
        blank: Blank.error,
      ),
      DraftField('postgres_conf', DraftType.base64Text),
      DraftField('instant_deploy', DraftType.boolean),
    ],
    DatabaseServiceType.clickhouse: [
      DraftField('clickhouse_admin_user', DraftType.text),
      DraftField('clickhouse_admin_password', DraftType.text),
      DraftField('instant_deploy', DraftType.boolean),
    ],
    DatabaseServiceType.dragonfly: [
      DraftField('dragonfly_password', DraftType.text),
      DraftField('instant_deploy', DraftType.boolean),
    ],
    DatabaseServiceType.redis: [
      DraftField('redis_password', DraftType.text),
      DraftField('redis_conf', DraftType.base64Text),
      DraftField('instant_deploy', DraftType.boolean),
    ],
    DatabaseServiceType.keydb: [
      DraftField('keydb_password', DraftType.text),
      DraftField('keydb_conf', DraftType.base64Text),
      DraftField('instant_deploy', DraftType.boolean),
    ],
    DatabaseServiceType.mariadb: [
      DraftField('mariadb_conf', DraftType.base64Text),
      DraftField('mariadb_root_password', DraftType.text),
      DraftField('mariadb_user', DraftType.text),
      DraftField('mariadb_password', DraftType.text),
      DraftField('mariadb_database', DraftType.text),
      DraftField('instant_deploy', DraftType.boolean),
    ],
    DatabaseServiceType.mysql: [
      DraftField('mysql_root_password', DraftType.text),
      DraftField('mysql_password', DraftType.text),
      DraftField('mysql_user', DraftType.text),
      DraftField('mysql_database', DraftType.text),
      DraftField('mysql_conf', DraftType.base64Text),
      DraftField('instant_deploy', DraftType.boolean),
    ],
    DatabaseServiceType.mongodb: [
      DraftField('mongo_conf', DraftType.base64Text),
      DraftField('mongo_initdb_root_username', DraftType.text),
      DraftField('mongo_initdb_root_password', DraftType.text),
      DraftField('mongo_initdb_database', DraftType.text),
      DraftField('instant_deploy', DraftType.boolean),
    ],
    DatabaseServiceType.sqlite: [
      DraftField('sqlite_databases', DraftType.text, blank: Blank.error),
      DraftField('instant_deploy', DraftType.boolean),
    ],
  };

  static List<DraftField> _fieldsOf(DatabaseServiceType type) => [
    ..._commonPatchFields,
    ..._serviceFields[type]!,
  ];

  late final List<DraftField> _fields = _fieldsOf(widget.serviceType);

  /// The cards of the section, as on Coolify's pages.
  List<(String, List<DraftField>)> get _cards {
    List<DraftField> only(Set<String> keys) => [
      for (final field in _fields)
        if (keys.contains(field.key)) field,
    ];
    bool inContainer(String key) =>
        key.endsWith('_conf') || key == 'instant_deploy';
    if (_section == _DatabaseSection.limits) {
      return [('CPU', only(_cpuKeys)), ('Memory', only(_memoryKeys))];
    }
    final elsewhere = {..._accessKeys, ..._cpuKeys, ..._memoryKeys};
    return [
      (
        'Database details',
        [
          for (final field in _fields)
            if (!elsewhere.contains(field.key) && !inContainer(field.key))
              field,
        ],
      ),
      // A file has no port to open.
      if (widget.serviceType != DatabaseServiceType.sqlite)
        ('Access', only(_accessKeys)),
      (
        'Container',
        [
          for (final field in _fields)
            if (inContainer(field.key)) field,
        ],
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _draft = Draft(_fields);
    _controllers = DraftControllers(_draft);
    _load();
  }

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyScope.of(context).client();
      final database = await api.getDatabase(widget.databaseUuid);
      if (!mounted) return;
      _draft.load({
        for (final field in _fields) field.key: database.rawJson[field.key],
      });
      _controllers.pull();
      _showState(database);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not load database',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showState(DatabaseResource database) => setState(() {
    _name = database.name;
    _status = database.status;
  });

  /// Only the status, so what was typed stays.
  Future<void> _refreshStatus() async {
    final api = await CoolifyScope.of(context).client();
    final database = await api.getDatabase(widget.databaseUuid);
    if (mounted) _showState(database);
  }

  Future<String?> _run(CoolifyApi api, ResourceAction action) async {
    final uuid = widget.databaseUuid;
    return switch (action) {
      ResourceAction.start => (await api.databases.startDatabaseByUuid(
        uuid,
      ))?.message,
      ResourceAction.restart => (await api.databases.restartDatabaseByUuid(
        uuid,
      ))?.message,
      ResourceAction.stop => (await api.databases.stopDatabaseByUuid(
        uuid,
      ))?.message,
    };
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
    final body = changes.body.cast<String, dynamic>();

    setState(() => _saving = true);

    try {
      final api = await CoolifyScope.of(context).client();
      await api.databases.updateDatabaseByUuid(
        widget.databaseUuid,
        requestFromMap(
          body,
          UpdateDatabaseByUuidRequest.fromJson,
          (request) => request.toJson(),
          explicitNulls: true,
        ),
      );

      if (!mounted) return;
      AppToast.success(context, 'Database updated.');
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Save failed');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return UnsavedChanges(
      isDirty: () => _draft.isDirty,
      child: Scaffold(
        endDrawer: const AppSidebarDrawer(),
        appBar: AppPageHeader(
          actions: _name.isEmpty
              ? null
              : [
                  ResourceActionMenuButton(
                    kind: 'database',
                    name: _name,
                    status: _status,
                    run: _run,
                    onActionCompleted: _refreshStatus,
                  ),
                  const SizedBox(width: 8),
                ],
        ),
        body: SafeArea(
          top: false,
          child: _loading
              ? LoadingStateView(
                  title: _name.isEmpty ? widget.serviceType.title : _name,
                )
              : _error != null
              ? ErrorStateView(
                  title: _name.isEmpty ? widget.serviceType.title : _name,
                  message: _error!,
                  onRetry: _load,
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Row(
                            children: [
                              Expanded(child: CoolPageTitle(title: _name)),
                              if (_status.isNotEmpty) CoolStatus.of(_status),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ShadTabs<String>(
                            value: _tab,
                            onChanged: (value) => setState(() => _tab = value),
                            tabs: [
                              for (final tab in _tabs)
                                ShadTab(
                                  value: tab,
                                  content: const SizedBox.shrink(),
                                  child: CoolTabLabel(tab),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_tab == 'Config') ...[
                            SizedBox(
                              width: double.infinity,
                              child: ShadSelect<_DatabaseSection>(
                                key: const Key('database-section'),
                                initialValue: _section,
                                onChanged: (value) {
                                  if (value == null) return;
                                  setState(() => _section = value);
                                },
                                options: [
                                  for (final section in _DatabaseSection.values)
                                    if (section != _DatabaseSection.backups ||
                                        widget.serviceType.hasBackups)
                                      ShadOption(
                                        value: section,
                                        child: Text(section.title),
                                      ),
                                ],
                                selectedOptionBuilder: (context, value) =>
                                    Text(value.title),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          if (_tab == 'Logs')
                            RuntimeLogsSection(
                              owner: (
                                kind: OwnerKind.database,
                                uuid: widget.databaseUuid,
                              ),
                            )
                          else if (_section == _DatabaseSection.danger)
                            _dangerZone()
                          else if (_section == _DatabaseSection.variables)
                            EnvironmentVariablesSection(
                              owner: (
                                kind: OwnerKind.database,
                                uuid: widget.databaseUuid,
                              ),
                              credentials:
                                  widget.serviceType ==
                                      DatabaseServiceType.redis
                                  ? const {'REDIS_PASSWORD', 'REDIS_USERNAME'}
                                  : const {},
                            )
                          else if (_section == _DatabaseSection.backups)
                            BackupSchedulesSection(
                              databaseUuid: widget.databaseUuid,
                              type: widget.serviceType,
                              isRunning: _status.startsWith('running'),
                              parentCrumbs: [_name],
                            )
                          else if (_section == _DatabaseSection.storage)
                            StoragesSection(
                              owner: (
                                kind: OwnerKind.database,
                                uuid: widget.databaseUuid,
                              ),
                            )
                          else
                            for (final (i, (title, fields))
                                in _cards.indexed) ...[
                              if (i > 0) const SizedBox(height: 16),
                              CoolCard(
                                title: title,
                                wellPadding: const EdgeInsets.fromLTRB(
                                  16,
                                  16,
                                  16,
                                  4,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: fields.map(_buildField).toList(),
                                ),
                              ),
                            ],
                        ],
                      ),
                    ),
                    if (_tab == 'Config' &&
                        (_section == _DatabaseSection.general ||
                            _section == _DatabaseSection.limits))
                      CoolSaveBar(
                        child: ShadButton(
                          enabled: !_saving,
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
                ),
        ),
      ),
    );
  }

  Widget _dangerZone() => ResourceDangerZone(
    kind: 'database',
    name: _name,
    delete: (api, options) async => (await api.databases.deleteDatabaseByUuid(
      widget.databaseUuid,
      deleteVolumes: options.volumes,
      deleteConnectedNetworks: options.networks,
      deleteConfigurations: options.configurations,
      dockerCleanup: options.dockerCleanup,
      deleteBackups: options.backups,
    ))?.message,
    onDeleted: () => Navigator.of(context).pop(true),
  );

  /// Inputs of these keys hold several lines.
  static bool _isMultiline(String key) =>
      key == 'description' || key.endsWith('_conf');

  Widget _buildField(DraftField field) {
    if (coolifyChoices[field.key] case final choices?) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: ChoiceField<bool>(
          label: field.label,
          value: _draft.flag(field.key),
          options: choices,
          onChanged: (value) => setState(() => _draft[field.key] = value),
        ),
      );
    }
    if (field.type == DraftType.boolean) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(child: CoolFieldLabel(field.label)),
            ShadSwitch(
              value: _draft.flag(field.key),
              onChanged: (value) => setState(() => _draft[field.key] = value),
            ),
          ],
        ),
      );
    }

    final multiline = _isMultiline(field.key);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ShadInputFormField(
        id: field.key,
        controller: _controllers[field.key],
        label: Text(field.label),
        keyboardType: field.type == DraftType.integer
            ? TextInputType.number
            : TextInputType.multiline,
        minLines: multiline ? 3 : 1,
        maxLines: multiline ? 8 : 1,
      ),
    );
  }
}

enum _DatabaseSection {
  general('General'),
  variables('Environment Variables'),
  storage('Persistent Storage'),
  backups('Backups'),
  limits('Resource Limits'),
  danger('Danger Zone');

  const _DatabaseSection(this.title);

  final String title;
}
