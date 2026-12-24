// Films the real app for the README, against a made-up Coolify:
//   flutter test tool/promo/record.dart
// Clips and stills land in build/promo/. Needs ffmpeg.
//
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:coolify_mobile/api/coolify_api.dart';
import 'package:coolify_mobile/core/services/app_shell_service.dart';
import 'package:coolify_mobile/core/services/preferences_service.dart';
import 'package:coolify_mobile/pages/home/index.dart';
import 'package:coolify_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/support/fake_coolify.dart';
import '../../test/support/real_fonts.dart';
import 'demo_coolify.dart';

const _size = Size(360, 780);
const _scale = 3.0;
const _fps = 60;
const _statusBar = 36.0;
const _frame = Duration(microseconds: 1000000 ~/ _fps);
final _out = Directory('build/promo');

/// Where the finger is; null while it is up.
final _finger = ValueNotifier<Offset?>(null);

void main() {
  setUpAll(() async {
    await loadRealFonts();
    _out.createSync(recursive: true);
  });

  _scene('01-dashboard', (film) async {
    await film.hold(3500);
    await film.still('dashboard-dark');
  });

  _scene('02-live-log', (film) async {
    await film.skip(2500);
    await film.hold(500);
    await film.tap(find.text('Add gift cards to the checkout'));
    await film.hold(1200);
    await film.tap(find.text('Open'));
    await film.hold(5000);
    await film.still('live-log-dark');
    await film.hold(2500);
    await film.tap(find.byIcon(LucideIcons.x));
    await film.hold(1500);
  });

  _scene('03-redeploy', start: AppSidebarItem.projects, (film) async {
    await film.skip(1500);
    await film.still('projects-dark');
    await film.hold(500);
    await film.tap(find.text('Acme Shop'));
    await film.hold(700);
    await film.tap(find.text('production'));
    await film.hold(1100);
    await film.still('environment-dark');
    await film.tap(find.text('storefront'));
    await film.hold(1100);
    await film.still('application-dark');
    await film.tap(find.byTooltip('Open actions'));
    await film.hold(900);
    await film.still('actions-dark');
    await film.tap(find.text('Redeploy'));
    await film.hold(2200);
  });

  _scene('04-add-resource', start: AppSidebarItem.projects, (film) async {
    await film.skip(1500);
    await film.hold(400);
    await film.tap(find.byTooltip('Add resource').at(1));
    await film.hold(1300);
    await film.still('add-resource-dark');
    await film.swipe(430);
    await film.hold(400);
    await film.swipe(430);
    await film.hold(1200);
    await film.still('add-database-dark');
  });

  _scene('05-light-mode', start: AppSidebarItem.settings, (film) async {
    await film.skip(1500);
    await film.hold(500);
    await film.tap(find.byType(ShadSelect<ThemeMode>));
    await film.hold(500);
    await film.tap(find.text('Light').last);
    await film.hold(900);
    await film.tap(find.byTooltip('Menu'));
    await film.hold(900);
    await film.tap(find.text('Dashboard').last);
    await film.hold(2600);
    await film.still('dashboard-light');
  });

  // Not a clip worth showing, only a picture.
  _scene('servers', start: AppSidebarItem.servers, (film) async {
    await film.skip(1500);
    await film.hold(50);
    await film.still('servers-dark');
  });
}

void _scene(
  String name,
  Future<void> Function(_Film film) play, {
  AppSidebarItem start = AppSidebarItem.dashboard,
}) => testWidgets(name, (tester) async {
  tester.view.physicalSize = _size * _scale;
  tester.view.devicePixelRatio = _scale;
  tester.view.padding = const FakeViewPadding(top: _statusBar * _scale);
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  dotenv.testLoad(fileInput: '');
  await tester.runAsync(PreferencesService.instance.init);
  AppShellService.instance
    ..setActiveItem(start)
    ..instanceInfo = InstanceInfo(
      server: CoolifyServer(CoolifyServer.newest),
      teamName: 'Acme',
    );
  _finger.value = null;

  await tester.pumpWidget(_Phone(coolify: demoCoolify()));
  final film = _Film(tester, name);
  await film._open();
  await play(film);
  await film._close();
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 30));
}, timeout: const Timeout(Duration(minutes: 9)));

class _Film {
  _Film(this.tester, this.name);

  final WidgetTester tester;
  final String name;
  late final Process _ffmpeg;

