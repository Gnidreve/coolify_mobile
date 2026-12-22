import 'package:flutter/material.dart';

import '../../api/coolify_api.dart';
import '../databases/database_form_page.dart';
import '../services/service_page.dart';
import 'application_details_page.dart';

/// What the create flow made. It is handed back through the pages of the
/// flow, so the page that started it can open the configuration on top of
/// itself, as Coolify goes there after creating.
sealed class CreatedResource {
  const CreatedResource(this.uuid);

  final String uuid;
}

class CreatedApplication extends CreatedResource {
  const CreatedApplication(super.uuid);
}

class CreatedDatabase extends CreatedResource {
  const CreatedDatabase(super.uuid, this.type);

  final DatabaseServiceType type;
}

class CreatedService extends CreatedResource {
  const CreatedService(super.uuid);
}

/// Opens the configuration of [resource]; completes when it is closed.
Future<void> openCreatedResource(
  BuildContext context,
  CreatedResource resource, {
  required String projectName,
  required Environment environment,
}) {
  final crumbs = ['Projects', projectName, environment.displayName];
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => switch (resource) {
        CreatedApplication(:final uuid) => ApplicationDetailsPage(
          applicationUuid: uuid,
          fallbackTitle: 'Application',
          parentCrumbs: crumbs,
        ),
        CreatedDatabase(:final uuid, :final type) => DatabaseFormPage(
          serviceType: type,
          databaseUuid: uuid,
          parentCrumbs: crumbs,
        ),
        CreatedService(:final uuid) => ServicePage(
          serviceUuid: uuid,
          fallbackTitle: 'Service',
          parentCrumbs: crumbs,
        ),
      },
    ),
  );
}
