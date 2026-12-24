import 'dart:async';

import 'package:coolify_mobile/main.dart' as app;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/record_testing.dart';

void main() {
  testWidgets('main starts the app', (tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({
      'coolify_base_url': 'https://coolify.test',
      'coolify_api_token': 'token',
    });
    unawaited(app.main());
    await settleRequests(tester);
    await settleRequests(tester);
    // Tests have no network, so the instance cannot be reached.
    expect(find.text('Retry'), findsOneWidget);
  });
}
