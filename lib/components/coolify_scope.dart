import 'package:flutter/widgets.dart';

import '../core/services/coolify_connection.dart';

/// Hands the [CoolifyConnection] to everything below it. `main` puts one above
/// the app; tests put a fixed one above the page they show.
class CoolifyScope extends InheritedWidget {
  const CoolifyScope({
    super.key,
    required this.connection,
    required super.child,
  });

  final CoolifyConnection connection;

  /// The connection for [context]. It never changes while the scope lives, so
  /// this does not subscribe: it is safe in `initState` and before an `await`.
  static CoolifyConnection of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<CoolifyScope>();
    assert(scope != null, 'No CoolifyScope above this widget.');
    return scope!.connection;
  }

  @override
  bool updateShouldNotify(CoolifyScope oldWidget) =>
      connection != oldWidget.connection;
}
