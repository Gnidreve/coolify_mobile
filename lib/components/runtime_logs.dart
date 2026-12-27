import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'token_permissions.dart';
import '../api/coolify_api.dart';
import '../design/coolify_tokens.dart';
import '../design/cool_log_view.dart';
import '../design/coolify_widgets.dart';
import 'coolify_scope.dart';
import 'live_log.dart';
import 'runtime_log_sheet.dart';

/// The runtime logs of an application, service or database, one per
/// container. Each opens in a sheet, which loads it.
class RuntimeLogsSection extends StatelessWidget {
  const RuntimeLogsSection({super.key, required this.owner, this.containers});

  final ResourceOwner owner;

  /// The containers with their status, empty where the API does not tell it.
  /// Null when there is only one container.
  final Map<String, String>? containers;

  Future<String?> _load(CoolifyApi api, String? container, String lines) async {
    final response = await switch (owner.kind) {
      // Without a name the API picks the first running container.
      OwnerKind.application => api.applications.getApplicationLogsByUuid(
        owner.uuid,
        lines: lines,
        showTimestamps: true,
        serviceName: container,
      ),
      OwnerKind.service => api.services.getServiceLogsByUuid(
        owner.uuid,
        container!,
        lines: lines,
        showTimestamps: true,
      ),
      OwnerKind.database => api.databases.getDatabaseLogsByUuid(
        owner.uuid,
        lines: lines,
        showTimestamps: true,
      ),
    };
    return response?.logs;
  }

  void _open(BuildContext context, String? container) {
    final scope = CoolifyScope.of(context);
    showLogSheet(
      context,
      (_) => RuntimeLogSheet(
        title: container ?? 'Logs',
        load: (lines) async => _load(await scope.client(), container, '$lines'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => NeedsPermissionArea(
    const [TokenPermission.readSensitive],
    title: 'Logs are locked',
    child: _logs(context),
  );

  Widget _logs(BuildContext context) {
    final containers = this.containers;
    final names = [...?containers?.keys]..sort();
    if (names.isEmpty && owner.kind == OwnerKind.service) {
      return const CoolCard(
        child: CoolEmptyState(
          icon: LucideIcons.squareTerminal,
          title: 'No containers',
          description: 'The compose file of this service has none.',
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (names.isEmpty) _logOf(context),
        for (final (i, name) in names.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _logOf(context, container: name, status: containers![name]!),
        ],
        if (containers != null && names.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: Text(
              'The services are not known, because Coolify has no readable '
              'compose file yet. This is the first running container.',
              style: TextStyle(
                fontSize: 13,
                color: CoolifyTokens.of(context).fgFaint,
              ),
            ),
          ),
      ],
    );
  }

  /// Only the header, as the log of a deployment on its page.
  Widget _logOf(BuildContext context, {String? container, String status = ''}) {
    void open() => _open(context, container);
    final title = container ?? 'Runtime logs';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: open,
      child: CoolLogView.collapsed(
        title: title,
        titleWidget: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (status.isNotEmpty) ...[
            const SizedBox(width: 8),
            CoolStatus.of(status),
          ],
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
