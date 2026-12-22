import 'dart:convert';

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/components/application_config_section_editor.dart';
import 'package:coolify_mobile/pages/projects/application_config_schema.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/fake_coolify.dart';

void main() {
  final coolify = FakeCoolify({
    '* /applications/a1': (request) => FakeCoolify.json({
      'uuid': 'a1',
      'name': 'web',
      'description': request.method == 'PATCH' ? 'changed' : 'old',
    }),
  });

  List<http.Request> patches() => coolify.sent('PATCH /applications/a1');

  Future<void> pumpEditor(
    WidgetTester tester, {
    List<ApplicationConfigFieldDefinition>? fields,
    Map<String, dynamic> raw = const {},
  }) async {
    tester.view.physicalSize = const Size(1080, 40000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    coolify.requests.clear();

    await tester.pumpWidget(
      coolify.scope(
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
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.text('Save'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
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

    expect(patches(), isEmpty);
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

    expect(patches(), hasLength(1));
    expect(patches().single.url.path, '/api/v1/applications/a1');
    expect(jsonDecode(patches().single.body), {'description': 'changed'});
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

    expect(jsonDecode(patches().single.body), {'description': null});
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

    expect(jsonDecode(patches().single.body), {'health_check_interval': null});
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

    expect(patches(), isEmpty);
    expect(
      find.text('Health check interval must be a whole number.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 10));
  });

  Finder switchOf(String label) => find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(Row)).first,
    matching: find.byType(ShadSwitch),
  );

  testWidgets('switches show the settings of the application', (tester) async {
    await pumpEditor(
      tester,
      fields: [
        ...ApplicationConfigSchema.advancedFields,
        ...ApplicationConfigSchema.generalGroups.expand((g) => g.fields),
      ],
      raw: {
        'settings': {
          'is_force_https_enabled': true,
          'is_auto_deploy_enabled': true,
          'is_static': false,
          'is_build_server_enabled': true,
        },
      },
    );
    bool on(String label) => tester.widget<ShadSwitch>(switchOf(label)).value;
    expect(on('Is force https enabled'), isTrue);
    expect(on('Is auto deploy enabled'), isTrue);
    expect(on('Use build server'), isTrue);
    expect(on('Is static'), isFalse);

    await tester.tap(switchOf('Is force https enabled'));
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(jsonDecode(patches().single.body), {
      'is_force_https_enabled': false,
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('labels and Dockerfile are plain here, encoded in the request', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      fields: ApplicationConfigSchema.advancedFields,
      raw: {
        'custom_labels': base64Encode(utf8.encode('a=1')),
        'dockerfile': 'FROM nginx',
      },
    );
    expect(find.text('a=1'), findsOneWidget);
    await tester.enterText(input('custom_labels'), 'a=2');
    await tester.enterText(input('dockerfile'), 'FROM caddy');
    await tapSave(tester);
    expect(jsonDecode(patches().single.body), {
      'custom_labels': base64Encode(utf8.encode('a=2')),
      'dockerfile': base64Encode(utf8.encode('FROM caddy')),
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('Railpack can be picked, Nixpacks is marked deprecated', (
    tester,
  ) async {
    await pumpEditor(tester, raw: {'build_pack': 'nixpacks'});
    expect(find.text('Nixpacks is deprecated'), findsOneWidget);

    await tester.tap(find.text('Nixpacks (deprecated)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Railpack').last);
    await tester.pumpAndSettle();
    expect(find.text('Nixpacks is deprecated'), findsNothing);
    await tapSave(tester);
    expect(jsonDecode(patches().single.body), {'build_pack': 'railpack'});
    await tester.pump(const Duration(seconds: 10));
  });
}
