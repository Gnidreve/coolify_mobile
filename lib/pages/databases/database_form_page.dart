import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/draft_controllers.dart';
import '../../core/services/app_toast.dart';
import '../../components/coolify_scope.dart';
import '../../core/utils/draft.dart';
import '../../components/state_views.dart';
import '../../design/coolify_widgets.dart';
import '../projects/resource_create_selection.dart';
import '../projects/resource_placement_card.dart';

class DatabaseContext {
  const DatabaseContext({
    required this.projectName,
    required this.projectUuid,
    required this.environmentUuid,
    required this.environmentName,
    this.placement,
  });

  final String projectName;
  final String projectUuid;
  final String environmentUuid;
  final String environmentName;

  /// Server and destination picked in the create wizard; only for creating.
  final ResourcePlacement? placement;
}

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

class DatabaseFormPage extends StatefulWidget {
  const DatabaseFormPage({
    super.key,
    required this.serviceType,
    required this.context,
    this.databaseUuid,
  });

  final DatabaseServiceType serviceType;
  final DatabaseContext context;
  final String? databaseUuid;

  bool get isEditing => databaseUuid != null;

  @override
  State<DatabaseFormPage> createState() => _DatabaseFormPageState();
}

class _DatabaseFormPageState extends State<DatabaseFormPage> {
  late final Draft _draft;
  late final DraftControllers _controllers;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  _DatabaseSection _section = _DatabaseSection.general;

  static const _advancedEditKeys = {
    'is_public',
    'public_port',
    'public_port_timeout',
    'limits_memory',
    'limits_memory_swap',
    'limits_memory_swappiness',
    'limits_memory_reservation',
    'limits_cpus',
    'limits_cpuset',
    'limits_cpu_shares',
  };

  static const List<DraftField> _commonPatchFields = [
    DraftField('name', DraftType.text),
    DraftField('description', DraftType.text),
    DraftField('image', DraftType.text),
    DraftField('is_public', DraftType.boolean),
    DraftField('public_port', DraftType.integer),
    DraftField('public_port_timeout', DraftType.integer),
    DraftField('limits_memory', DraftType.text),
    DraftField('limits_memory_swap', DraftType.text),
    DraftField('limits_memory_swappiness', DraftType.integer),
    DraftField('limits_memory_reservation', DraftType.text),
    DraftField('limits_cpus', DraftType.text),
    DraftField('limits_cpuset', DraftType.text),
    DraftField('limits_cpu_shares', DraftType.integer),
  ];

  static const Map<DatabaseServiceType, List<DraftField>> _serviceFields = {
    DatabaseServiceType.postgresql: [
      DraftField('postgres_user', DraftType.text),
      DraftField('postgres_password', DraftType.text),
      DraftField('postgres_db', DraftType.text),
      DraftField('postgres_initdb_args', DraftType.text),
      DraftField('postgres_host_auth_method', DraftType.text),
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
      DraftField('sqlite_databases', DraftType.text),
      DraftField('instant_deploy', DraftType.boolean),
    ],
  };

  /// Fields the create endpoint of an engine does not accept (it generates
  /// them); they can only be edited afterwards. See openapi.yaml.
  static const _createUnsupportedKeys = <DatabaseServiceType, Set<String>>{
    // A SQLite database is a file, not a network service: no public port.
    DatabaseServiceType.sqlite: {
      'is_public',
      'public_port',
      'public_port_timeout',
    },
    DatabaseServiceType.mongodb: {
      'mongo_initdb_root_password',
      'mongo_initdb_database',
    },
  };

  /// Every field of this engine; the create endpoint takes all but
  /// [_createUnsupportedKeys].
  List<DraftField> get _fields => [
    ..._commonPatchFields,
    ..._serviceFields[widget.serviceType]!,
  ];

  Set<String> get _createKeys {
    final unsupported = _createUnsupportedKeys[widget.serviceType] ?? const {};
    return {
      for (final field in _fields)
        if (!unsupported.contains(field.key)) field.key,
    };
  }

  /// Server, network and environment of a new database: picked before, not
  /// typed here.
  Map<String, Object?> get _placement => {
    'project_uuid': widget.context.projectUuid,
    'environment_uuid': widget.context.environmentUuid,
    'environment_name': widget.context.environmentName,
    'server_uuid': widget.context.placement?.serverUuid,
    'destination_uuid': widget.context.placement?.destinationUuid,
  }..removeWhere((_, value) => value == null || '$value'.isEmpty);

