import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/backup_schedules.dart';
import 'package:coolify_mobile/core/utils/draft.dart';
import 'package:coolify_mobile/core/utils/format_bytes.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

void main() {
  late FakeCoolify coolify;
  late List<Map<String, Object?>> schedules;

  const path = '/databases/d1/backups';
  const schedule = <String, Object?>{
    'uuid': 'b1',
    'enabled': true,
    'frequency': 'daily',
    'save_s3': false,
    'disable_local_backup': false,
    'dump_all': false,
    'databases_to_backup': 'app,stats',
    'timeout': 3600,
    'missing_backup_notification_days': 0,
    'database_backup_retention_amount_locally': 7,
    'database_backup_retention_days_locally': 0,
    'database_backup_retention_max_storage_locally': '0.5000000',
    'database_backup_retention_amount_s3': 0,
    'database_backup_retention_days_s3': 0,
    'database_backup_retention_max_storage_s3': '0.0000000',
    's3_storage_uuid': null,
    's3_storage_uuids': <String>[],
    'executions': <Object?>[],
  };

  Map<String, Object?> run(
    String uuid,
    String status, {
    bool? uploaded,
    bool local = true,
  }) => {
    'uuid': uuid,
    'status': status,
    'database_name': 'app',
    'filename': '/data/coolify/backups/$uuid.dmp',
    'size': 1572864,
    'message': 'output of $uuid',
    's3_uploaded': uploaded,
    's3_storage_deleted': false,
    'local_storage_deleted': !local,
    'created_at': '2026-01-01T00:00:00Z',
    'finished_at': '2026-01-01T00:00:12Z',
  };

  Future<void> pump(
    WidgetTester tester, {
    DatabaseServiceType type = DatabaseServiceType.postgresql,
    bool isRunning = true,
  }) async {
    coolify = FakeCoolify({
      'GET $path': (_) => FakeCoolify.json(schedules),
      'POST $path': (request) {
        schedules = [
          {...schedule, 'uuid': 'new', ...jsonDecode(request.body) as Map},
        ];
        return FakeCoolify.json({'uuid': 'new', 'message': 'ok'}, 201);
      },
      'PATCH $path/*': (_) => FakeCoolify.json({'message': 'ok'}),
      'DELETE $path/*': (_) => FakeCoolify.json({'message': 'ok'}),
      'DELETE $path/*/executions/*': (_) => FakeCoolify.json({'message': 'ok'}),
      'GET /s3-storages': (_) => FakeCoolify.json([
        {'uuid': 's1', 'name': 'Hetzner', 'type': 's3', 'is_usable': true},
        {'uuid': 's2', 'name': 'NAS', 'type': 'sftp', 'is_usable': true},
        {'uuid': 's3', 'name': 'Broken', 'type': 's3', 'is_usable': false},
      ]),
    });
    await pumpRecord(
      tester,
      coolify,
      Scaffold(
        body: SingleChildScrollView(
          child: BackupSchedulesSection(
            databaseUuid: 'd1',
            type: type,
            isRunning: isRunning,
          ),
        ),
      ),
    );
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('daily').first);
    await tester.pumpAndSettle();
    await settleRequests(tester);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> save(WidgetTester tester) async {
    await tester.pump();
    await tapKey(tester, 'draft-save');
    await settleRequests(tester);
  }

  Object? sent() => jsonDecode(coolify.writes.single.body);

  setUp(() => schedules = [schedule]);

  testWidgets('a new schedule only needs a frequency, then opens', (
    tester,
  ) async {
    schedules = [];
    await pump(tester);
    expect(find.text('No scheduled backups'), findsOneWidget);
    await tapKey(tester, 'schedule-add');
    await tapKey(tester, 'record-save');
    expect(find.text('Frequency must not be empty.'), findsOneWidget);

    await tester.tap(find.text('weekly'));
    await tapKey(tester, 'record-save');
    await settleRequests(tester);
    await tester.pumpAndSettle();
    await settleRequests(tester);
    expect(sent(), {'frequency': 'weekly'});
    expect(find.byKey(const Key('backup-now')), findsOneWidget);
  });

  testWidgets('databases are chips, and only what changed is sent', (
    tester,
  ) async {
    await pump(tester);
    await open(tester);
    await tester.tap(find.byTooltip('Remove stats'));
    await tester.pump();
    // Typed but not added: still counts.
    await tester.enterText(find.byKey(const Key('chips-input')), 'logs');
    await tester.enterText(
      inputOf('database_backup_retention_max_storage_locally'),
      '1,5',
    );
    await save(tester);
    expect(sent(), {
      'databases_to_backup': 'app,logs',
      'database_backup_retention_max_storage_locally': 1.5,
    });
    await dropToasts(tester);
  });

  testWidgets('there is nothing to save without changes', (tester) async {
    await pump(tester);
    await open(tester);
    expect(find.byKey(const Key('draft-save')), findsNothing);
  });

  testWidgets('turning S3 on sends the storages along', (tester) async {
    await pump(tester);
    await open(tester);
    await tapKey(tester, 'save_s3');
    expect(find.text('Hetzner'), findsOneWidget);
    expect(find.textContaining('Broken'), findsNothing);
    // The first one is preselected.
    await tester.tap(find.text('NAS'));
    await tester.pump();
    await save(tester);
    expect(sent(), {
      'save_s3': true,
      's3_storage_uuids': ['s1', 's2'],
    });
    await dropToasts(tester);
  });

  testWidgets('S3 without a storage is refused', (tester) async {
    schedules = [
      {
        ...schedule,
        'save_s3': true,
        's3_storage_uuids': ['s3'],
      },
    ];
    await pump(tester);
    await open(tester);
    // Selected before it stopped working.
    expect(find.text('Broken (unavailable)'), findsOneWidget);
    await tapKey(tester, 'storage-s3');
    await save(tester);
    expect(find.text('Select an S3 storage.'), findsOneWidget);
    expect(coolify.writes, isEmpty);
    await dropToasts(tester);
  });

  testWidgets('turning S3 off keeps the local copy', (tester) async {
    schedules = [
      {
        ...schedule,
        'save_s3': true,
        'disable_local_backup': true,
        's3_storage_uuids': ['s1'],
      },
    ];
    await pump(tester);
    await open(tester);
    await tapKey(tester, 'save_s3');
    await save(tester);
    expect(sent(), {'save_s3': false, 'disable_local_backup': false});
    await dropToasts(tester);
  });

  testWidgets('backs up now and waits for the run', (tester) async {
    await pump(tester);
    await open(tester);
    await tapKey(tester, 'backup-now');
    await settleRequests(tester);
    expect(sent(), {'backup_now': true});

    schedules = [
      {
        ...schedule,
        'executions': [run('r1', 'success')],
      },
    ];
    await tester.pump(const Duration(seconds: 5));
    await settleRequests(tester);
    expect(find.text('Success'), findsOneWidget);
    expect(find.textContaining('1.5 MB'), findsOneWidget);
    expect(find.textContaining('12 s'), findsOneWidget);
    // Nothing runs any more, so it stops asking.
    final asked = coolify.sent('GET $path').length;
    await tester.pump(const Duration(seconds: 20));
    await settleRequests(tester);
    expect(coolify.sent('GET $path'), hasLength(asked));
    await dropToasts(tester);
  });

  testWidgets('a stopped database cannot be backed up', (tester) async {
    await pump(tester, isRunning: false);
    await open(tester);
    final button = tester.widget<ShadButton>(
      find.byKey(const Key('backup-now')),
    );
    expect(button.enabled, isFalse);
  });

  testWidgets('deleting a backup offers S3 only for a copy there', (
    tester,
  ) async {
    schedules = [
      {
        ...schedule,
        'executions': [
          run('r1', 'success', uploaded: true),
          run('r2', 'success', uploaded: false),
          run('r3', 'failed'),
        ],
      },
    ];
    await pump(tester);
    await open(tester);
    expect(find.text('Local · S3'), findsOneWidget);
    expect(find.text('Local · S3 failed'), findsOneWidget);
    expect(find.text('S3 warning'), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
    expect(find.text('Local'), findsNothing);

    await tester.tap(find.text('Local · S3 failed'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('execution-delete')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('delete-s3')), findsNothing);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(coolify.writes, isEmpty);

    await tester.tap(find.text('Local · S3'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('execution-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-s3')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete backup'));
    await settleRequests(tester);
    final url = coolify.writes.single.url;
    expect(url.path, endsWith('$path/b1/executions/r1'));
    expect(url.queryParameters, {'delete_s3': 'true'});
    await dropToasts(tester);
  });

  testWidgets('deletes the schedule, by default not the copies on S3', (
    tester,
  ) async {
    schedules = [
      {
        ...schedule,
        'executions': [run('r1', 'success', uploaded: true)],
      },
    ];
    await pump(tester);
    await open(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    await tapKey(tester, 'schedule-delete');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete schedule').last);
    await settleRequests(tester);
    final url = coolify.writes.single.url;
    expect(url.path, endsWith('$path/b1'));
    expect(url.queryParameters, {'delete_s3': 'false'});
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('draft-save')), findsNothing);
    await dropToasts(tester);
  });

  testWidgets('each engine has its own choice of databases', (tester) async {
    await pump(tester, type: DatabaseServiceType.mongodb);
    await open(tester);
    expect(find.text('Databases to include'), findsOneWidget);
    expect(find.text('Database selection'), findsNothing);
  });

  test('no backups for the key-value stores', () {
    expect(
      DatabaseServiceType.values.where((type) => !type.hasBackups),
      unorderedEquals([
        DatabaseServiceType.redis,
        DatabaseServiceType.keydb,
        DatabaseServiceType.dragonfly,
      ]),
    );
  });

  test('sizes lose their padding, round numbers keep their zeros', () {
    String size(Object? value) =>
        '${BackupSchedule({'database_backup_retention_max_storage_s3': value}).formValues['database_backup_retention_max_storage_s3']}';
    expect(size('0.0000000'), '0');
    expect(size('0.5000000'), '0.5');
    expect(size('10.0000000'), '10');
    expect(size(100), '100');
    expect(formatBytes(0), '0 B');
    expect(formatBytes(1536), '1.5 KB');
    expect(formatBytes(5 * 1024 * 1024 * 1024), '5.0 GB');
  });

  test('a decimal must be a number', () {
    final draft = Draft(const [DraftField('size', DraftType.decimal)]);
    draft['size'] = 'much';
    expect(draft.changeSet().isValid, isFalse);
    draft['size'] = '2';
    expect(draft.changeSet().body, {'size': 2});
  });

  testWidgets('says when a new schedule is refused', (tester) async {
    schedules = [];
    await pump(tester);
    coolify.on(
      'POST $path',
      (_) => FakeCoolify.json({'message': 'Bad frequency.'}, 422),
    );
    await tapKey(tester, 'schedule-add');
    await tester.tap(find.text('weekly'));
    await tapKey(tester, 'record-save');
    await settleRequests(tester);
    expect(find.textContaining('Bad frequency.'), findsOneWidget);
    expect(schedules, isEmpty);
  });

  testWidgets('says when storages do not load, or a backup is refused', (
    tester,
  ) async {
    schedules = [
      {
        ...schedule,
        'save_s3': true,
        's3_storage_uuids': ['s1'],
      },
    ];
    await pump(tester);
    coolify
      ..on('GET /s3-storages', (_) => FakeCoolify.json({}, 500))
      ..on(
        'PATCH $path/*',
        (_) => FakeCoolify.json({'message': 'Not allowed.'}, 403),
      );
    await open(tester);
    expect(find.text('Retry'), findsOneWidget);
    coolify.on(
      'GET /s3-storages',
      (_) => FakeCoolify.json([
        {'uuid': 's1', 'name': 'Hetzner', 'type': 's3', 'is_usable': true},
      ]),
    );
    await tester.tap(find.text('Retry'));
    await settleRequests(tester);
    expect(find.text('Hetzner'), findsOneWidget);

    await tester.tap(find.text('Keep local backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete after S3 upload').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('draft-save')), findsOneWidget);
    await tapKey(tester, 'draft-reset');
    await tester.pumpAndSettle();
    expect(find.text('Keep local backup'), findsOneWidget);

    await tapKey(tester, 'backup-now');
    await settleRequests(tester);
    expect(find.textContaining('Not allowed.'), findsOneWidget);
    await dropToasts(tester);
  });

  testWidgets('a dump of everything is named so, a long history opens', (
    tester,
  ) async {
    schedules = [
      {
        ...schedule,
        'dump_all': true,
        'executions': [
          for (var i = 0; i < 24; i++)
            {
              ...run('r$i', i == 0 ? 'running' : 'success', uploaded: true),
              'database_name': '',
              's3_storage_deleted': true,
            },
        ],
      },
    ];
    await pump(tester);
    await open(tester);
    tester.view.physicalSize = const Size(1236, 12000);
    await tester.pumpAndSettle();
    final shown = find.text('All databases').evaluate().length;
    expect(find.textContaining('S3 deleted'), findsWidgets);
    await tester.tap(find.textContaining(RegExp(r'^Show \d+ more')));
    await tester.pumpAndSettle();
    expect(find.text('All databases').evaluate().length, greaterThan(shown));

    // The first one still runs, and cannot be deleted yet.
    await tester.tap(find.byType(CoolListRow).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(LucideIcons.x));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('execution-delete')), findsNothing);
  });

  testWidgets('MySQL can dump everything too', (tester) async {
    schedules = [schedule];
    await pump(tester, type: DatabaseServiceType.mysql);
    await open(tester);
    await tester.tap(find.text('Specific databases'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All databases').last);
    await tester.pumpAndSettle();
    await save(tester);
    expect(coolify.lastBody('PATCH $path/*')['dump_all'], isTrue);
    await dropToasts(tester);
  });

  testWidgets('a schedule deleted elsewhere keeps what is on the page', (
    tester,
  ) async {
    await pump(tester, type: DatabaseServiceType.mariadb);
    await open(tester);
    expect(find.text('Specific databases'), findsOneWidget);
    schedules = [];
    await tapKey(tester, 'backup-now');
    await settleRequests(tester);
    await tester.pump(const Duration(seconds: 5));
    await settleRequests(tester);
    expect(find.text('Specific databases'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
