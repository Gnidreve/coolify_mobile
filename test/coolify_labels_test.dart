import 'package:coolify_mobile/core/utils/coolify_labels.dart';
import 'package:coolify_mobile/pages/databases/database_form_page.dart';
import 'package:coolify_mobile/pages/projects/application_config_schema.dart';
import 'package:flutter_test/flutter_test.dart';

/// Options of one API request. Coolify's web UI has no such setting.
const _notInCoolify = {'instant_deploy', 'force_domain_override'};

void main() {
  test('every setting the app shows has the name Coolify gives it', () {
    final keys = {
      for (final field in ApplicationConfigSchema.allDefinitions)
        if (field.editable && !field.hidden) field.key,
      for (final type in DatabaseServiceType.values)
        for (final field in DatabaseFormPage.fieldsOf(type)) field.key,
    };
    expect(
      keys.difference(coolifyLabels.keys.toSet()).difference(_notInCoolify),
      isEmpty,
      reason: 'Look the name up in the web UI and add it to coolifyLabels.',
    );
  });

  test('every setting of an application is on exactly one card', () {
    final shown = [
      for (final group in [
        ...ApplicationConfigSchema.generalGroups,
        ...ApplicationConfigSchema.domainsGroups,
        ...ApplicationConfigSchema.advancedGroups,
        ...ApplicationConfigSchema.healthCheckGroups,
        ...ApplicationConfigSchema.gitGroups,
        ...ApplicationConfigSchema.webhookGroups,
        ...ApplicationConfigSchema.limitsGroups,
      ])
        for (final field in group.fields) field.key,
    ];
    final editable = [
      for (final field in ApplicationConfigSchema.allDefinitions)
        if (field.editable &&
            !field.hidden &&
            // Set by the question about a domain conflict.
            field.key != 'force_domain_override')
          field.key,
    ];
    expect(shown, unorderedEquals(editable));
  });
}
