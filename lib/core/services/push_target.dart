import 'fcm_client_service.dart';

/// Where a tap on a Coolify push message leads inside the app. Built from the
/// event and the webhook payload Coolify puts into `data`; what the app has no
/// page for falls back to the web link of the message.
sealed class PushTarget {
  const PushTarget();

  static PushTarget? fromMessage(FcmMessage message) {
    final payload = message.payload;
    String? field(String key) {
      final value = payload[key];
      if (value == null) return null;
      final text = '$value'.trim();
      return text.isEmpty ? null : text;
    }

    final event = message.event ?? field('event');
    switch (event) {
      case 'deployment_success' || 'deployment_failed':
        final deployment = field('deployment_uuid');
        if (deployment != null) {
          return DeploymentTarget(
            deploymentUuid: deployment,
            applicationName: field('application_name'),
          );
        }
      case 'test':
        return const NotificationsTarget();
      case 'backup_success' || 'backup_failed':
        final database = field('database_uuid');
        final type = databaseEngine(field('database_type'));
        if (database != null && type != null) {
          return DatabaseTarget(
            databaseUuid: database,
            engine: type,
            name: field('database_name'),
          );
        }
    }

    // Events of applications carry its uuid, events of servers the server's.
    final application = field('application_uuid');
    if (application != null) {
      return ApplicationTarget(
        applicationUuid: application,
        name: field('application_name') ?? field('resource_name'),
      );
    }
    final server = field('server_uuid');
    if (server != null) {
      return ServerTarget(serverUuid: server, name: field('server_name'));
    }

    final url = message.url;
    if (url != null && FcmClientService.isOpenableUrl(url)) {
      return WebTarget(url);
    }
    return null;
  }

  /// `App\Models\StandalonePostgresql` → `postgresql`. Databases of services
  /// (`App\Models\ServiceDatabase`) have no page of their own: null.
  static String? databaseEngine(String? type) {
    if (type == null) return null;
    final name = type.split('\\').last.toLowerCase();
    if (!name.startsWith('standalone')) return null;
    final engine = name.substring('standalone'.length);
    return engine.isEmpty ? null : engine;
  }
}

class DeploymentTarget extends PushTarget {
  const DeploymentTarget({required this.deploymentUuid, this.applicationName});

  final String deploymentUuid;
  final String? applicationName;
}

class ApplicationTarget extends PushTarget {
  const ApplicationTarget({required this.applicationUuid, this.name});

  final String applicationUuid;
  final String? name;
}

class DatabaseTarget extends PushTarget {
  const DatabaseTarget({
    required this.databaseUuid,
    required this.engine,
    this.name,
  });

  final String databaseUuid;

  /// Lower case, as `/databases` reports it without `standalone-`.
  final String engine;
  final String? name;
}

class ServerTarget extends PushTarget {
  const ServerTarget({required this.serverUuid, this.name});

  final String serverUuid;
  final String? name;
}

/// The test message of the Firebase channel: back to where it was sent from.
class NotificationsTarget extends PushTarget {
  const NotificationsTarget();
}

class WebTarget extends PushTarget {
  const WebTarget(this.url);

  final String url;
}
