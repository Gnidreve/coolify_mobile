import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/coolify_scope.dart';
import '../../components/token_permissions.dart';
import '../../core/services/app_toast.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';

/// Between the login and the dashboard: what the token may do, while it is
/// still easy to change. Only for a Coolify that tells.
class TokenPermissionsPage extends StatefulWidget {
  const TokenPermissionsPage({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  State<TokenPermissionsPage> createState() => _TokenPermissionsPageState();
}

class _TokenPermissionsPageState extends State<TokenPermissionsPage> {
  bool _checking = false;

  static String _granted(ApiToken? token) => [
    for (final permission in TokenPermission.values)
      if (token?.can(permission) ?? false) permission.value,
  ].join(',');

  Future<void> _checkAgain() async {
    final connection = CoolifyScope.of(context);
    final before = _granted(connection.token.value);
    setState(() => _checking = true);
    final answered = await connection.refresh();
    if (!mounted) return;
    setState(() => _checking = false);
    if (!answered) {
      AppToast.error(context, 'The server did not answer.');
    } else if (_granted(connection.token.value) == before) {
      AppToast.info(context, 'The permissions are still the same.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'You are connected',
                  textAlign: TextAlign.center,
                  style: ShadTheme.of(context).textTheme.h2.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'This is what your API token lets the app do. Anything else '
                  'stays locked.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: CoolifyTokens.of(context).fgFaint,
                  ),
                ),
                const SizedBox(height: 24),
                ValueListenableBuilder(
                  valueListenable: CoolifyScope.of(context).token,
                  builder: (context, token, _) => token == null
                      ? const SizedBox.shrink()
                      : CoolCard(
                          title: 'API token',
                          description: tokenSummary(token),
                          child: TokenPermissionsList(token),
                        ),
                ),
                const SizedBox(height: 16),
                const ChangeTokenButton(),
                const SizedBox(height: 8),
                ShadButton.outline(
                  enabled: !_checking,
                  onPressed: _checkAgain,
                  leading: const Icon(LucideIcons.refreshCw, size: 14),
                  child: Text(_checking ? 'Checking…' : 'Check again'),
                ),
                const SizedBox(height: 8),
                ShadButton(
                  onPressed: widget.onStart,
                  child: const Text('Start'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