  Future<void> _open() => tester.runAsync(() async {
    _ffmpeg = await Process.start('ffmpeg', [
      ...['-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgba'],
      ...[
        '-s',
        '${(_size.width * _scale).round()}x${(_size.height * _scale).round()}',
      ],
      ...['-r', '$_fps', '-i', '-', '-c:v', 'libx264', '-crf', '14'],
      ...[
        '-preset',
        'medium',
        '-pix_fmt',
        'yuv420p',
        '-movflags',
        '+faststart',
      ],
      '${_out.path}/$name.mp4',
    ]);
    _ffmpeg.stderr.transform(utf8.decoder).listen(stderr.write);
  });

  Future<void> _close() => tester.runAsync(() async {
    await _ffmpeg.stdin.close();
    expect(await _ffmpeg.exitCode, 0);
  });

  Future<ui.Image> _picture() => tester
      .renderObject<RenderRepaintBoundary>(find.byKey(const Key('phone')))
      .toImage(pixelRatio: _scale);

  Future<void> _shot() => tester.runAsync(() async {
    final image = await _picture();
    final bytes = await image.toByteData();
    image.dispose();
    _ffmpeg.stdin.add(bytes!.buffer.asUint8List());
    await _ffmpeg.stdin.flush();
  });

  int _frames(int ms) => ms * _fps ~/ 1000;

  Future<void> hold(int ms) async {
    for (var i = 0; i < _frames(ms); i++) {
      await tester.pump(_frame);
      await _shot();
    }
  }

  /// Lets time pass off camera.
  Future<void> skip(int ms) async {
    for (var i = 0; i < _frames(ms); i += 6) {
      await tester.pump(_frame * 6);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
  }

  Future<void> still(String name) => tester.runAsync(() async {
    final image = await _picture();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File('${_out.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });

  Future<void> tap(Finder finder) async {
    final at = tester.getCenter(finder.first);
    _finger.value = at;
    await hold(220);
    final gesture = await tester.startGesture(at);
    await hold(100);
    await gesture.up();
    _finger.value = null;
  }

  Future<void> swipe(double distance) async {
    var at = Offset(_size.width * 0.62, _size.height * 0.78);
    _finger.value = at;
    await hold(120);
    final gesture = await tester.startGesture(at);
    final frames = _frames(650);
    var moved = 0.0;
    for (var i = 1; i <= frames; i++) {
      final next = Curves.easeInOut.transform(i / frames) * distance;
      at -= Offset(0, next - moved);
      moved = next;
      await gesture.moveTo(at);
      _finger.value = at;
      await hold(17);
    }
    await gesture.up();
    _finger.value = null;
  }
}

/// The app with a status bar above and a finger on it.
class _Phone extends StatefulWidget {
  const _Phone({required this.coolify});

  final FakeCoolify coolify;

  @override
  State<_Phone> createState() => _PhoneState();
}

class _PhoneState extends State<_Phone> {
  var _mode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    key: const Key('phone'),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          widget.coolify.scope(
            ShadApp(
              debugShowCheckedModeBanner: false,
              themeMode: _mode,
              theme: buildLightTheme(),
              darkTheme: buildDarkTheme(),
              builder: (context, child) => ShadSonner(child: child!),
              home: HomePage(
                onThemeModeChanged: (mode) => setState(() => _mode = mode),
                onLogout: () async {},
              ),
            ),
          ),
          _StatusBar(dark: _mode == ThemeMode.dark),
          const _Finger(),
        ],
      ),
    ),
  );
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final color = dark ? Colors.white : Colors.black;
    return Positioned(
      left: 26,
      right: 22,
      top: 0,
      height: _statusBar,
      child: Row(
        children: [
          Text(
            '9:41',
            style: TextStyle(
              fontFamily: 'Geist Sans',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const Spacer(),
          for (final icon in [
            LucideIcons.signal,
            LucideIcons.wifi,
            LucideIcons.batteryFull,
          ])
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Icon(icon, size: 16, color: color),
            ),
        ],
      ),
    );
  }
}

class _Finger extends StatelessWidget {
  const _Finger();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _finger,
    builder: (context, at, _) => at == null
        ? const SizedBox.shrink()
        : Positioned(
            left: at.dx - 20,
            top: at.dy - 20,
            child: IgnorePointer(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0x668B5CF6),
                  border: Border.all(color: const Color(0xCCFFFFFF), width: 2),
                ),
              ),
            ),
          ),
  );
}
