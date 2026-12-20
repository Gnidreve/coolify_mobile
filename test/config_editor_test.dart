import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/application_config_section_editor.dart';
import 'package:coolify_mobile/pages/projects/application_config_schema.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  final patches = <http.Request>[];

  http.Client fakeApi() => MockClient((request) async {
    if (request.method == 'PATCH') patches.add(request);
    return http.Response(
      jsonEncode({
        'uuid': 'a1',
        'name': 'web',
        'description': request.method == 'PATCH' ? 'changed' : 'old',
      }),
      200,
      headers: {'content-type': 'application/json'},
    );
  });

  Future<void> pumpEditor(
    WidgetTester tester, {
    List<ApplicationConfigFieldDefinition>? fields,
    Map<String, dynamic> raw = const {},
  }) async {
    FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    });
    tester.view.physicalSize = const Size(1080, 40000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    patches.clear();

    await http.runWithClient(() async {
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
                  'description': 'old',
                  ...raw,
                }),
                groups: fields == null
                    ? ApplicationConfigSchema.generalGroups
                    : const [],
                fields: fields ?? const [],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }, fakeApi);
  }

  Future<void> tapSave(WidgetTester tester) async {
    await http.runWithClient(() async {
      await tester.tap(find.text('Save'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }, fakeApi);
  }

  test('server and destination are not editable after creation', () {
    // Picked once in the create wizard; no section may offer to change them.
    for (final key in ['server_uuid', 'destination_uuid']) {
      final field = ApplicationConfigSchema.allDefinitions.firstWhere(
        (field) => field.key == key,
      );
      expect(field.hidden, isTrue, reason: key);
    }
    final shown = [
      for (final group in ApplicationConfigSchema.generalGroups)
        ...group.fields,
      ...ApplicationConfigSchema.gitFields,
      ...ApplicationConfigSchema.advancedFields,
      ...ApplicationConfigSchema.limitsFields,
      ...ApplicationConfigSchema.webhookFields,
      ...ApplicationConfigSchema.healthCheckFields,
    ].map((field) => field.key);
    expect(shown, isNot(contains('destination_uuid')));
    expect(shown, isNot(contains('server_uuid')));
  });

  testWidgets('saving without changes sends nothing', (tester) async {
    await pumpEditor(tester);
    await tapSave(tester);

    expect(patches, isEmpty);
    expect(find.text('Nothing to save.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('saving sends only the fields that changed', (tester) async {
    await pumpEditor(tester);

    await tester.enterText(
      find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is ShadInputFormField && w.id == 'description',
        ),
        matching: find.byType(EditableText),
      ),
      'changed',
    );
    await tapSave(tester);

    expect(patches, hasLength(1));
    expect(patches.single.url.path, '/api/v1/applications/a1');
    expect(jsonDecode(patches.single.body), {'description': 'changed'});
    await tester.pump(const Duration(seconds: 10));
  });

  Finder input(String key) => find.descendant(
    of: find.byWidgetPredicate((w) => w is ShadInputFormField && w.id == key),
    matching: find.byType(EditableText),
  );

  testWidgets('emptying a text field clears it', (tester) async {
    await pumpEditor(tester);
    await tester.enterText(input('description'), '');
    await tapSave(tester);

    expect(jsonDecode(patches.single.body), {'description': null});
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('an empty number is cleared, not sent as 0', (tester) async {
    await pumpEditor(
      tester,
      fields: ApplicationConfigSchema.healthCheckFields,
      raw: {'health_check_interval': 30},
    );
    await tester.enterText(input('health_check_interval'), '');
    await tapSave(tester);

    expect(jsonDecode(patches.single.body), {'health_check_interval': null});
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a number that is none sends nothing and says why', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      fields: ApplicationConfigSchema.healthCheckFields,
      raw: {'health_check_interval': 30},
    );
    await tester.enterText(input('health_check_interval'), 'soon');
    await tapSave(tester);

    expect(patches, isEmpty);
    expect(
      find.text('Health check interval must be a whole number.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 10));
  });
}
