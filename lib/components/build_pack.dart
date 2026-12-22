import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design/coolify_tokens.dart';

/// The build packs of a Git application, in Coolify's order. Railpack is its
/// default; Nixpacks still works but is deprecated.
const buildPacks = <(String, String)>[
  ('railpack', 'Railpack'),
  ('nixpacks', 'Nixpacks (deprecated)'),
  ('static', 'Static'),
  ('dockerfile', 'Dockerfile'),
  ('dockercompose', 'Docker Compose'),
];

const defaultBuildPack = 'railpack';

/// Picks a build pack and warns below it while Nixpacks is chosen, as the
/// forms of Coolify do.
class BuildPackSelect extends StatelessWidget {
  const BuildPackSelect({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  /// Also names packs that cannot be picked, such as `dockerimage`.
  static String labelOf(String value) =>
      buildPacks.where((pack) => pack.$1 == value).firstOrNull?.$2 ?? value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShadSelect<String>(
          initialValue: value.isEmpty ? null : value,
          // Required by ShadSelect whenever no value is selected.
          placeholder: const Text('Select…'),
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
          options: [
            for (final (value, label) in buildPacks)
              ShadOption(value: value, child: Text(label)),
          ],
          selectedOptionBuilder: (context, value) => Text(labelOf(value)),
        ),
        if (value == 'nixpacks') ...[
          const SizedBox(height: 12),
          const _NixpacksDeprecated(),
        ],
      ],
    );
  }
}

/// Coolify's callout, word for word.
class _NixpacksDeprecated extends StatelessWidget {
  const _NixpacksDeprecated();

  @override
  Widget build(BuildContext context) {
    final color = CoolifyTokens.of(context).warning;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: CoolifyTokens.radiusCard,
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.triangleAlert, size: 16, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nixpacks is deprecated',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Nixpacks is deprecated and is in maintenance mode '
                  'upstream. We recommend Railpack, the successor of '
                  'Nixpacks, for new and existing applications.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: color.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
