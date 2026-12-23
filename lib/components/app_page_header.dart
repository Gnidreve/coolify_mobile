import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design/coolify_tokens.dart';
import 'coolify_brand.dart';

/// The bar on top of every page: whose app this is, not where in it you are.
/// Each page says that itself, with a title in its content.
class AppPageHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppPageHeader({super.key, this.actions, this.onSidebarPressed});

  final List<Widget>? actions;

  /// Overrides how the sidebar is opened (defaults to the scaffold's end drawer).
  final VoidCallback? onSidebarPressed;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);

    // Coolify's top bar: the canvas colour with only a faint chrome edge.
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      backgroundColor: t.canvas,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      shape: Border(bottom: BorderSide(color: t.chromeBorder, width: 1)),
      centerTitle: false,
      title: const CoolifyBrand(),
      actions: [
        ...?actions,
        // The sidebar opens from the right, so its toggle sits on the right.
        Builder(
          builder: (ctx) => IconButton(
            tooltip: 'Menu',
            icon: Icon(LucideIcons.panelRight, size: 20, color: t.fgDim),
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
