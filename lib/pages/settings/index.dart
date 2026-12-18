import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/services/preferences_service.dart';
import '../../design/coolify_widgets.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.onThemeModeChanged});

  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  ThemeMode get _themeMode => PreferencesService.instance.getThemeMode();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CoolPageTitle(title: 'Settings', summary: 'How the app looks.'),
        const SizedBox(height: 20),
        CoolCard(
          title: 'Appearance',
          child: _LabeledSelect<ThemeMode>(
            label: 'Theme',
            value: _themeMode,
            options: const [
              ShadOption(value: ThemeMode.system, child: Text('System')),
              ShadOption(value: ThemeMode.light, child: Text('Light')),
              ShadOption(value: ThemeMode.dark, child: Text('Dark')),
            ],
            onChanged: (mode) {
              if (mode == null) return;
              widget.onThemeModeChanged(mode);
              PreferencesService.instance.setThemeMode(mode);
              setState(() {});
            },
            selectedOptionBuilder: (context, value) => Text(switch (value) {
              ThemeMode.light => 'Light',
              ThemeMode.dark => 'Dark',
              ThemeMode.system => 'System',
            }),
          ),
        ),
      ],
    );
  }
}

class _LabeledSelect<T> extends StatelessWidget {
  const _LabeledSelect({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    required this.selectedOptionBuilder,
  });

  final String label;
  final T value;
  final List<ShadOption<T>> options;
  final ValueChanged<T?> onChanged;
  final Widget Function(BuildContext, T) selectedOptionBuilder;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ShadSelect<T>(
            initialValue: value,
            onChanged: onChanged,
            options: options,
            selectedOptionBuilder: selectedOptionBuilder,
          ),
        ),
      ],
    );
  }
}
