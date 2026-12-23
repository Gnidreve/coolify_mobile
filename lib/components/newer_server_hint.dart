import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_shell_service.dart';
import '../core/services/preferences_service.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';

/// Says once per version that the server is newer than what the app knows.
class NewerServerHint extends StatefulWidget {
  const NewerServerHint({super.key});

  @override
  State<NewerServerHint> createState() => _NewerServerHintState();
}

class _NewerServerHintState extends State<NewerServerHint> {
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<InstanceInfo>(
    valueListenable: AppShellService.instance.instanceInfoListenable,
    builder: (context, info, _) {
      final server = info.server;
      if (server == null || !server.isNewerThanKnown) {
        return const SizedBox.shrink();
      }
      final version = '${server.version}';
      if (PreferencesService.instance.newerServerSeen() == version) {
        return const SizedBox.shrink();
      }
      final t = CoolifyTokens.of(context);
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: CoolBox(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(LucideIcons.info, size: 16, color: t.warning),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Your server runs Coolify $version. This app knows versions '
                  'up to ${CoolifyServer.newest}, so newer settings are '
                  'missing here.',
                  style: TextStyle(fontSize: 13, height: 1.45, color: t.fgDim),
                ),
              ),
              const SizedBox(width: 4),
              Semantics(
                label: 'Dismiss',
                button: true,
                child: InkResponse(
                  key: const Key('newer-server-dismiss'),
                  radius: 22,
                  onTap: () async {
                    await PreferencesService.instance.setNewerServerSeen(
                      version,
                    );
                    if (mounted) setState(() {});
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(LucideIcons.x, size: 16, color: t.fgFaint),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
