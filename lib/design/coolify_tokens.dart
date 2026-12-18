import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Coolify's design tokens, ported from the token sheet (P2) of `DESIGN.md`
/// in the Coolify repository. oklch values are converted to sRGB; translucent
/// ones keep their alpha so they take the colour of what is below them.
///
/// Components use these, never a hard-coded grey or purple, so light and
/// dark mode stay in step with the web UI.
@immutable
class CoolifyTokens {
  const CoolifyTokens._({
    required this.brightness,
    required this.canvas,
    required this.panel,
    required this.cardBg,
    required this.cardBorder,
    required this.cardShadow,
    required this.wellBg,
    required this.wellBorder,
    required this.wellShadow,
    required this.controlBg,
    required this.controlBorder,
    required this.menuBg,
    required this.menuBorder,
    required this.hover,
    required this.divider,
    required this.chromeBorder,
    required this.fg,
    required this.fgDim,
    required this.fgFaint,
    required this.success,
    required this.warning,
    required this.error,
    required this.depthColor,
    required this.neutralButtonBg,
    required this.neutralButtonBorder,
    required this.navTileBg,
    required this.navTileBorder,
    required this.navTileFg,
    required this.sidebar,
    required this.log,
  });

  final Brightness brightness;

  // Surfaces
  final Color canvas;
  final Color panel;
  final Color cardBg;
  final Color cardBorder;
  final List<BoxShadow> cardShadow;
  final Color wellBg;
  final Color wellBorder;
  final List<BoxShadow> wellShadow;
  final Color controlBg;
  final Color controlBorder;
  final Color menuBg;
  final Color menuBorder;
  final Color hover;
  final Color divider;
  final Color chromeBorder;

  // Text
  final Color fg;
  final Color fgDim;
  final Color fgFaint;

  // Status
  final Color success;
  final Color warning;
  final Color error;

  /// The 2px bottom edge of buttons and navigation tiles.
  final Color depthColor;
  final Color neutralButtonBg;
  final Color neutralButtonBorder;
  final Color navTileBg;
  final Color navTileBorder;
  final Color navTileFg;

  /// The navigation drawer: purple-black in dark mode, as Coolify's sidebar.
  final Color sidebar;

  /// Log and code viewports, a step darker than the card.
  final Color log;

  bool get isDark => brightness == Brightness.dark;

  // The accent is Coolify purple in both themes.
  static const accent = Color(0xFF6B16ED);
  static const accentTop = Color(0xFF7317FF);
  static const accentBottom = Color(0xFF5A12C7);
  static const accentEdge = Color(0xFF4A0FA3);
  static const accentLight = Color(0xFFA391FF);
  static const accentBorder = Color(0xFF8A4DFF);
  static const accentFg = Color(0xFFFFFFFF);

  static const fontSans = 'Geist Sans';
  static const fontMono = 'packages/shadcn_ui/GeistMono';

  // Radii (P3)
  static const radiusOption = BorderRadius.all(Radius.circular(6));
  static const radiusControl = BorderRadius.all(Radius.circular(8));
  static const radiusMenu = BorderRadius.all(Radius.circular(10));
  static const radiusCard = BorderRadius.all(Radius.circular(12));

  /// Touch targets are taller than the web's 32px; the look stays the same.
  static const controlHeight = 40.0;

  static const light = CoolifyTokens._(
    brightness: Brightness.light,
    canvas: Color(0xFFFAFAFA),
    panel: Color(0xFFFFFFFF),
    cardBg: Color(0x02000000),
    cardBorder: Color(0x17000000),
    cardShadow: [
      BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
    ],
    wellBg: Color(0xFFFFFFFF),
    wellBorder: Color(0x14000000),
    wellShadow: [
      BoxShadow(color: Color(0x0F000000), blurRadius: 2, offset: Offset(0, 1)),
    ],
    controlBg: Color(0xFFF2F2F2),
    controlBorder: Color(0x1A0A0A0A),
    menuBg: Color(0xFFF2F2F2),
    menuBorder: Color(0x1A0A0A0A),
    hover: Color(0xFFE5E5E5),
    divider: Color(0xFFE5E5E5),
    chromeBorder: Color(0x0F000000),
    fg: Color(0xFF0A0A0A),
    fgDim: Color(0xFF484848),
    fgFaint: Color(0xFF636363),
    success: Color(0xFF00712F),
    warning: Color(0xFF825B00),
    error: Color(0xFFC2191C),
    depthColor: Color(0x38000000),
    neutralButtonBg: Color(0xFFFFFFFF),
    neutralButtonBorder: Color(0x17000000),
    navTileBg: Color(0xFFFAFAFA),
    navTileBorder: Color(0x17000000),
    navTileFg: Color(0xFF484848),
    sidebar: Color(0xFFFAFAFA),
    log: Color(0xFFF2F2F2),
  );

  static const dark = CoolifyTokens._(
    brightness: Brightness.dark,
    canvas: Color(0xFF0A0A0A),
    panel: Color(0xFF121212),
    // A top-level card: the panel mixed 66% with black, its well the panel.
    cardBg: Color(0xFF0C0C0C),
    cardBorder: Color(0x14FFFFFF),
    cardShadow: [],
    wellBg: Color(0xFF121212),
    wellBorder: Color(0x12FFFFFF),
    wellShadow: [],
    controlBg: Color(0x08FFFFFF),
    controlBorder: Color(0x14FFFFFF),
    menuBg: Color(0xFF222222),
    menuBorder: Color(0xFF3D3D3D),
    hover: Color(0xFF2C2C2C),
    divider: Color(0x12FFFFFF),
    chromeBorder: Color(0x0AFFFFFF),
    fg: Color(0xFFF2F2F2),
    fgDim: Color(0xFFB4B4B4),
    fgFaint: Color(0xFF8F8F8F),
    success: Color(0xFF22C55E),
    warning: Color(0xFFFCD452),
    error: Color(0xFFF45248),
    depthColor: Color(0x14FFFFFF),
    neutralButtonBg: Color(0x0FFFFFFF),
    neutralButtonBorder: Color(0x14FFFFFF),
    navTileBg: Color(0x08FFFFFF),
    navTileBorder: Color(0x12FFFFFF),
    navTileFg: Color(0xFFA4A4A4),
    sidebar: Color(0xFF120E1A),
    log: Color(0xFF0D0D0D),
  );

  static CoolifyTokens of(BuildContext context) =>
      ShadTheme.of(context).brightness == Brightness.dark ? dark : light;

  /// Opaque version of a translucent token on a given background.
  static Color over(Color color, Color background) =>
      Color.alphaBlend(color, background);
}
