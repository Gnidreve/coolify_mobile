import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coolify_mobile/core/utils/env_loader.dart';

/// Serves [content] as the bundled `.env` asset; null means "asset missing".
void _mockEnvAsset(String? content) {
  rootBundle.evict(
    '.env',
  ); // rootBundle caches, tests must not leak into each other
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', (message) async {
        final key = utf8.decode(message!.buffer.asUint8List());
        if (key != '.env' || content == null) return null;
        return ByteData.sublistView(Uint8List.fromList(utf8.encode(content)));
      });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
    dotenv.clean();
  });

  test(
    'flutter_dotenv itself rejects an empty .env (the release-build bug)',
    () {
      _mockEnvAsset('');
      expect(dotenv.load(fileName: '.env'), throwsA(isA<EmptyEnvFileError>()));
    },
  );

  test(
    'empty .env (as built by CI) does not throw and leaves env usable',
    () async {
      _mockEnvAsset('');
      await loadEnv();
      expect(dotenv.env['COOLIFY_BASE_URL'], isNull);
    },
  );

  test('missing .env does not throw', () async {
    _mockEnvAsset(null);
    await loadEnv();
    expect(dotenv.env, isEmpty);
  });

  test('filled .env is still read', () async {
    _mockEnvAsset('COOLIFY_BASE_URL=https://coolify.example.com\n');
    await loadEnv();
    expect(dotenv.env['COOLIFY_BASE_URL'], 'https://coolify.example.com');
  });
}
