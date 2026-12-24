import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/browser_link_row.dart';
import '../../core/services/credentials_service.dart';
import '../../design/coolify_widgets.dart';

const _docsUrl = 'https://coolify.io/docs';
const _releasesUrl = 'https://github.com/coollabsio/coolify/releases';
const _sponsorUrl = 'https://coolify.io/sponsorships';

/// The settings of the instance. Those of the app are on `AppSettingsPage`.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const CoolPageTitle(title: 'Settings', summary: 'Your Coolify instance.'),
      const SizedBox(height: 20),
      CoolCard(
        title: 'Account',
        flush: true,
        child: BrowserLinkRow(
          icon: LucideIcons.user,
          title: 'Profile',
          url: () async =>
              '${await CredentialsService.instance.getBaseUrl()}/profile',
          isLast: true,
        ),
      ),
      const SizedBox(height: 16),
      CoolCard(
        title: 'Help',
        flush: true,
        child: Column(
          children: [
            BrowserLinkRow(
              icon: LucideIcons.sparkles,
              title: "What's New",
              url: () => _releasesUrl,
            ),
            BrowserLinkRow(
              icon: LucideIcons.fileText,
              title: 'Documentation',
              url: () => _docsUrl,
            ),
            BrowserLinkRow(
              icon: LucideIcons.heart,
              title: 'Sponsor us',
              url: () => _sponsorUrl,
              isLast: true,
            ),
          ],
        ),
      ),
    ],
  );
}
