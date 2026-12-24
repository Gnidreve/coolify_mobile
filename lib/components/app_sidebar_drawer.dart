import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/app_shell_service.dart';
import '../pages/notifications/index.dart';
import '../pages/notifications/notification_channel_ui.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';
import 'coolify_brand.dart';
import 'unsaved_changes.dart';

/// The navigation drawer. An item with children (Notifications) slides the
/// first level out to the left and a second level in from the right.
class AppSidebarDrawer extends StatefulWidget {
  const AppSidebarDrawer({super.key, this.initialSection});

  /// Opens the drawer on this item's second level.
  final AppSidebarItem? initialSection;

  @override
  State<AppSidebarDrawer> createState() => _AppSidebarDrawerState();
}

class _AppSidebarDrawerState extends State<AppSidebarDrawer> {
  late AppSidebarItem? _section = widget.initialSection;

  /// Kept while the second level slides out, so it does not vanish mid-slide.
  late AppSidebarItem _lastSection =
      widget.initialSection ?? AppSidebarItem.notifications;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    final tokens = CoolifyTokens.of(context);
    return Drawer(
      width: 252,
      backgroundColor: tokens.sidebar,
      shape: Border(
        left: BorderSide(
          color: tokens.isDark
              ? CoolifyTokens.accentLight.withValues(alpha: 0.10)
              : tokens.chromeBorder,
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              // With the room around its icon, the button ends 16 before the
              // edge, like the brand.
              padding: const EdgeInsets.fromLTRB(16, 4, 1, 0),
              child: Row(
                children: [
                  const Expanded(child: CoolifyBrand()),
                  IconButton(
                    tooltip: AppSidebarItem.appSettings.label,
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 50,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: () =>
                        _navigate(context, AppSidebarItem.appSettings),
                    icon: Icon(
                      AppSidebarItem.appSettings.icon,
                      size: 18,
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ClipRect(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: _section == null ? 0 : 1),
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  builder: (context, t, _) => Stack(
                    children: [
                      // First level: leaves to the left.
                      FractionalTranslation(
                        translation: Offset(-t, 0),
                        child: IgnorePointer(
                          ignoring: t > 0.5,
                          child: _buildFirstLevel(),
                        ),
                      ),
                      // Second level: arrives from the right.
                      if (t > 0)
                        FractionalTranslation(
                          translation: Offset(1 - t, 0),
                          child: IgnorePointer(
                            ignoring: t < 0.5,
                            child: _buildSecondLevel(theme),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFirstLevel() {
    return ValueListenableBuilder<AppSidebarItem>(
      valueListenable: AppShellService.instance.activeItemListenable,
      builder: (context, active, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
          children: [
            for (final group in AppSidebarGroup.values) ...[
              if (group.label case final label?) _GroupLabel(label),
              for (final item in AppSidebarItem.values.where(
                (item) => item.group == group && item.parent == null,
              ))
                _SidebarTile(
                  item: item,
                  isActive: item == active || item == active.parent,
                  onTap: () => item.hasChildren
                      ? setState(() {
                          _section = item;
                          _lastSection = item;
                        })
                      : _navigate(context, item),
                ),
              const SizedBox(height: 6),
            ],
          ],
        );
      },
    );
  }

  Widget _buildSecondLevel(ShadThemeData theme) {
    final section = _section ?? _lastSection;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Text(
                  section.label,
                  style: theme.textTheme.p.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                  ),
                ),
              ),
              if (section == AppSidebarItem.notifications)
                for (final channel in NotificationChannel.values)
                  _MenuRow(
                    icon: channel.icon,
                    label: channel.label,
                    onTap: () => _openChannel(context, channel),
                  )
              else
                for (final item in AppSidebarItem.values)
                  if (item.parent == section)
                    _SidebarTile(
                      item: item,
                      isActive: item == AppShellService.instance.activeItem,
                      onTap: () => _navigate(context, item),
                    ),
            ],
          ),
        ),
        // Within reach of the thumb.
        Divider(height: 1, color: CoolifyTokens.of(context).divider),
        Padding(
          padding: const EdgeInsets.all(12),
          child: _MenuRow(
            icon: LucideIcons.chevronLeft,
            label: 'Back',
            onTap: () => setState(() => _section = null),
          ),
        ),
      ],
    );
  }

  Future<void> _navigate(BuildContext context, AppSidebarItem item) async {
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    Navigator.of(context).pop();
    if (!await UnsavedChanges.confirmLeave(rootNavigator.context)) return;

    SchedulerBinding.instance.addPostFrameCallback((_) {
      AppShellService.instance.setActiveItem(item);
      rootNavigator.popUntil((route) => route.isFirst);
    });
  }

  /// Closes the drawer and opens the channel's own page above the home page.
  Future<void> _openChannel(
    BuildContext context,
    NotificationChannel channel,
  ) async {
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    Navigator.of(context).pop();
    if (!await UnsavedChanges.confirmLeave(rootNavigator.context)) return;

    SchedulerBinding.instance.addPostFrameCallback((_) {
      AppShellService.instance.setActiveItem(AppSidebarItem.notifications);
      rootNavigator.popUntil((route) => route.isFirst);
      rootNavigator.push(
        MaterialPageRoute(
          builder: (_) => NotificationChannelPage(channel: channel),
        ),
      );
    });
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 4),
      child: Text(
        t.isDark ? label.toUpperCase() : label,
        style: TextStyle(
          fontSize: t.isDark ? 10.5 : 11,
          letterSpacing: t.isDark ? 0.6 : 0,
          fontWeight: FontWeight.w500,
          color: t.fgFaint,
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  final AppSidebarItem item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return _MenuRow(
      icon: item.icon,
      label: item.label,
      onTap: onTap,
      active: isActive,
      trailing: item.hasChildren
          ? Icon(
              LucideIcons.chevronRight,
              size: 14,
              color: theme.colorScheme.mutedForeground,
            )
          : null,
    );
  }
}

/// A navigation row: the icon sits in a tile with a bottom edge, the row
/// itself never fills (Coolify's sidebar). The current row's tile is purple.
class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final foreground = active ? t.fg : t.fgDim;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: CoolifyTokens.radiusControl,
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: t.hover.withValues(alpha: 0.4),
        child: Container(
          // The rows of Coolify's sidebar on a phone.
          height: 38,
          padding: const EdgeInsets.only(left: 4, right: 10),
          child: Row(
            children: [
              CoolNavTile(icon: icon, active: active),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: foreground,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
