import 'dart:async';

import 'package:coolify_mobile/core/services/credentials_service.dart';
import 'package:coolify_mobile/design/coolify_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/api_contract.dart';

/// The app keeps the credentials in memory; every test starts without them,
/// so its own mock storage applies.
/// The pulsing status dot and skeletons would keep pumpAndSettle from ever
/// settling.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  CoolStatus.animate = false;
  CoolSkeleton.animate = false;
  setUp(CredentialsService.instance.resetCache);
  // Loaded here: inside of a widget test there is no network.
  final contract = ApiContract.current = await ApiContract.load();
  await ApiContract.loadReleases();
  tearDown(
    () => expect(
      contract.takeViolations(),
      isEmpty,
      reason: "Not allowed by Coolify's openapi.json (${contract.version})",
    ),
  );
  await testMain();
}
