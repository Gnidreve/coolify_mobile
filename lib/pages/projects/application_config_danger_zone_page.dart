import 'package:flutter/material.dart';

import '../../api/coolify_api.dart';
import '../../components/resource_danger_zone.dart';

class ApplicationConfigDangerZonePage extends StatelessWidget {
  const ApplicationConfigDangerZonePage({
    super.key,
    required this.application,
    required this.onDeleted,
  });

  final ApplicationDetails application;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) => ResourceDangerZone(
    kind: 'application',
    name: application.name,
    delete: (api, options) async =>
        (await api.applications.deleteApplicationByUuid(
          application.uuid,
          deleteVolumes: options.volumes,
          deleteConnectedNetworks: options.networks,
          deleteConfigurations: options.configurations,
          dockerCleanup: options.dockerCleanup,
          deleteBackups: options.backups,
        ))?.message,
    onDeleted: onDeleted,
  );
}
