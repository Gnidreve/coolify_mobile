import 'package:flutter/services.dart';

/// Tests draw text as boxes; pictures of the app need its own fonts.
Future<void> loadRealFonts() async {
  Future<void> family(String name, List<String> assets) async {
    final loader = FontLoader(name);
    for (final asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await family('Geist Sans', [
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
      'lib/assets/fonts/Geist-$w.ttf',
  ]);
  const shad = 'packages/shadcn_ui';
  for (final name in ['Geist', 'GeistMono']) {
    await family('$shad/$name', [
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
        '$shad/fonts/$name-$w.otf',
    ]);
  }
  const lucide = 'packages/lucide_icons_flutter';
  await family('$lucide/Lucide', ['$lucide/assets/lucide.ttf']);
  for (final w in [100, 200, 300, 400, 500, 600]) {
    await family('$lucide/Lucide$w', [
      '$lucide/assets/build_font/LucideVariable-w$w.ttf',
    ]);
  }
  await family('Roboto', ['lib/assets/fonts/Geist-Regular.ttf']);
}