  List<DraftField> get _visibleFields {
    if (!widget.isEditing) {
      final keys = _createKeys;
      return _fields.where((f) => keys.contains(f.key)).toList();
    }
    return _fields.where((f) {
      final isAdvanced = _advancedEditKeys.contains(f.key);
      return _section == _DatabaseSection.advanced ? isAdvanced : !isAdvanced;
    }).toList();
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
    if (!widget.isEditing) {
      setState(() => _loading = false);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyScope.of(context).client();
      final database = await api.getDatabase(widget.databaseUuid!);
      if (!mounted) return;
      _draft.load({
        for (final field in _fields) field.key: database.rawJson[field.key],
      });
      _controllers.pull();
      setState(() {});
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

  Future<void> _save() async {
    if (_saving) return;

    final changes = _draft.changeSet(
      creating: !widget.isEditing,
      only: widget.isEditing ? null : _createKeys,
      fixed: _placement,
    );
    if (!changes.isValid) {
      AppToast.error(context, changes.message, title: 'Validation failed');
      return;
    }
    if (widget.isEditing && changes.isEmpty) {
      AppToast.info(context, 'Nothing to save.');
      return;
    }
    final body = changes.body.cast<String, dynamic>();

    setState(() => _saving = true);

    try {
      final api = await CoolifyScope.of(context).client();
      if (widget.isEditing) {
        await api.databases.updateDatabaseByUuid(
          widget.databaseUuid!,
          requestFromMap(
            body,
            UpdateDatabaseByUuidRequest.fromJson,
            (request) => request.toJson(),
            explicitNulls: true,
          ),
        );
      } else {
        final databases = api.databases;
        await switch (widget.serviceType) {
          DatabaseServiceType.postgresql => databases.createDatabasePostgresql(
            requestFromMap(
              body,
              CreateDatabasePostgresqlRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
          DatabaseServiceType.clickhouse => databases.createDatabaseClickhouse(
            requestFromMap(
              body,
              CreateDatabaseClickhouseRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
          DatabaseServiceType.dragonfly => databases.createDatabaseDragonfly(
            requestFromMap(
              body,
              CreateDatabaseDragonflyRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
          DatabaseServiceType.redis => databases.createDatabaseRedis(
            requestFromMap(
              body,
              CreateDatabaseRedisRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
          DatabaseServiceType.keydb => databases.createDatabaseKeydb(
            requestFromMap(
              body,
              CreateDatabaseKeydbRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
          DatabaseServiceType.mariadb => databases.createDatabaseMariadb(
            requestFromMap(
              body,
              CreateDatabaseMariadbRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
          DatabaseServiceType.mysql => databases.createDatabaseMysql(
            requestFromMap(
              body,
              CreateDatabaseMysqlRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
          DatabaseServiceType.mongodb => databases.createDatabaseMongodb(
            requestFromMap(
              body,
              CreateDatabaseMongodbRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
          DatabaseServiceType.sqlite => databases.createDatabaseSqlite(
            requestFromMap(
              body,
              CreateDatabaseSqliteRequest.fromJson,
              (request) => request.toJson(),
            ),
          ),
        };
      }

      if (!mounted) return;
      AppToast.success(
        context,
        widget.isEditing ? 'Database updated.' : 'Database created.',
      );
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
    return Scaffold(
      endDrawer: const AppSidebarDrawer(),
      appBar: AppPageHeader(
        crumbs: [
          'Projects',
          // Opened from a push message, the project is not known.
          if (widget.context.projectName.isNotEmpty) widget.context.projectName,
          if (widget.context.environmentName.isNotEmpty)
            widget.context.environmentName,
          widget.isEditing
              ? 'Edit ${widget.serviceType.title}'
              : 'Add ${widget.serviceType.title}',
        ],
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const LoadingStateView()
            : _error != null
            ? ErrorStateView(message: _error!, onRetry: _load)
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (widget.isEditing) ...[
                          ShadTabs<_DatabaseSection>(
                            value: _section,
                            onChanged: (value) =>
                                setState(() => _section = value),
                            tabs: const [
                              ShadTab(
                                value: _DatabaseSection.general,
                                content: SizedBox.shrink(),
                                child: CoolTabLabel('General'),
                              ),
                              ShadTab(
                                value: _DatabaseSection.advanced,
                                content: SizedBox.shrink(),
                                child: CoolTabLabel('Advanced'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (!widget.isEditing &&
                            widget.context.placement != null) ...[
                          ResourcePlacementCard(
                            placement: widget.context.placement!,
                          ),
                          const SizedBox(height: 16),
                        ],
                        CoolCard(
                          title: widget.isEditing
                              ? (_section == _DatabaseSection.general
                                    ? 'General'
                                    : 'Advanced')
                              : widget.serviceType.title,
                          wellPadding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _visibleFields.map(_buildField).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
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
                          : Text(widget.isEditing ? 'Save' : 'Create'),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// Inputs of these keys hold several lines.
  static bool _isMultiline(String key) =>
      key == 'description' || key.endsWith('_conf');

  Widget _buildField(DraftField field) {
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

enum _DatabaseSection { general, advanced }
