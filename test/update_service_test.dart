import 'dart:async';
import 'dart:convert';

import 'package:coolify_mobile/core/services/update_service.dart';
import 'package:coolify_mobile/pages/update/update_required_page.dart';
import 'package:ota_update/ota_update.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Client versionJson(Object? body, {int status = 200}) =>
    MockClient((request) async {
      expect(request.url.toString(), '$releaseBaseUrl/version.json');
      return http.Response(body is String ? body : jsonEncode(body), status);
    });

UpdateService service(http.Client client, {int installed = 10}) =>
    UpdateService(
      client: client,
      currentBuild: () async => installed,
      enabled: true,
    );

void main() {
  group('update page', updatePageTests);

  const newer = {
    'version': '1.2.0',
    'build': 20,
    'apk': 'coolify_mobile.apk',
    'sha256': 'abc',
    'notes': 'Fixes',
  };

  test('returns the update when the published build is newer', () async {
    final update = await service(versionJson(newer)).checkForUpdate();

    expect(update, isNotNull);
    expect(update!.version, '1.2.0');
    expect(update.build, 20);
    expect(update.apkUrl, '$releaseBaseUrl/coolify_mobile.apk');
    expect(update.sha256, 'abc');
    expect(update.notes, 'Fixes');
  });

  test('returns null when the build is equal or older', () async {
    expect(
      await service(versionJson(newer), installed: 20).checkForUpdate(),
      isNull,
    );
    expect(
      await service(versionJson(newer), installed: 99).checkForUpdate(),
      isNull,
    );
  });

  test('never blocks the app on a failed or malformed check', () async {
    expect(
      await service(versionJson('nope', status: 404)).checkForUpdate(),
      isNull,
    );
    expect(await service(versionJson('not json')).checkForUpdate(), isNull);
    expect(
      await service(versionJson({'version': '1'})).checkForUpdate(),
      isNull,
    );
    expect(
      await service(
        MockClient((_) async => throw Exception('offline')),
      ).checkForUpdate(),
      isNull,
    );
  });

  test('is a no-op when disabled (iOS, debug)', () async {
    final disabled = UpdateService(
      client: versionJson(newer),
      currentBuild: () async => 1,
      enabled: false,
    );
    expect(await disabled.checkForUpdate(), isNull);
  });
}

class _FakeInstaller extends UpdateService {
  _FakeInstaller() : super(enabled: true);

  final events = StreamController<OtaEvent>();

  @override
  Stream<OtaEvent> install(AppUpdate update) => events.stream;
}

AppUpdate get _update => AppUpdate.fromJson({
  'version': '1.0.0',
  'build': 20,
  'apk': 'coolify_mobile.apk',
})!;

Future<_FakeInstaller> _pumpPage(
  WidgetTester tester, {
  required VoidCallback onHandedToInstaller,
  String current = 'v1.0.0',
}) async {
  final installer = _FakeInstaller();
  await tester.pumpWidget(
    ShadApp(
      home: UpdateRequiredPage(
        update: _update,
        currentVersion: current,
        service: installer,
        onHandedToInstaller: onHandedToInstaller,
      ),
    ),
  );
  return installer;
}

void updatePageTests() {
  testWidgets('removes its own task once the installer has the APK', (
    tester,
  ) async {
    var removed = 0;
    final installer = await _pumpPage(
      tester,
      onHandedToInstaller: () => removed++,
    );

    await tester.tap(find.byType(ShadButton).last);
    await tester.pump();
    installer.events.add(OtaEvent(OtaStatus.DOWNLOADING, '50'));
    await tester.pump(const Duration(seconds: 2));
    expect(removed, 0, reason: 'not while downloading');

    installer.events
      ..add(OtaEvent(OtaStatus.INSTALLING, null))
      ..add(OtaEvent(OtaStatus.INSTALLING, null));
    await tester.pump();
    expect(removed, 0, reason: 'the installer dialog comes up first');
    await tester.pump(const Duration(seconds: 1));
    expect(removed, 1);
  });

  testWidgets('the same version name says it is a new build', (tester) async {
    await _pumpPage(tester, onHandedToInstaller: () {});
    expect(find.text('v1.0.0  ·  new build'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });
}
