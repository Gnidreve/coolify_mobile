import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../core/services/app_shell_service.dart';
import '../design/coolify_tokens.dart';
import 'coolify_brand.dart';
import 'unsaved_changes.dart';

/// The bar on top of every page: whose app this is, not where in it you are.
/// Each page says that itself, with a title in its content.
class AppPageHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppPageHeader({super.key, this.actions, this.onSidebarPressed});

  final List<Widget>? actions;

  /// Overrides how the sidebar is opened (defaults to the scaffold's end drawer).
  final VoidCallback? onSidebarPressed;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  /// The same way there as from the sidebar.
  Future<void> _openDashboard(BuildContext context) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    if (!await UnsavedChanges.confirmLeave(context)) return;
    AppShellService.instance.setActiveItem(AppSidebarItem.dashboard);
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    // Android has a back button of its own. An iPhone has only the swipe, and
    // that is off where leaving may have to ask, see [UnsavedChanges].
    final hasBack =
        Theme.of(context).platform == TargetPlatform.iOS &&
        ModalRoute.of(context)?.isFirst == false;

    // Coolify's top bar: the canvas colour with only a faint chrome edge.
    return AppBar(
      automaticallyImplyLeading: false,
      leading: hasBack
          ? IconButton(
              tooltip: 'Back',
              icon: Icon(LucideIcons.chevronLeft, size: 22, color: t.fgDim),
              onPressed: () => Navigator.of(context).maybePop(),
            )
          : null,
      titleSpacing: hasBack ? 0 : 16,
      backgroundColor: t.canvas,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      shape: Border(bottom: BorderSide(color: t.chromeBorder, width: 1)),
      centerTitle: false,
      title: Semantics(
        button: true,
        label: 'Go to the dashboard',
        child: GestureDetector(
          key: const Key('brand-home'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _openDashboard(context),
          child: const SizedBox(height: kToolbarHeight, child: CoolifyBrand()),
        ),
      ),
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
