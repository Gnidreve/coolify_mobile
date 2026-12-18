import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/notification_settings.dart';
import '../core/services/push_target.dart';
import '../pages/databases/database_form_page.dart';
import '../pages/notifications/index.dart';
import '../pages/projects/application_deployment_details_page.dart';
import '../pages/projects/application_details_page.dart';
import '../pages/servers/index.dart';

/// The page a push target opens, or null for one the app shows in the browser.
Widget? pushTargetPage(PushTarget target) {
  return switch (target) {
    DeploymentTarget(:final deploymentUuid, :final applicationName) =>
      ApplicationDeploymentDetailsPage(
        deploymentUuid: deploymentUuid,
        parentCrumbs: [?applicationName, 'Deployment'],
      ),
    ApplicationTarget(:final applicationUuid, :final name) =>
      ApplicationDetailsPage(
        applicationUuid: applicationUuid,
        fallbackTitle: name ?? 'Application',
      ),
    DatabaseTarget(:final databaseUuid, :final engine) =>
      switch (DatabaseServiceType.fromApiValue(engine)) {
        final type? => DatabaseFormPage(
          serviceType: type,
          databaseUuid: databaseUuid,
          context: const DatabaseContext(
            projectName: '',
            projectUuid: '',
            environmentUuid: '',
            environmentName: '',
          ),
        ),
        null => null,
      },
    ServerTarget(:final serverUuid) => ServerEditorPage(uuid: serverUuid),
    NotificationsTarget() => const NotificationChannelPage(
      channel: NotificationChannel.fcm,
    ),
    WebTarget() => null,
  };
}

/// Opens what a tapped push message is about on top of the current page.
Future<void> openPushTarget(BuildContext context, PushTarget target) async {
  final page = pushTargetPage(target);
  if (page != null) {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
    return;
  }
  if (target is WebTarget) {
    await launchUrl(Uri.parse(target.url), mode: LaunchMode.inAppBrowserView);
  }
}
