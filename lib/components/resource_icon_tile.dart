import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../core/services/favicon_service.dart';
import '../design/coolify_tokens.dart';

/// Rounded square that holds a resource icon: an SVG asset, a Lucide
/// placeholder or a favicon fetched from the application's domain, with the
/// asset as fallback while loading or when the site has none.
class ResourceIconTile extends StatelessWidget {
  const ResourceIconTile({
    super.key,
    this.asset,
    this.icon = LucideIcons.box,
    this.fqdn = '',
    this.tintAsset = false,
    this.logo,
    this.faviconService,
    this.size = 36,
  });

  final String? asset;
  final IconData icon;

  /// When set, the favicon of this domain replaces the fallback icon.
  final String fqdn;

  /// Draws the asset in the theme's foreground colour (monochrome logos).
  final bool tintAsset;
  final FaviconService? faviconService;

  /// An already started lookup of a remote logo (e.g. a service template),
  /// used instead of the favicon of [fqdn].
  final Future<Favicon?>? logo;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final t = CoolifyTokens.of(context);
    final fallback = _fallback(theme);

    Widget content = fallback;
    if (logo != null || fqdn.trim().isNotEmpty) {
      content = FutureBuilder<Favicon?>(
        future: logo ?? (faviconService ?? FaviconService.instance).fetch(fqdn),
        builder: (context, snapshot) {
          final favicon = snapshot.data;
          if (favicon == null) return fallback;
          return favicon.isSvg
              ? SvgPicture.memory(
                  favicon.bytes,
                  fit: BoxFit.contain,
                  placeholderBuilder: (_) => fallback,
                )
              : Image.memory(
                  favicon.bytes,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => fallback,
                );
        },
      );
    }

    return Container(
      width: size,
      height: size,
      // The same raised tile as the sidebar icons.
      decoration: BoxDecoration(
        color: t.navTileBg,
        border: Border.all(color: t.navTileBorder),
        borderRadius: CoolifyTokens.radiusControl,
        boxShadow: [BoxShadow(color: t.depthColor, offset: const Offset(0, 2))],
      ),
      padding: EdgeInsets.all(size * 0.19),
      child: content,
    );
  }

  Widget _fallback(ShadThemeData theme) {
    final path = asset;
    if (path != null) {
      return SvgPicture.asset(
        path,
        fit: BoxFit.contain,
        colorFilter: tintAsset
            ? ColorFilter.mode(theme.colorScheme.foreground, BlendMode.srcIn)
            : null,
      );
    }
    return Icon(icon, size: 24, color: theme.colorScheme.foreground);
  }
}
