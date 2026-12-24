import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/services/preferences_service.dart';
import '../../design/coolify_widgets.dart';

/// How this app looks and which account it uses, opened from the cogwheel of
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
    return ListView(
      padding: const EdgeInsets.all(16),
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
    );
  }
}
