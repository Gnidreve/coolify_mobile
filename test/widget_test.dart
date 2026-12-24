import 'package:coolify_mobile/design/coolify_tokens.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('both themes use Coolify purple as the accent, not yellow', () {
    for (final theme in [buildLightTheme(), buildDarkTheme()]) {
      expect(theme.colorScheme.primary, const Color(0xFF6B16ED));
      expect(theme.colorScheme.ring, const Color(0xFF6B16ED));
    }
  });

  test('surfaces follow the token sheet of DESIGN.md', () {
    // dark: #0a0a0a canvas, #121212 panel; light: oklch(98.5% 0 0)
    expect(buildDarkTheme().colorScheme.background, const Color(0xFF0A0A0A));
    expect(buildDarkTheme().colorScheme.card, const Color(0xFF121212));
    expect(buildLightTheme().colorScheme.background, const Color(0xFFFAFAFA));
    expect(CoolifyTokens.dark.sidebar, const Color(0xFF120E1A));
  });

  test('warning yellow is a status colour only', () {
    expect(CoolifyTokens.dark.warning, const Color(0xFFFCD452));
    expect(
      buildDarkTheme().colorScheme.primary,
      isNot(CoolifyTokens.dark.warning),
    );
  });
}
