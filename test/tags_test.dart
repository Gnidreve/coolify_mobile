import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/resource_tags.dart';
import 'package:coolify_mobile/pages/projects/application_details_page.dart';
import 'package:coolify_mobile/pages/services/service_page.dart';
import 'package:coolify_mobile/pages/tags/index.dart';
import 'package:coolify_mobile/pages/tags/tag_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_coolify.dart';
import 'support/record_testing.dart';

void main() {
  late FakeCoolify coolify;
  late Map<String, String> tags;
  late Set<String> own;

  Object listOf(Iterable<String> uuids) => [
    for (final uuid in uuids) {'uuid': uuid, 'name': tags[uuid]},
  ];

  setUp(() {
    tags = {'t1': 'production', 't2': 'staging'};
    own = {'t1'};
    coolify = FakeCoolify({
      'GET /tags': (_) => FakeCoolify.json(listOf(tags.keys)),
      'POST /tags': (r) {
        tags['new'] = (jsonDecode(r.body) as Map)['name'] as String;
        return FakeCoolify.json({'uuid': 'new'}, 201);
      },
      'PATCH /tags/*': (r) {
        tags[r.url.pathSegments.last] =
            (jsonDecode(r.body) as Map)['name'] as String;
        return FakeCoolify.json({'uuid': 't1'});
      },
      'DELETE /tags/*': (r) {
        tags.remove(r.url.pathSegments.last);
        return FakeCoolify.json({'message': 'ok'});
      },
      'GET /applications': (_) => FakeCoolify.json([
        {'uuid': 'a1', 'name': 'web', 'status': 'running:healthy'},
      ]),
      'GET /resources': (_) => FakeCoolify.json([
        {'uuid': 'a1', 'name': 'web', 'type': 'application'},
        {'uuid': 's1', 'name': 'plausible', 'type': 'service', 'status': 'x'},
        {'uuid': 's2', 'name': 'other', 'type': 'service', 'status': 'x'},
      ]),
      'GET /services/*/tags': (r) =>
          FakeCoolify.json(listOf(r.url.path.contains('s1') ? ['t1'] : [])),
      'POST /deploy': (_) => FakeCoolify.json({
        'deployments': [
          {'message': 'queued', 'resource_uuid': 'a1', 'deployment_uuid': 'd'},
          {'message': 'Service started', 'resource_uuid': 's1'},
        ],
      }),
      'GET /databases/*/tags': (_) => FakeCoolify.json(listOf(own)),
      'POST /databases/*/tags': (r) {
        for (final name in (jsonDecode(r.body) as Map)['tag_names'] as List) {
          final uuid = tags.entries
              .where((tag) => tag.value == name)
              .firstOrNull
              ?.key;
          tags[uuid ?? 'new-$name'] = name as String;
          own.add(uuid ?? 'new-$name');
        }
        return FakeCoolify.json(listOf(own), 201);
      },
      'DELETE /databases/*/tags/*': (r) {
        own.remove(r.url.pathSegments.last);
        return FakeCoolify.json({'message': 'ok'});
      },
    });
  });

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
    await settleRequests(tester);
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('record-save')));
    await settleRequests(tester);
    await settleRequests(tester);
  }

  group('list', () {
    Future<void> pump(WidgetTester tester) =>
        pumpRecord(tester, coolify, const Scaffold(body: TagsPage()));

    testWidgets('adds a tag', (tester) async {
      tags.clear();
      await pump(tester);
      expect(find.text('No tags yet'), findsOneWidget);
      await tapText(tester, 'New tag');
      await tester.enterText(inputOf('tag_name'), 'x');
      await save(tester);
      expect(find.textContaining('at least 2'), findsOneWidget);
      expect(coolify.writes, isEmpty);
      await tester.enterText(inputOf('tag_name'), ' Shop ');
      await save(tester);
      expect(coolify.lastBody('POST /tags'), {'name': 'shop'});
      expect(find.text('shop'), findsOneWidget);
      await dropToasts(tester);
    });

    testWidgets('shows what was renamed after going back', (tester) async {
      await pump(tester);
      await tapText(tester, 'production');
      expect(find.byType(TagPage), findsOneWidget);
      tags['t1'] = 'live';
      Navigator.of(tester.element(find.byType(TagPage))).pop();
      await tester.pumpAndSettle();
      await settleRequests(tester);
      expect(find.text('live'), findsOneWidget);
    });
  });

  group('page', () {
    Future<void> pump(WidgetTester tester) => pumpRecord(
      tester,
      coolify,
      const TagPage(tag: ResourceTag({'uuid': 't1', 'name': 'production'})),
    );

    testWidgets('redeploys exactly what it shows', (tester) async {
      await pump(tester);
      expect(coolify.sent('GET /applications').single.url.queryParameters, {
        'tag': 'production',
      });
      expect(find.text('web'), findsOneWidget);
      expect(find.text('plausible'), findsOneWidget);
      expect(find.text('other'), findsNothing);

      await tapText(tester, 'Redeploy all');
      await tapText(tester, 'Cancel');
      expect(coolify.writes, isEmpty);
      await tapText(tester, 'Redeploy all');
      expect(find.textContaining('2 resources will be'), findsOneWidget);
      await tapText(tester, 'Redeploy all');
      expect(coolify.writes.single.url.queryParameters, {'uuid': 'a1,s1'});
      expect(find.text('Mass deployment started.'), findsOneWidget);
      await dropToasts(tester);
    });

    testWidgets('says what the token may not deploy', (tester) async {
      coolify
        ..on('GET /resources', (_) => FakeCoolify.json([]))
        ..on(
          'POST /deploy',
          (_) => FakeCoolify.json({
            'deployments': [
              {
                'message': 'Unauthorized to deploy this application.',
                'resource_uuid': 'a1',
              },
            ],
          }),
        );
      await pump(tester);
      await tapText(tester, 'Redeploy all');
      expect(find.textContaining('1 resource will be'), findsOneWidget);
      await tapText(tester, 'Redeploy all');
      expect(find.text('1 of 1 not deployed'), findsOneWidget);
      await dropToasts(tester);

      coolify.on(
        'POST /deploy',
        (_) => FakeCoolify.json({'message': 'queue full'}, 429),
      );
      await tapText(tester, 'Redeploy all');
      await tapText(tester, 'Redeploy all');
      expect(find.text('queue full'), findsOneWidget);
      await dropToasts(tester);
    });

    testWidgets('renames', (tester) async {
      await pump(tester);
      await tapText(tester, 'Rename');
      await save(tester);
      expect(coolify.writes, isEmpty, reason: 'Nothing was changed');
      await tapText(tester, 'Rename');
      await tester.enterText(inputOf('tag_name'), 'live');
      await save(tester);
      expect(coolify.lastBody('PATCH /tags/t1'), {'name': 'live'});
      expect(find.text('live'), findsOneWidget);
      expect(coolify.sent('GET /applications').last.url.queryParameters, {
        'tag': 'live',
      });
      await dropToasts(tester);
    });

    testWidgets('deletes', (tester) async {
      coolify
        ..on('GET /applications', (_) => FakeCoolify.json([]))
        ..on('GET /resources', (_) => FakeCoolify.json([]));
      await pumpRecord(tester, coolify, const Scaffold(body: TagsPage()));
      await tapText(tester, 'production');
      expect(find.text('No resources use this tag'), findsOneWidget);
      expect(find.text('Redeploy all'), findsNothing);
      await tapText(tester, 'Delete tag');
      await tapText(tester, 'Cancel');
      expect(coolify.writes, isEmpty);
      await tapText(tester, 'Delete tag');
      await tapText(tester, 'Delete tag');
      await settleRequests(tester);
      expect(coolify.sent('DELETE /tags/t1'), hasLength(1));
      expect(find.byType(TagPage), findsNothing);
      expect(find.text('production'), findsNothing);
      await dropToasts(tester);
    });

    testWidgets('of a tag that is gone', (tester) async {
      tags.remove('t1');
      await pump(tester);
      expect(find.text('This tag no longer exists.'), findsOneWidget);
    });

    for (final (name, page) in [
      ('web', ApplicationDetailsPage),
      ('plausible', ServicePage),
    ]) {
      testWidgets('opens $name', (tester) async {
        await pump(tester);
        await tapText(tester, name);
        expect(find.byType(page), findsOneWidget);
        Navigator.of(tester.element(find.byType(page))).pop();
        await tester.pumpAndSettle();
        await settleRequests(tester);
        expect(coolify.sent('GET /applications'), hasLength(2));
        await dropToasts(tester);
      });
    }
  });

  group('of a resource', () {
    Future<void> pump(WidgetTester tester) => pumpRecord(
      tester,
      coolify,
      const Scaffold(
        body: SingleChildScrollView(
          child: ResourceTagsSection(
            owner: (kind: OwnerKind.database, uuid: 'd1'),
          ),
        ),
      ),
    );

    testWidgets('are added and removed', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('tags-add')));
      await settleRequests(tester);
      expect(coolify.writes, isEmpty, reason: 'Nothing was typed');

      await tester.enterText(inputOf('tag_names'), ' api  shop ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settleRequests(tester);
      await settleRequests(tester);
      expect(coolify.lastBody('POST /databases/d1/tags'), {
        'tag_names': ['api', 'shop'],
      });
      expect(find.byKey(const Key('tag-remove-shop')), findsOneWidget);
      expect(find.text(' api  shop '), findsNothing);

      await tapText(tester, 'staging');
      expect(find.text('Available tags'), findsNothing);
      for (final tag in ['production', 'staging', 'api', 'shop']) {
        await tester.tap(find.byKey(Key('tag-remove-$tag')));
        await settleRequests(tester);
        await settleRequests(tester);
      }
      expect(find.text('No tags assigned'), findsOneWidget);
      expect(coolify.sent('DELETE /databases/d1/tags/*'), hasLength(4));
    });

    testWidgets('keep what was typed when it failed', (tester) async {
      await pump(tester);
      coolify.on(
        'POST /databases/*/tags',
        (_) => FakeCoolify.json({'message': 'too short'}, 422),
      );
      await tester.enterText(inputOf('tag_names'), 'x');
      await tester.tap(find.byKey(const Key('tags-add')));
      await settleRequests(tester);
      expect(find.text('too short'), findsOneWidget);
      expect(find.text('x'), findsOneWidget);
      await dropToasts(tester);
    });
  });
}
