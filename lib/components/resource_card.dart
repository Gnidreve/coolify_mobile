import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design/coolify_tokens.dart';

class ResourceCard extends StatelessWidget {
  const ResourceCard({
    super.key,
    required this.title,
    this.subtitle = '',
    this.tertiary = '',
    this.onTap,
    this.trailing,
    this.statusColor,
    this.showChevron,
    this.leading,
  });

  final String title;
  final String subtitle;
  final String tertiary;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? statusColor;
  final bool? showChevron;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final shouldShowChevron = showChevron ?? (statusColor == null);

    // A tile of a collection: a card without a well, the panel colour.
    return Material(
      color: t.panel,
      shape: RoundedRectangleBorder(
        borderRadius: CoolifyTokens.radiusCard,
        side: BorderSide(color: t.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: t.hover.withValues(alpha: 0.5),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: t.fg,
                          ),
                        ),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.3,
                              color: t.fgFaint,
                            ),
                          ),
                        ],
                        if (tertiary.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            tertiary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.3,
                              color: t.fgFaint,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null || shouldShowChevron) ...[
                    const SizedBox(width: 12),
                    trailing ??
                        Icon(
                          LucideIcons.chevronRight,
                          size: 14,
                          color: t.fgFaint,
                        ),
                  ],
                ],
              ),
            ),
            if (statusColor != null)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ResourceCardAssetIcon extends StatelessWidget {
  const ResourceCardAssetIcon({
    super.key,
    required this.assetDirectory,
    required this.assetName,
    this.fallbackIcon = LucideIcons.imageOff,
  });

  final String assetDirectory;
  final String assetName;
  final IconData fallbackIcon;

  List<String> get _candidateAssetPaths {
    final normalized = assetName.trim().replaceAll(RegExp(r'\s+'), '_');
    final compactLower = normalized.toLowerCase();
    final compactUpper = normalized.toUpperCase();

    return {
      '$assetDirectory/$normalized.svg',
      '$assetDirectory/$compactLower.svg',
      '$assetDirectory/$compactUpper.svg',
    }.toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final candidates = _candidateAssetPaths;

    return SizedBox(
      width: 28,
      height: 28,
      child: FutureBuilder(
        future: _resolveExistingAsset(candidates),
        builder: (context, snapshot) {
          final resolvedAssetPath = snapshot.data;
          if (resolvedAssetPath != null) {
            return SvgPicture.asset(
              resolvedAssetPath,
              width: 28,
              height: 28,
              fit: BoxFit.contain,
            );
          }

          return DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.muted,
              borderRadius: theme.radius,
            ),
            child: Icon(
              fallbackIcon,
              size: 16,
              color: theme.colorScheme.mutedForeground,
            ),
          );
        },
      ),
    );
  }

  Future<String?> _resolveExistingAsset(List<String> candidates) async {
    for (final candidate in candidates) {
      try {
        await rootBundle.load(candidate);
        return candidate;
      } catch (_) {
        continue;
      }
    }
    return null;
  }
}
