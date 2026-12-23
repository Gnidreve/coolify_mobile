import '../../api/coolify_api.dart';

/// The headline for a failed connection to the instance.
String connectErrorTitle(Object error) => switch (error) {
  CoolifyConnectException(:final problem) => switch (problem) {
    CoolifyConnectProblem.unreachable => 'Connection failed',
    CoolifyConnectProblem.invalidToken => 'Invalid API token',
    CoolifyConnectProblem.forbidden => 'No access to the API',
    CoolifyConnectProblem.notCoolify => 'No Coolify found',
    CoolifyConnectProblem.tooOld => 'Coolify is too old',
  },
  _ => 'Connection failed',
};
