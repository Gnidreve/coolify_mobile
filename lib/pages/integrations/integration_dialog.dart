import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/token_permissions.dart';
import '../../api/coolify_api.dart';
import '../../components/choice_field.dart';
import '../../components/record_dialog.dart';
import '../../components/switch_field.dart';
import '../../design/coolify_widgets.dart';

/// Adds an integration token, or changes or deletes [token]. Resolves to what
/// was done, or null.
class IntegrationDialog extends StatefulWidget {
  const IntegrationDialog({super.key, this.token});

  final ProviderToken? token;

  @override
  State<IntegrationDialog> createState() => _IntegrationDialogState();
}

class _IntegrationDialogState extends State<IntegrationDialog>
    with RecordDialog {
  late final _old = widget.token;
  late IntegrationProvider? _provider = _old == null
      ? IntegrationProvider.cloudflare
      : _old.provider;
  late final _name = TextEditingController(text: _old?.name);
  final _token = TextEditingController();
  final _baseUrl = TextEditingController();
  final _clientId = TextEditingController();
  final _namespace = TextEditingController();
  late bool _tunnel = _old?.hasTunnel ?? false;
  late bool _automaticDns = _old?.automaticDns ?? true;
  late bool _proxiedDns = _old?.proxiedDns ?? false;

  @override
  void dispose() {
    for (final controller in [_name, _token, _baseUrl, _clientId, _namespace]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _isCloudflare => _provider == IntegrationProvider.cloudflare;
  bool get _isInfisical => _provider == IntegrationProvider.infisical;
  bool get _isVault => _provider == IntegrationProvider.vault;

  Future<void> _save() async {
    final old = _old;
    final name = _name.text.trim();
    final token = _token.text.trim();
    if (name.isEmpty) return refuse('Enter a name.');
    final metadata = {
      if (_isInfisical || _isVault) 'base_url': _baseUrl.text.trim(),
      if (_isInfisical) 'client_id': _clientId.text.trim(),
      if (_isVault) 'namespace': _namespace.text.trim(),
    }..removeWhere((_, value) => value.isEmpty);
    if (old == null) {
      if (token.isEmpty) return refuse('Enter the token.');
      if ((_isInfisical || _isVault) && !metadata.containsKey('base_url')) {
        return refuse('Enter the base URL.');
      }
      if (_isInfisical && !metadata.containsKey('client_id')) {
        return refuse('Enter the client ID.');
      }
    }
    final body = <String, Object>{
      'name': name,
      if (token.isNotEmpty) 'token': token,
      if (_isCloudflare) ...{
        'capabilities': ['dns', if (_tunnel) 'tunnel'],
        'automatic_dns': _automaticDns,
        'proxied_dns': _proxiedDns,
      },
      if (metadata.isNotEmpty) 'metadata': metadata,
    };
    await submit(
      (api) => old == null
          ? api.createIntegrationToken({'provider': _provider!.name, ...body})
          : api.updateIntegrationToken(old.uuid, body),
      old == null ? '$name added.' : '$name saved.',
    );
  }

  Future<void> _refreshDomains() => submit(
    (api) => api.syncIntegrationTokenZones(_old!.uuid),
    'Domains refreshed.',
  );

  Future<void> _delete() async {
    final old = _old!;
    final confirmed = await confirmDestructive(
      context,
      title: 'Delete integration token?',
      description:
          '${old.name} is deleted. This only works while no resource and no '
          'DNS record depends on it.',
      action: 'Delete',
    );
    if (!confirmed || !mounted) return;
    await submit(
      (api) => api.deleteIntegrationToken(old.uuid),
      '${old.name} deleted.',
    );
  }

  Widget _input(
    String id,
    String label,
    TextEditingController controller, {
    String? placeholder,
    bool secret = false,
  }) => CoolField(
    label: label,
    child: ShadInputFormField(
      id: id,
      controller: controller,
      placeholder: Text(
        // The API does not return these.
        _old == null
            ? placeholder ?? ''
            : 'Leave blank to keep the current one',
      ),
      obscureText: secret,
      autocorrect: false,
      enableSuggestions: false,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final old = _old;
    return CoolDialog(
      title: old == null ? 'New integration token' : 'Edit integration token',
      subtitle: old?.providerLabel,
      problem: problem,
      leading: old == null
          ? null
          : RecordDeleteIcon(
              tooltip: 'Delete token',
              onPressed: busy ? null : _delete,
            ),
      actions: [
        if (old != null && _isCloudflare)
          NeedsPermission.write(
            child: ShadButton.outline(
              enabled: !busy,
              onPressed: _refreshDomains,
              child: const Text('Refresh domains'),
            ),
          ),
        saveButton(old == null ? 'Add token' : 'Save', _save),
      ],
      children: [
        if (old == null)
          ChoiceField<IntegrationProvider>(
            label: 'Provider',
            value: _provider,
            options: [
              for (final provider in IntegrationProvider.values)
                (provider, provider.label),
            ],
            onChanged: (value) => setState(() => _provider = value),
          ),
        CoolField(
          label: 'Token name',
          child: ShadInputFormField(id: 'integration_name', controller: _name),
        ),
        if (_isInfisical || _isVault)
          _input(
            'integration_base_url',
            'Base URL',
            _baseUrl,
            placeholder: _isVault
                ? 'https://vault.example.com:8200'
                : 'https://app.infisical.com',
          ),
        if (_isInfisical)
          _input('integration_client_id', 'Client ID', _clientId),
        if (_isVault)
          _input('integration_namespace', 'Namespace (optional)', _namespace),
        _input(
          'integration_token',
          _isInfisical ? 'Client secret' : 'Token',
          _token,
          secret: true,
        ),
        if (_isCloudflare) ...[
          SwitchField(
            switchKey: const Key('integration-automatic-dns'),
            label: 'Automatically configure DNS',
            hint: 'Creates the DNS record when a domain is added.',
            value: _automaticDns,
            onChanged: (value) => setState(() => _automaticDns = value),
          ),
          SwitchField(
            switchKey: const Key('integration-proxied-dns'),
            label: 'Proxy DNS records through Cloudflare',
            hint: 'For new records.',
            value: _proxiedDns,
            onChanged: (value) => setState(() => _proxiedDns = value),
          ),
          SwitchField(
            switchKey: const Key('integration-tunnel'),
            label: 'Cloudflare Tunnel',
            hint: 'The token also needs Account - Cloudflare Tunnel - Edit.',
            value: _tunnel,
            onChanged: (value) => setState(() => _tunnel = value),
          ),
        ],
      ],
    );
  }
}
