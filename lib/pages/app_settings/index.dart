import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/browser_link_row.dart';
import '../../core/services/fcm_client_service.dart';
import '../../core/services/preferences_service.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import '../notifications/index.dart';
import '../notifications/notification_channel_ui.dart';
import 'fcm_device_section.dart';

const _feedbackUrl = 'https://github.com/gnidreve/coolify_mobile/issues';

/// How this app looks, whether this device gets messages, and the login, opened from the cogwheel of
/// the sidebar. The settings of the instance are on `SettingsPage`.
class AppSettingsPage extends StatefulWidget {
  const AppSettingsPage({
    super.key,
    required this.onThemeModeChanged,
    required this.onLogout,
  });

  final ValueChanged<ThemeMode> onThemeModeChanged;
  final Future<void> Function() onLogout;

  @override
  State<AppSettingsPage> createState() => _AppSettingsPageState();
}

class _AppSettingsPageState extends State<AppSettingsPage> {
  ThemeMode get _themeMode => PreferencesService.instance.getThemeMode();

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

  @override
  Widget build(BuildContext context) {
    // Not a lazy list: the Firebase form must not lose its state.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CoolPageTitle(
            title: 'App settings',
            summary: 'This app on your phone.',
          ),
          const SizedBox(height: 20),
          CoolCard(
            title: 'Appearance',
            actions: [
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
          const SizedBox(height: 28),
          const CoolPageTitle.section(
            title: 'Notifications',
            summary:
                'Receive Coolify\'s messages on this device. The token goes into '
                'the Firebase channel of Coolify.',
          ),
          const SizedBox(height: 16),
          FcmDeviceSection(service: FcmClientService.instance),
          const SizedBox(height: 12),
          CoolCard(
            flush: true,
            child: CoolListRow(
              leading: CoolNavTile(icon: NotificationChannel.fcm.icon),
              title: 'Firebase channel',
              subtitle: 'What Coolify sends, and to which token.',
              trailing: Icon(
                LucideIcons.chevronRight,
                size: 16,
                color: CoolifyTokens.of(context).fgFaint,
              ),
              showDivider: false,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const NotificationChannelPage(
                    channel: NotificationChannel.fcm,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          CoolCard(
            title: 'Help',
            flush: true,
            child: BrowserLinkRow(
              icon: LucideIcons.lifeBuoy,
              title: 'Feedback',
              subtitle: 'Problems and ideas for this app.',
              url: () => _feedbackUrl,
              isLast: true,
            ),
          ),
          const SizedBox(height: 16),
          CoolCard(
            title: 'Account',
            flush: true,
            child: CoolListRow(
              leading: Icon(
                LucideIcons.logOut,
                size: 18,
                color: ShadTheme.of(context).colorScheme.mutedForeground,
              ),
              title: 'Log out',
              showDivider: false,
              onTap: _logout,
            ),
          ),
        ],
      ),
    );
  }
}
