import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'design/coolify_tokens.dart';

/// The shadcn theme built from Coolify's tokens (`lib/design/`), so every
/// shadcn component already looks like the Coolify web UI: neutral surfaces,
/// purple accent, 8px controls, buttons with a 2px bottom edge.
ShadThemeData buildLightTheme() => _build(CoolifyTokens.light);

ShadThemeData buildDarkTheme() => _build(CoolifyTokens.dark);

ShadThemeData _build(CoolifyTokens t) {
  // shadcn needs opaque colours where Coolify layers translucent ones.
  final border = CoolifyTokens.over(t.cardBorder, t.canvas);
  final controlBorder = CoolifyTokens.over(t.controlBorder, t.canvas);
  final control = CoolifyTokens.over(t.controlBg, t.panel);
  final neutralButton = CoolifyTokens.over(t.neutralButtonBg, t.panel);

  final colorScheme = ShadColorScheme(
    background: t.canvas,
    foreground: t.fg,
    card: t.panel,
    cardForeground: t.fg,
    popover: t.menuBg,
    popoverForeground: t.fg,
    primary: CoolifyTokens.accent,
    primaryForeground: CoolifyTokens.accentFg,
    secondary: control,
    secondaryForeground: t.fg,
    muted: control,
    mutedForeground: t.fgFaint,
    accent: t.hover,
    accentForeground: t.fg,
    destructive: t.error,
    destructiveForeground: CoolifyTokens.accentFg,
    border: border,
    input: controlBorder,
    ring: CoolifyTokens.accent,
    selection: CoolifyTokens.accent.withValues(alpha: 0.35),
  );

  ShadDecoration control8(Color fill) => ShadDecoration(
    color: fill,
    border: ShadBorder.all(
      color: controlBorder,
      radius: CoolifyTokens.radiusControl,
      width: 1,
    ),
    focusedBorder: ShadBorder.all(
      color: CoolifyTokens.accent,
      radius: CoolifyTokens.radiusControl,
      width: 1,
    ),
    errorBorder: ShadBorder.all(
      color: t.error,
      radius: CoolifyTokens.radiusControl,
      width: 1,
    ),
  );

  List<BoxShadow> edge(Color color) => [
    BoxShadow(color: color, offset: const Offset(0, 2)),
  ];

  const sizes = ShadButtonSizesTheme(
    regular: ShadButtonSizeTheme(
      height: CoolifyTokens.controlHeight,
      padding: EdgeInsets.symmetric(horizontal: 14),
    ),
    sm: ShadButtonSizeTheme(
      height: 32,
      padding: EdgeInsets.symmetric(horizontal: 10),
    ),
    lg: ShadButtonSizeTheme(
      height: 44,
      padding: EdgeInsets.symmetric(horizontal: 18),
    ),
    icon: ShadButtonSizeTheme(
      height: CoolifyTokens.controlHeight,
      width: CoolifyTokens.controlHeight,
      padding: EdgeInsets.zero,
    ),
  );

  ShadDecoration buttonBorder(Color color) => ShadDecoration(
    border: ShadBorder.all(
      color: color,
      radius: CoolifyTokens.radiusControl,
      width: 1,
    ),
  );

  final text = ShadTextTheme(family: CoolifyTokens.fontSans);

  return ShadThemeData(
    brightness: t.brightness,
    colorScheme: colorScheme,
    radius: CoolifyTokens.radiusControl,
    textTheme: text.copyWith(
      // 24px page titles, 13px muted meta: Coolify's text scale (P3).
      h1Large: text.h1Large.copyWith(fontSize: 26, fontWeight: FontWeight.w600),
      h1: text.h1.copyWith(fontSize: 24, fontWeight: FontWeight.w600),
      h2: text.h2.copyWith(fontSize: 20, fontWeight: FontWeight.w600),
      h3: text.h3.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
      h4: text.h4.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
      muted: text.muted.copyWith(fontSize: 13, color: t.fgFaint),
      small: text.small.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: t.fgDim,
      ),
    ),
    buttonSizesTheme: sizes,
    primaryButtonTheme: ShadButtonTheme(
      foregroundColor: CoolifyTokens.accentFg,
      hoverForegroundColor: CoolifyTokens.accentFg,
      pressedForegroundColor: CoolifyTokens.accentFg,
      backgroundColor: CoolifyTokens.accent,
      hoverBackgroundColor: CoolifyTokens.accentTop,
      pressedBackgroundColor: CoolifyTokens.accentBottom,
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [CoolifyTokens.accentTop, CoolifyTokens.accentBottom],
      ),
      shadows: edge(CoolifyTokens.accentEdge),
      decoration: buttonBorder(CoolifyTokens.accentBottom),
    ),
    // Coolify has one primary per area; every other button is neutral.
    outlineButtonTheme: ShadButtonTheme(
      foregroundColor: t.fg,
      hoverForegroundColor: t.fg,
      backgroundColor: neutralButton,
      hoverBackgroundColor: CoolifyTokens.over(t.hover, neutralButton),
      pressedBackgroundColor: CoolifyTokens.over(t.hover, neutralButton),
      shadows: edge(t.depthColor),
      decoration: buttonBorder(
        CoolifyTokens.over(t.neutralButtonBorder, t.panel),
      ),
    ),
    secondaryButtonTheme: ShadButtonTheme(
      foregroundColor: t.fg,
      backgroundColor: neutralButton,
      hoverBackgroundColor: CoolifyTokens.over(t.hover, neutralButton),
      shadows: edge(t.depthColor),
      decoration: buttonBorder(
        CoolifyTokens.over(t.neutralButtonBorder, t.panel),
      ),
    ),
    destructiveButtonTheme: ShadButtonTheme(
      foregroundColor: t.error,
      hoverForegroundColor: t.error,
      backgroundColor: neutralButton,
      hoverBackgroundColor: CoolifyTokens.over(
        t.error.withValues(alpha: 0.10),
        neutralButton,
      ),
      shadows: edge(t.depthColor),
      decoration: buttonBorder(t.error.withValues(alpha: 0.45)),
    ),
    ghostButtonTheme: ShadButtonTheme(
      foregroundColor: t.fgDim,
      hoverForegroundColor: t.fg,
      hoverBackgroundColor: t.hover,
    ),
    linkButtonTheme: const ShadButtonTheme(
      foregroundColor: CoolifyTokens.accentLight,
    ),
    cardTheme: ShadCardTheme(
      backgroundColor: t.panel,
      radius: CoolifyTokens.radiusCard,
      border: Border.all(color: border),
      shadows: t.cardShadow,
    ),
    inputTheme: ShadInputTheme(
      decoration: control8(control),
      placeholderStyle: TextStyle(color: t.fgFaint, fontSize: 14),
      style: TextStyle(color: t.fg, fontSize: 14),
    ),
    textareaTheme: ShadTextareaTheme(decoration: control8(control)),
    selectTheme: ShadSelectTheme(decoration: control8(control)),
    optionTheme: const ShadOptionTheme(
      orderPolicy: ReverseWidgetOrderPolicy(),
      radius: CoolifyTokens.radiusOption,
    ),
    popoverTheme: ShadPopoverTheme(
      decoration: ShadDecoration(
        color: t.menuBg,
        border: ShadBorder.all(
          color: t.menuBorder,
          radius: CoolifyTokens.radiusMenu,
          width: 1,
        ),
      ),
    ),
    switchTheme: ShadSwitchTheme(
      checkedTrackColor: CoolifyTokens.accent,
      uncheckedTrackColor: CoolifyTokens.over(t.hover, t.panel),
      thumbColor: Colors.white,
    ),
    checkboxTheme: const ShadCheckboxTheme(color: CoolifyTokens.accent),
    separatorTheme: ShadSeparatorTheme(color: t.divider),
    // A segmented control: the tabs sit in a well, the active one is raised.
    tabsTheme: ShadTabsTheme(
      padding: const EdgeInsets.all(3),
      decoration: ShadDecoration(
        color: t.wellBg,
        border: ShadBorder.all(
          color: t.wellBorder,
          radius: CoolifyTokens.radiusControl,
        ),
      ),
      // Four tabs must fit a 360px phone.
      tabPadding: const EdgeInsets.symmetric(horizontal: 6),
      tabBackgroundColor: Colors.transparent,
      tabHoverBackgroundColor: Colors.transparent,
      tabPressedBackgroundColor: Colors.transparent,
      tabSelectedBackgroundColor: t.navTileBg,
      tabSelectedHoverBackgroundColor: t.navTileBg,
      tabForegroundColor: t.fgFaint,
      tabHoverForegroundColor: t.fg,
      tabSelectedForegroundColor: t.fg,
      tabShadows: const [],
      tabSelectedShadows: edge(t.depthColor),
      tabDecoration: ShadDecoration(
        border: ShadBorder.all(
          color: Colors.transparent,
          radius: const BorderRadius.all(Radius.circular(6)),
        ),
      ),
      tabSelectedDecoration: ShadDecoration(
        border: ShadBorder.all(
          color: t.navTileBorder,
          radius: const BorderRadius.all(Radius.circular(6)),
        ),
      ),
      tabTextStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
    ),
  );
}
