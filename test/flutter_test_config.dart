import 'dart:async';

import 'package:coolify_mobile/core/services/coolify_client_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app shares one API client and keeps the credentials in memory; every
/// test starts without them, so its own mock storage and HTTP client apply.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(CoolifyClientService.reset);
  await testMain();
}
