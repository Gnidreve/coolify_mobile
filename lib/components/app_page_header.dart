import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_breadcrumbs.dart';

class AppPageHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppPageHeader({
    super.key,
    required this.crumbs,
    this.actions,
    this.onSidebarPressed,
  });

  final List<String> crumbs;
  final List<Widget>? actions;
  /// Overrides how the sidebar is opened (defaults to the scaffold's end drawer).
  final VoidCallback? onSidebarPressed;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      shape: Border(
        bottom: BorderSide(
          color: theme.colorScheme.border,
          width: 1,
        ),
      ),
      title: Align(
        alignment: Alignment.centerLeft,
        child: AppBreadcrumbs(crumbs: crumbs),
      ),
      actions: [
        ...?actions,
        // The sidebar opens from the right, so its toggle sits on the right.
        Builder(
          builder: (ctx) => IconButton(
            tooltip: 'Menu',
            icon: const Icon(LucideIcons.panelRight),
            onPressed: () {
              if (onSidebarPressed != null) {
                onSidebarPressed!();
                return;
              }

              final scaffold = Scaffold.maybeOf(ctx);
              if (scaffold != null && scaffold.hasEndDrawer) {
                scaffold.openEndDrawer();
              }
            },
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
