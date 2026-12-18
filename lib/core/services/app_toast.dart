import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';

enum AppToastType { info, success, error }

class AppToast {
  const AppToast._();

  static void info(
    BuildContext context,
    String message, {
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _show(
      context,
      type: AppToastType.info,
      message: message,
      title: title,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void success(
    BuildContext context,
    String message, {
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _show(
      context,
      type: AppToastType.success,
      message: message,
      title: title,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void error(
    BuildContext context,
    String message, {
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _show(
      context,
      type: AppToastType.error,
      message: message,
      title: title,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void _show(
    BuildContext context, {
    required AppToastType type,
    required String message,
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final t = CoolifyTokens.of(context);
    final sonner = ShadSonner.of(context);
    final color = switch (type) {
      AppToastType.info => CoolifyTokens.accentLight,
      AppToastType.success => t.success,
      AppToastType.error => t.error,
    };
    final icon = switch (type) {
      AppToastType.info => LucideIcons.info,
      AppToastType.success => LucideIcons.circleCheckBig,
      AppToastType.error => LucideIcons.circleAlert,
    };

    final id = UniqueKey();
    sonner.show(
      ShadToast(
        id: id,
        // With a button the toast stays a little longer, to reach it.
        duration: onAction == null ? null : const Duration(seconds: 8),
        action: onAction == null
            ? null
            : ShadButton.outline(
                size: ShadButtonSize.sm,
                onPressed: () {
                  sonner.hide(id);
                  onAction();
                },
                child: Text(actionLabel ?? 'Open'),
              ),
        // Coolify's toast: a compact card with a 3D status tile.
        title: Row(
          children: [
            CoolStatusTile(icon: icon, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title ?? message,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: t.fg,
                ),
              ),
            ),
          ],
        ),
        description: title == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 36),
                child: Text(
                  message,
                  style: TextStyle(fontSize: 13, color: t.fgFaint),
                ),
              ),
        backgroundColor: t.panel,
        radius: CoolifyTokens.radiusCard,
        border: Border.all(
          color: t.isDark ? const Color(0x0DFFFFFF) : t.cardBorder,
        ),
      ),
    );
  }
}
