import 'package:flutter/material.dart';

import '../../design/coolify_widgets.dart';
import 'resource_create_selection.dart';

/// Read-only summary of what the create wizard picked, above the form.
class ResourcePlacementCard extends StatelessWidget {
  const ResourcePlacementCard({
    super.key,
    required this.placement,
    this.source = const [],
  });

  final ResourcePlacement placement;

  /// Further picked values, such as the GitHub App and repository.
  final List<(String, String)> source;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String, bool)>[
      ('Server', placement.serverName, false),
      ('Destination', placement.destinationName, false),
      ('Network', placement.network, true),
      for (final (label, value) in source) (label, value, false),
    ].where((row) => row.$2.isNotEmpty).toList();

    return CoolCard(
      title: 'Destination',
      description: 'Chosen in the previous steps. Fixed once created.',
      wellPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (final (i, row) in rows.indexed)
            CoolKeyValue(
              label: row.$1,
              value: row.$2,
              mono: row.$3,
              showDivider: i < rows.length - 1,
            ),
        ],
      ),
    );
  }
}
