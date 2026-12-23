import 'package:coolify_mobile/pages/projects/application_config_schema.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_coolify.dart';

void main() {
  // The client refuses fields that the spec does not have. That showed only
  // when someone saved such a field.
  test('every field of the settings pages can be saved', () async {
    final coolify = FakeCoolify(
      {
        '* /applications/a1': (_) => FakeCoolify.json({'uuid': 'a1'}),
      },
      null,
      false,
    );
    final api = coolify.api;
    final groups = [
      ...ApplicationConfigSchema.generalGroups,
      ...ApplicationConfigSchema.domainsGroups,
      ...ApplicationConfigSchema.advancedGroups,
      ...ApplicationConfigSchema.healthCheckGroups,
      ...ApplicationConfigSchema.gitGroups,
      ...ApplicationConfigSchema.webhookGroups,
      ...ApplicationConfigSchema.limitsGroups,
    ];
    final refused = <String>[];
    for (final field in groups.expand((group) => group.fields)) {
      if (!field.editable) continue;
      try {
        await api.updateApplication('a1', {field.key: null});
      } catch (error) {
        refused.add('${field.key}: $error');
      }
    }
    expect(refused, isEmpty);
  });
}
