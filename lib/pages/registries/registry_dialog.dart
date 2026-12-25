import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/token_permissions.dart';
import '../../api/coolify_api.dart';
import '../../components/record_dialog.dart';
import '../../design/coolify_widgets.dart';

/// Logs [server] in to a registry; for a [login] it has, also tests or deletes
/// that. Resolves to what was done, or null.
class RegistryDialog extends StatefulWidget {
  const RegistryDialog({super.key, required this.server, this.login});

  final Server server;
  final RegistryLogin? login;

  @override
  State<RegistryDialog> createState() => _RegistryDialogState();
}

class _RegistryDialogState extends State<RegistryDialog> with RecordDialog {
  late final _login = widget.login;
  late final _registry = TextEditingController(text: _login?.registry);
  late final _username = TextEditingController(text: _login?.username);
  final _password = TextEditingController();

  String get _server => widget.server.uuid!;

  @override
  void dispose() {
    _registry.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final registry = _registry.text.trim();
    final username = _username.text.trim();
    if (registry.isEmpty || username.isEmpty || _password.text.isEmpty) {
      return refuse('Fill in the registry, the username and the password.');
    }
    await submit(
      (api) => api.logInToRegistry(
        _server,
        registry: registry,
        username: username,
        password: _password.text,
      ),
      'Logged in to $registry.',
    );
  }

  Future<void> _test() async {
    final registry = _login!.registry;
    await submit(
      (api) => api.checkRegistryLogin(_server, registry),
      'The login for $registry works.',
    );
  }

  Future<void> _delete() async {
    final registry = _login!.registry;
    final confirmed = await confirmDestructive(
      context,
      title: 'Delete the login for $registry?',
      description:
          'Runs docker logout on ${widget.server.name}. Deployments that need '
          'this registry fail until you log in again.',
      action: 'Delete',
    );
    if (!confirmed || !mounted) return;
    await submit(
      (api) => api.logOutFromRegistry(_server, registry),
      'Logged out from $registry.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final login = _login;
    final hasLogin = login != null && login.isLoggedIn;
    return CoolDialog(
      title: login == null ? 'Log in to a registry' : login.registry,
      subtitle: 'Runs docker login on ${widget.server.name}.',
      problem: problem,
      leading: hasLogin && !login.isCredentialHelper
          ? RecordDeleteIcon(
              tooltip: 'Delete login',
              onPressed: busy ? null : _delete,
            )
          : null,
      actions: [
        if (hasLogin)
          NeedsPermission(
            const [TokenPermission.write, TokenPermission.deploy],
            child: ShadButton.outline(
              enabled: !busy,
              onPressed: _test,
              child: const Text('Test'),
            ),
          ),
        saveButton(
          'Log in',
          _save,
          needs: const [TokenPermission.write, TokenPermission.deploy],
        ),
      ],
      children: [
        if (login == null)
          CoolField(
            label: 'Registry',
            child: ShadInputFormField(
              id: 'registry_host',
              controller: _registry,
              placeholder: const Text('ghcr.io'),
              keyboardType: TextInputType.url,
              autocorrect: false,
              enableSuggestions: false,
            ),
          ),
        CoolField(
          label: 'Username',
          child: ShadInputFormField(
            id: 'registry_username',
            controller: _username,
            autocorrect: false,
            enableSuggestions: false,
          ),
        ),
        CoolField(
          label: 'Password or token',
          hint: hasLogin ? 'A new login replaces the old one.' : null,
          child: ShadInputFormField(
            id: 'registry_password',
            controller: _password,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
          ),
        ),
      ],
    );
  }
}
