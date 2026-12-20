import 'package:flutter/widgets.dart';

import '../core/services/coolify_client_service.dart';
import '../core/services/coolify_connection.dart';

/// Hands the [CoolifyConnection] to everything below it.
///
/// Without a scope in the tree, [of] falls back to the connection of the
/// running app. That fallback goes away once every page asks the scope.
class CoolifyScope extends InheritedWidget {
  const CoolifyScope({
    super.key,
    required this.connection,
    required super.child,
  });

  final CoolifyConnection connection;

  /// The connection for [context]. It never changes while the scope lives, so
  /// this does not subscribe: it is safe in `initState` and before an `await`.
  static CoolifyConnection of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<CoolifyScope>()?.connection ??
      CoolifyClientService.shared;

  @override
  bool updateShouldNotify(CoolifyScope oldWidget) =>
      connection != oldWidget.connection;
}
