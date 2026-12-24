import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// The browser of the device: remembers what the app opened.
class FakeBrowser extends UrlLauncherPlatform with MockPlatformInterfaceMixin {
  FakeBrowser._();

  /// Takes the place of the real one until the test ends.
  factory FakeBrowser.install() {
    final before = UrlLauncherPlatform.instance;
    final browser = FakeBrowser._();
    UrlLauncherPlatform.instance = browser;
    addTearDown(() => UrlLauncherPlatform.instance = before);
    return browser;
  }

  final opened = <String>[];

  /// Whether the device has something that opens the page.
  bool works = true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add(url);
    return works;
  }
}

/// The clipboard of the device; returns what was copied last.
String? Function() fakeClipboard() {
  String? copied;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      copied = (call.arguments as Map)['text'] as String?;
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return () => copied;
}
