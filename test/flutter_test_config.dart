import 'dart:async';

import 'package:coolify_mobile/core/services/coolify_client_service.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app shares one API client and keeps the credentials in memory; every
/// test starts without them, so its own mock storage and HTTP client apply.
/// The pulsing status dot and skeletons would keep pumpAndSettle from ever
/// settling.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  CoolStatus.animate = false;
  CoolSkeleton.animate = false;
  setUp(CoolifyClientService.reset);
  await testMain();
}
