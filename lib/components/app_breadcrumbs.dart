import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Renders a breadcrumb trail for AppBar titles.
/// [crumbs] is ordered from root to current page.
/// The last entry is the active page (foreground, semibold).
/// Preceding entries are muted and tappable — tapping pops back to that level.
class AppBreadcrumbs extends StatelessWidget {
  const AppBreadcrumbs({super.key, required this.crumbs});

  final List<String> crumbs;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    // On a phone four levels do not fit; the first ones fold into "…",
    // which goes back to the deepest hidden level.
    final shown = <(String, int)>[
      if (crumbs.length > 3) ...[
        ('…', crumbs.length - 3),
        (crumbs[crumbs.length - 2], crumbs.length - 2),
        (crumbs.last, crumbs.length - 1),
      ] else
        for (final (i, crumb) in crumbs.indexed) (crumb, i),
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (position, (label, i)) in shown.indexed) ...[
          if (position > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Icon(
                LucideIcons.chevronRight,
                size: 12,
                color: theme.colorScheme.mutedForeground,
              ),
            ),
          Flexible(
            // The current page gets the room first.
            flex: i == crumbs.length - 1 ? 3 : 2,
            child: i == crumbs.length - 1
                ? Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.p.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.foreground,
                    ),
                  )
                : GestureDetector(
                    onTap: () {
                      final stepsBack = crumbs.length - 1 - i;
                      for (int s = 0; s < stepsBack; s++) {
                        Navigator.of(context).pop();
                      }
                    },
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.p.copyWith(
                        fontSize: 14,
                        color: theme.colorScheme.mutedForeground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}
