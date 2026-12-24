import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/services/app_toast.dart';
import '../../core/services/credentials_service.dart';
import '../../design/coolify_widgets.dart';

const _docsUrl = 'https://coolify.io/docs';
const _releasesUrl = 'https://github.com/coollabsio/coolify/releases';
const _feedbackUrl = 'https://github.com/gnidreve/coolify_mobile/issues';
const _sponsorUrl = 'https://coolify.io/sponsorships';

/// The settings of the instance. Those of the app are on `AppSettingsPage`.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _open(BuildContext context, String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) AppToast.error(context, 'Could not open $url');
  }

  Future<void> _openProfile(BuildContext context) async {
    final baseUrl = await CredentialsService.instance.getBaseUrl();
    if (context.mounted) await _open(context, '$baseUrl/profile');
  }

  @override
  Widget build(BuildContext context) {
    final muted = ShadTheme.of(context).colorScheme.mutedForeground;
    Widget link(
      IconData icon,
      String title,
      VoidCallback onTap, {
      bool isLast = false,
    }) => CoolListRow(
      leading: Icon(icon, size: 18, color: muted),
      title: title,
      trailing: Icon(LucideIcons.externalLink, size: 14, color: muted),
      showDivider: !isLast,
      onTap: onTap,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CoolPageTitle(
          title: 'Settings',
          summary: 'Your Coolify instance.',
        ),
        const SizedBox(height: 20),
        CoolCard(
          title: 'Account',
          flush: true,
          child: link(
            LucideIcons.user,
            'Profile',
            () => _openProfile(context),
            isLast: true,
          ),
        ),
        const SizedBox(height: 16),
        CoolCard(
          title: 'Help',
          flush: true,
          child: Column(
            children: [
              link(
                LucideIcons.sparkles,
                "What's New",
                () => _open(context, _releasesUrl),
              ),
              link(
                LucideIcons.fileText,
                'Documentation',
                () => _open(context, _docsUrl),
              ),
              link(
                LucideIcons.lifeBuoy,
                'Feedback',
                () => _open(context, _feedbackUrl),
              ),
              link(
                LucideIcons.heart,
                'Sponsor us',
                () => _open(context, _sponsorUrl),
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
