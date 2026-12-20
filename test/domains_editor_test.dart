import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/application_config_section_editor.dart';
import 'package:coolify_mobile/components/domains_editor.dart';
import 'package:coolify_mobile/pages/projects/application_config_schema.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  group('normalizeDomain', () {
    test('adds https to a bare host and lowercases it', () {
      expect(
        normalizeDomain(' App.Example.com ').url,
        'https://app.example.com',
      );
    });

    test('keeps http, port and path; drops a lone slash', () {
      expect(
        normalizeDomain('http://example.com:8080/api').url,
        'http://example.com:8080/api',
      );
      expect(
        normalizeDomain('https://example.com/').url,
        'https://example.com',
      );
    });

    test('refuses what Coolify refuses', () {
      for (final input in [
        '',
        'ftp://example.com',
        'a.com,b.com',
        'exa mple.com',
        'https://',
        'https://exa_mple.com',
        'https://example.com:70000',
        'https://example.com/?x=1',
      ]) {
        expect(normalizeDomain(input).url, isNull, reason: input);
        expect(normalizeDomain(input).error, isNotNull, reason: input);
      }
    });

    test('parse and join round-trip the API string', () {
      final list = parseDomains(' https://a.com, ,https://b.com ');
      expect(list, ['https://a.com', 'https://b.com']);
      expect(joinDomains(list), 'https://a.com,https://b.com');
    });
  });

  final patches = <http.Request>[];

  http.Client fakeApi() => MockClient((request) async {
    if (request.method == 'PATCH') patches.add(request);
    return http.Response(
      jsonEncode({
        'uuid': 'a1',
        'name': 'web',
        'build_pack': 'nixpacks',
        'fqdn': request.method == 'PATCH'
            ? jsonDecode(request.body)['domains']
            : 'https://app.example.com,https://www.example.com',
      }),
      200,
      headers: {'content-type': 'application/json'},
    );
  });

  Future<void> pumpEditor(
    WidgetTester tester, {
    String buildPack = 'nixpacks',
  }) async {
    FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    });
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    patches.clear();

    await tester.pumpWidget(
      ShadApp(
        theme: buildLightTheme(),
        builder: (context, child) => ShadSonner(child: child!),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ApplicationConfigSectionEditor(
              application: ApplicationDetails({
                'uuid': 'a1',
                'name': 'web',
                'build_pack': buildPack,
                'fqdn': 'https://app.example.com,https://www.example.com',
              }),
              groups: ApplicationConfigSchema.generalGroups,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await http.runWithClient(() async {
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }, fakeApi);
  }

  testWidgets('the field shows the primary domain and how many more', (
    tester,
  ) async {
    await pumpEditor(tester);
    expect(find.text('https://app.example.com'), findsOneWidget);
    expect(find.text('+1 more domain'), findsOneWidget);
    // No comma separated text input any more.
    expect(
      find.byWidgetPredicate(
        (w) => w is ShadInputFormField && w.id == 'domains',
      ),
      findsNothing,
    );
  });

  testWidgets('remove one, add one, apply and save sends the joined list', (
    tester,
  ) async {
    await pumpEditor(tester);
    await tester.tap(find.byKey(const Key('domains-field')));
    await tester.pumpAndSettle();

    expect(find.byType(DomainsEditorDialog), findsOneWidget);
    expect(find.text('Primary'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove https://www.example.com'));
    await tester.pumpAndSettle();

    // Invalid input stays in the dialog with a message.
    await tester.enterText(find.byType(EditableText).last, 'ftp://x.com');
    await tester.tap(find.byKey(const Key('domain-add')));
    await tester.pumpAndSettle();
    expect(
      find.text('Only http:// and https:// are supported.'),
      findsOneWidget,
    );

    // A duplicate is refused too.
    await tester.enterText(find.byType(EditableText).last, 'app.example.com');
    await tester.tap(find.byKey(const Key('domain-add')));
    await tester.pumpAndSettle();
    expect(find.text('This domain is already in the list.'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).last, 'api.example.com');
    await tester.tap(find.byKey(const Key('domain-add')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('domain-row-https://api.example.com')),
      findsOneWidget,
    );

    // Typed but not added: Apply adds it.
    await tester.enterText(
      find.byType(EditableText).last,
      'http://beta.example.com',
    );
    await tester.tap(find.byKey(const Key('domains-apply')));
    await tester.pumpAndSettle();

    expect(find.byType(DomainsEditorDialog), findsNothing);
    expect(find.text('+2 more domains'), findsOneWidget);
    expect(find.text('Not saved'), findsOneWidget);

    await tapSave(tester);
    expect(patches, hasLength(1));
    expect(jsonDecode(patches.single.body), {
      'domains':
          'https://app.example.com,https://api.example.com,http://beta.example.com',
    });
    expect(find.text('Not saved'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('cancel keeps the domains as they were', (tester) async {
    await pumpEditor(tester);
    await tester.tap(find.byKey(const Key('domains-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove https://app.example.com'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('https://app.example.com'), findsOneWidget);
    expect(find.text('Not saved'), findsNothing);
    await tapSave(tester);
    expect(patches, isEmpty);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('compose apps cannot open the dialog', (tester) async {
    await pumpEditor(tester, buildPack: 'dockercompose');
    expect(find.textContaining('set domains per service'), findsOneWidget);
    await tester.tap(find.byKey(const Key('domains-field')));
    await tester.pumpAndSettle();
    expect(find.byType(DomainsEditorDialog), findsNothing);
  });
}
