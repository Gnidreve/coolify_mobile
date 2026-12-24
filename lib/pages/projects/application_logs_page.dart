import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/coolify_scope.dart';
import '../../components/live_log.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import 'runtime_log_sheet.dart';

/// The runtime logs of an application, one per container. Each opens in a
/// sheet, which loads it.
class ApplicationLogsPage extends StatelessWidget {
  const ApplicationLogsPage({
    super.key,
    required this.applicationUuid,
    this.services,
  });

  final String applicationUuid;

  /// The services of a Docker Compose application; null for one that has a
  /// single container.
  final List<String>? services;

  /// Without a [service] the API picks the first running container.
  void _open(BuildContext context, {String? service}) {
    final scope = CoolifyScope.of(context);
    showLogSheet(
      context,
      (_) => RuntimeLogSheet(
        title: service ?? 'Logs',
        load: (lines) async {
          final api = await scope.client();
          final response = await api.applications.getApplicationLogsByUuid(
            applicationUuid,
            lines: '$lines',
            showTimestamps: true,
            serviceName: service,
          );
          return response?.logs;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final services = [...?this.services]..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (services.isEmpty)
          _logOf(context)
        else
          for (final service in services)
            Padding(
              padding: EdgeInsets.only(
                bottom: service == services.last ? 0 : 12,
              ),
              child: _logOf(context, service: service),
            ),
        if (this.services != null && services.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: Text(
              'The services are not known, because Coolify has no readable '
              'compose file yet. This is the first running container.',
              style: TextStyle(fontSize: 13, color: t.fgFaint),
            ),
          ),
      ],
    );
  }

  /// Only the header, as the log of a deployment on its page.
  Widget _logOf(BuildContext context, {String? service}) {
    void open() => _open(context, service: service);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: open,
      child: CoolLogView(
        title: service ?? 'Runtime logs',
        titleWidget: Text(
          service ?? 'Runtime logs',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        collapsed: true,
        actions: [
          ShadButton.ghost(
            size: ShadButtonSize.sm,
            onPressed: open,
            leading: const Icon(LucideIcons.maximize2, size: 14),
            child: const Text('Open'),
          ),
        ],
      ),
    );
  }
}
