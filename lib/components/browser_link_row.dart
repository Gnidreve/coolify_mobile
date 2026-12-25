import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/services/app_toast.dart';
import '../design/coolify_widgets.dart';

/// Opens [url] outside the app, and says so when that did not work.
Future<void> openInBrowser(BuildContext context, String url) async {
  final ok = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (!ok && context.mounted) AppToast.error(context, 'Could not open $url');
}

/// A row of a list that opens a page in the browser.
class BrowserLinkRow extends StatelessWidget {
  const BrowserLinkRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.url,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final FutureOr<String> Function() url;
  final bool isLast;

  Future<void> _open(BuildContext context) async {
    final url = await this.url();
    if (context.mounted) await openInBrowser(context, url);
  }

  @override
  Widget build(BuildContext context) {
    final muted = ShadTheme.of(context).colorScheme.mutedForeground;
    return CoolListRow(
      leading: Icon(icon, size: 18, color: muted),
      title: title,
      subtitle: subtitle,
      trailing: Icon(LucideIcons.externalLink, size: 14, color: muted),
      showDivider: !isLast,
      onTap: () => _open(context),
    );
  }
}
