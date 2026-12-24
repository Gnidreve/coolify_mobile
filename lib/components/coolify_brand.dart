import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../core/services/app_shell_service.dart';

/// Coolify's logo and name with the version of the connected server, the same
/// in the app bar and in the sidebar.
class CoolifyBrand extends StatelessWidget {
  const CoolifyBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Transparent SVG, so it sits on any background in light and dark mode.
        SvgPicture.asset(
          'lib/assets/coolify-logo.svg',
          width: 26,
          height: 26,
          semanticsLabel: 'Coolify logo',
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'Coolify',
                style: theme.textTheme.h4.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: ValueListenableBuilder<InstanceInfo>(
                  valueListenable:
                      AppShellService.instance.instanceInfoListenable,
                  builder: (context, info, _) {
                    final version = info.server?.version;
                    if (version == null) return const SizedBox.shrink();
                    return Text(
                      'v$version',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.small.copyWith(
                        color: theme.colorScheme.mutedForeground,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
