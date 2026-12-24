import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/services/app_toast.dart';
import '../../core/services/credentials_service.dart';
import '../../core/services/preferences_service.dart';
import '../../design/coolify_widgets.dart';

const _docsUrl = 'https://coolify.io/docs';
const _releasesUrl = 'https://github.com/coollabsio/coolify/releases';
const _feedbackUrl = 'https://github.com/gnidreve/coolify_mobile/issues';
const _sponsorUrl = 'https://coolify.io/sponsorships';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.onThemeModeChanged,
    required this.onLogout,
  });

  final ValueChanged<ThemeMode> onThemeModeChanged;
  final Future<void> Function() onLogout;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  ThemeMode get _themeMode => PreferencesService.instance.getThemeMode();

  Future<void> _open(String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) AppToast.error(context, 'Could not open $url');
  }

  Future<void> _openProfile() async =>
      _open('${await CredentialsService.instance.getBaseUrl()}/profile');

  Future<void> _logout() async {
    final confirmed = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: const Text('Log out?'),
        description: const Text(
          'The stored URL and API token are removed from this device.',
        ),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed == true) await widget.onLogout();
  }

  Widget _row(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool opensBrowser = true,
    bool isLast = false,
  }) {
    final muted = ShadTheme.of(context).colorScheme.mutedForeground;
    return CoolListRow(
      leading: Icon(icon, size: 18, color: muted),
      title: title,
      trailing: opensBrowser
          ? Icon(LucideIcons.externalLink, size: 14, color: muted)
          : null,
      showDivider: !isLast,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CoolPageTitle(
          title: 'Settings',
          summary: 'The app and your account.',
        ),
        const SizedBox(height: 20),
        CoolCard(
          title: 'Appearance',
          child: Row(
            children: [
              const Expanded(child: CoolFieldLabel('Theme')),
              CoolSegmented<ThemeMode>(
                label: 'Theme',
                value: _themeMode,
                options: const {
                  ThemeMode.system: 'System',
                  ThemeMode.light: 'Light',
                  ThemeMode.dark: 'Dark',
                },
                onChanged: (mode) {
                  widget.onThemeModeChanged(mode);
                  PreferencesService.instance.setThemeMode(mode);
                  setState(() {});
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CoolCard(
          title: 'Help',
          flush: true,
          child: Column(
            children: [
              _row(
                LucideIcons.sparkles,
                "What's New",
                () => _open(_releasesUrl),
              ),
              _row(
                LucideIcons.fileText,
                'Documentation',
                () => _open(_docsUrl),
              ),
              _row(LucideIcons.lifeBuoy, 'Feedback', () => _open(_feedbackUrl)),
              _row(
                LucideIcons.heart,
                'Sponsor us',
                () => _open(_sponsorUrl),
                isLast: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CoolCard(
          title: 'Account',
          flush: true,
          child: Column(
            children: [
              _row(LucideIcons.user, 'Profile', _openProfile),
              _row(
                LucideIcons.logOut,
                'Log out',
                _logout,
                opensBrowser: false,
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
