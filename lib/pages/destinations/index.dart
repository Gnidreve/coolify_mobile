import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/record_list_page.dart';
import 'destination_dialog.dart';

/// The Docker networks that resources can be deployed to.
class DestinationsPage extends StatefulWidget {
  const DestinationsPage({super.key});

  @override
  State<DestinationsPage> createState() => _DestinationsPageState();
}

class _DestinationsPageState extends State<DestinationsPage> {
  List<Server> _servers = const [];

  Future<List<Destination>> _load(CoolifyApi api) async {
    final (servers, destinations) = await (
      api.servers.listServers(),
      api.destinations.listDestinations(),
    ).wait;
    _servers = servers ?? const [];
    return destinations ?? const [];
  }

  String _serverName(String? uuid) =>
      _servers.where((server) => server.uuid == uuid).firstOrNull?.name ?? '';

  @override
  Widget build(BuildContext context) => RecordListPage<Destination>(
    title: 'Destinations',
    summary: 'Docker networks your resources are deployed to',
    addLabel: 'New destination',
    icon: LucideIcons.route,
    emptyTitle: 'No destinations yet',
    emptyDescription:
        'Add a Docker network endpoint to choose where your resources are '
        'deployed.',
    errorTitle: 'Could not load the destinations',
    load: _load,
    row: (destination) => (
      title: destination.name ?? '',
      subtitle: [
        _serverName(destination.serverUuid),
        destination.network ?? '',
      ].where((part) => part.isNotEmpty).join(' · '),
      status: null,
    ),
    dialog: (destination) =>
        DestinationDialog(destination: destination, servers: _servers),
  );
}
