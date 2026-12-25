import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/token_permissions.dart';
import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../components/choice_field.dart';
import '../../components/coolify_scope.dart';
import '../../components/draft_save.dart';
import '../../core/utils/draft_editor.dart';
import '../../components/record_dialog.dart';
import '../../core/services/app_toast.dart';
import '../../core/utils/draft.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import 'index.dart';

/// Adds a storage for backups, or shows one with its settings.
class BackupStoragePage extends StatefulWidget {
  const BackupStoragePage({super.key, this.storage});

  /// Null to add one.
  final BackupStorage? storage;

  @override
  State<BackupStoragePage> createState() => _BackupStoragePageState();
}

class _BackupStoragePageState extends State<BackupStoragePage> {
  late BackupStorage? _storage = widget.storage;

  /// Fixed once the storage exists.
  late BackupStorageType _type = _storage?.type ?? BackupStorageType.s3;
  late final DraftEditor _draft = DraftEditor(const []);

  /// SFTP only: with a private key instead of a password. Not a field of the
  /// API, it follows from what is sent.
  static const _withKeyField = 'with_key';
  bool get _withKey => _draft.flag(_withKeyField);
  bool _busy = false;
  bool _showSecret = false;

  List<PrivateKey>? _keys;
  String? _keysError;

  bool get _isS3 => _type == BackupStorageType.s3;

  /// Whether the connected Coolify has a setting.
  bool _takes(String field) =>
      CoolifyScope.of(context).server.takes('PATCH', '/s3-storages/{}', field);

  /// SFTP and the others came later than S3.
  bool get _hasTypes =>
      CoolifyScope.of(context).server.takes('POST', '/s3-storages', 'type');
  String get _keyLabel => _isS3 ? 'Access key' : 'Username';
  String get _secretLabel => _isS3 ? 'Secret key' : 'Password';

  /// A private key logs in instead of the password, so none is saved then.
  bool get _hasSavedSecret =>
      _storage != null && _storage!.privateKeyUuid.isEmpty;

  @override
  void initState() {
    super.initState();
    _report();
    if (_type == BackupStorageType.sftp) _loadKeys();
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  /// Shows what the instance has, in the fields of [_type].
  void _report() {
    final storage = _storage;
    final server = splitServerEndpoint(storage?.endpoint ?? '');
    _draft.report(
      fields: [
        const DraftField(
          'name',
          DraftType.text,
          blank: Blank.error,
          label: 'Name',
        ),
        const DraftField('description', DraftType.text, label: 'Description'),
        if (_type.isServer) ...[
          const DraftField(
            'host',
            DraftType.text,
            blank: Blank.error,
            label: 'Host',
          ),
          const DraftField('port', DraftType.integer, label: 'Port'),
          const DraftField('directory', DraftType.text, label: 'Directory'),
        ] else
          DraftField(
            'endpoint',
            DraftType.text,
            blank: Blank.error,
            label: _isS3 ? 'Endpoint' : 'URL',
          ),
        if (_isS3) ...[
          const DraftField(
            'bucket',
            DraftType.text,
            blank: Blank.error,
            label: 'Bucket',
          ),
          const DraftField(
            'region',
            DraftType.text,
            blank: Blank.error,
            label: 'Region',
          ),
          if (_takes('use_path_style_endpoint'))
            const DraftField('use_path_style_endpoint', DraftType.boolean),
          if (_takes('skip_tls_verification'))
            const DraftField('skip_tls_verification', DraftType.boolean),
        ],
        DraftField(
          'key',
          DraftType.text,
          // Hidden from the token: empty then means unchanged.
          blank: storage?.hasKey ?? true ? Blank.error : Blank.omit,
          label: _keyLabel,
        ),
        // Whether it may stay empty depends on the login; see [_body].
        DraftField(
          'secret',
          DraftType.text,
          blank: Blank.omit,
          label: _secretLabel,
        ),
        if (_type == BackupStorageType.sftp)
          const DraftField(
            'private_key_uuid',
            DraftType.text,
            blank: Blank.omit,
            label: 'Private key',
          ),
        if (_type == BackupStorageType.sftp)
          const DraftField(_withKeyField, DraftType.boolean),
      ],
      {
        if (storage == null) 'region': 'us-east-1' else ...storage.raw,
        // Never shown, as in Coolify's own form.
        'secret': null,
        'host': server.host,
        'port': server.port,
        'directory': server.directory,
        _withKeyField: storage == null || storage.privateKeyUuid.isNotEmpty,
      },
    );
  }

  void _changeType(BackupStorageType type) {
    if (type == _type) return;
    setState(() => _type = type);
    // What was filled in stays, but the credentials of one protocol are none
    // for another.
    _report();
    _draft['key'] = '';
    _draft['secret'] = '';
    if (type == BackupStorageType.sftp && _keys == null) _loadKeys();
  }

  Future<void> _loadKeys() async {
    setState(() => _keysError = null);
    try {
      final api = await CoolifyScope.of(context).client();
      final keys = await api.privateKeys.listPrivateKeys() ?? const [];
      if (!mounted) return;
      setState(
        () => _keys = [
          for (final key in keys)
            // Coolify refuses deploy keys of Git sources here.
            if (key.isGitRelated != true) key,
        ],
      );
    } catch (error) {
      if (mounted) setState(() => _keysError = apiErrorMessage(error));
    }
  }

  ChangeSet _changes() {
    final creating = _storage == null;
    final changes = _draft.changeSet(creating: creating);
    final body = changes.body..remove(_withKeyField);
    final problems = [...changes.errors];

    if (_type.isServer) {
      final moved = ['host', 'port', 'directory'].any(_draft.isChanged);
      for (final part in ['host', 'port', 'directory']) {
        body.remove(part);
      }
      if (creating || moved) {
        body['endpoint'] = serverEndpoint(
          _type,
          host: _draft.text('host'),
          port: _draft.text('port'),
          directory: _draft.text('directory'),
        );
      }
    } else if (body['endpoint'] case final String url
        when !url.contains('://')) {
      body['endpoint'] = 'https://$url';
    }

    if (_type == BackupStorageType.sftp && _withKey) {
      body.remove('secret');
      if (_draft.text('private_key_uuid').isEmpty) {
        problems.add(
          const DraftError(
            'private_key_uuid',
            'Select the private key to log in with.',
          ),
        );
      }
    } else {
      body.remove('private_key_uuid');
      if (!_hasSavedSecret && _draft.text('secret').trim().isEmpty) {
        problems.add(DraftError('secret', '$_secretLabel must not be empty.'));
      }
    }

    if (creating) {
      // Coolify picks the URL style that the provider accepts.
      body.remove('use_path_style_endpoint');
      // The default, which an older Coolify does not know as a field.
      if (!_isS3) body['type'] = _type.name;
    }
    return ChangeSet(body, problems);
  }

  Future<void> _save() async {
    if (_busy) return;
    final creating = _storage == null;
    String? problem;
    final outcome = await saveDraft(
      context,
      _draft,
      changes: _changes,
      send: (api, body) async {
        if (_storage case final storage?) {
          await api.updateBackupStorage(storage.uuid, body);
        } else {
          final uuid = await api.createBackupStorage(body);
          // It exists from here on: saving again must not add a second one.
          _storage = BackupStorage({
            ...body,
            'uuid': uuid,
            'type': _type.name,
            'is_usable': false,
          });
        }
        return true;
      },
      reload: (api) async {
        problem = await _test(api);
        await _reload(api);
      },
    );
    if (!outcome.isSaved || !mounted) return;
    final notice = outcome == SaveOutcome.savedUnread
        ? '\n$savedUnreadNotice'
        : '';
    if (problem != null) {
      // Also a new one stays open, to put it right.
      AppToast.error(
        context,
        '$problem$notice',
        title: 'Saved, but the connection does not work',
      );
      return;
    }
    AppToast.success(context, 'Storage saved and connection verified.$notice');
    if (creating) Navigator.of(context).pop();
  }

  Future<void> _validate() async {
    if (_busy || _draft.saving) return;
    if (_draft.isDirty) {
      AppToast.info(
        context,
        'Save your changes first. Saving checks the connection too.',
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final api = await CoolifyScope.of(context).client();
      final problem = await _test(api);
      try {
        await _reload(api);
      } catch (_) {
        // The answer of the check is what counts here.
      }
      if (!mounted) return;
      if (problem == null) {
        AppToast.success(context, 'Connection works.');
      } else {
        AppToast.error(context, problem, title: 'Failed to test connection');
      }
    } catch (error) {
      if (mounted) AppToast.error(context, apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Lets Coolify test the connection; null when it works.
  Future<String?> _test(CoolifyApi api) async {
    try {
      return await api.validateBackupStorage(_storage!.uuid);
    } catch (error) {
      return apiErrorMessage(error);
    }
  }

  Future<void> _reload(CoolifyApi api) async {
    final fresh = await api.getBackupStorage(_storage!.uuid);
    if (!mounted) return;
    setState(() => _storage = fresh);
    _report();
  }

  Future<void> _delete() async {
    final storage = _storage!;
    final confirmed = await confirmDestructive(
      context,
      title: 'Delete ${storage.name}?',
      description:
          'Backup schedules that point at this storage stop saving to it. '
          'Backups already in it are not deleted. The storage cannot be '
          'restored from Coolify.',
      action: 'Delete storage',
    );
    if (!confirmed || !mounted || _busy || _draft.saving) return;
    setState(() => _busy = true);
    try {
      final api = await CoolifyScope.of(context).client();
      await api.deleteBackupStorage(storage.uuid);
      if (!mounted) return;
      AppToast.success(context, 'Storage deleted.');
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Delete failed');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final storage = _storage;
    return DraftForm(
      draft: _draft,
      builder: (context) => Scaffold(
        endDrawer: const AppSidebarDrawer(),
        appBar: AppPageHeader(),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    CoolPageTitle(
                      title: storage?.name ?? 'New storage',
                      summary: storage?.kind,
                      trailing: storage == null ? null : storageStatus(storage),
                    ),
                    const SizedBox(height: 20),
                    const ReadOnlyNotice(),
                    ReadOnlyFields(child: _general()),
                    const SizedBox(height: 16),
                    ReadOnlyFields(child: _connection()),
                    if (storage != null) ...[
                      const SizedBox(height: 16),
                      CoolCard(
                        title: 'Danger zone',
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: NeedsPermission(
                            const [TokenPermission.delete],
                            child: ShadButton.destructive(
                              enabled: !_busy && !_draft.saving,
                              onPressed: _delete,
                              child: const Text('Delete storage'),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              DraftSaveBar(
                draft: _draft,
                onSave: _save,
                create: storage == null
                    ? 'Validate connection & continue'
                    : null,
                busy: _busy,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _gap = SizedBox(height: 12);

  Widget _general() => CoolCard(
    title: 'General',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_storage == null && _hasTypes) ...[
          ChoiceField<BackupStorageType>(
            key: const Key('storage-type'),
            label: 'Type',
            value: _type,
            options: [
              for (final type in BackupStorageType.values) (type, type.label),
            ],
            onChanged: _changeType,
          ),
          _gap,
        ],
        _input('name', 'Name'),
        _gap,
        _input('description', 'Description'),
      ],
    ),
  );

  Widget _connection() => CoolCard(
    title: 'Connection',
    actions: [
      if (_storage != null)
        ShadButton.outline(
          key: const Key('storage-validate'),
          size: ShadButtonSize.sm,
          enabled: !_busy && !_draft.saving,
          onPressed: _validate,
          child: const Text('Validate connection'),
        ),
    ],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_type.isServer) ...[
          _input('host', 'Host', placeholder: 'backup.example.com'),
          _gap,
          _input(
            'port',
            'Port',
            placeholder: _type == BackupStorageType.sftp ? '22' : '21',
            keyboardType: TextInputType.number,
          ),
          _gap,
          _input('directory', 'Directory', placeholder: 'backups/coolify'),
          const SizedBox(height: 8),
          const HintText(
            'Path from the root of the server, for example home/backups. '
            'Leave it empty to use the login directory.',
          ),
        ] else
          _input(
            'endpoint',
            _isS3 ? 'Endpoint' : 'URL',
            placeholder: _isS3
                ? 'https://s3.eu-central-1.amazonaws.com'
                : 'https://cloud.example.com/remote.php/dav/files/USER/backups',
            keyboardType: TextInputType.url,
          ),
        if (_isS3) ...[
          _gap,
          _input('bucket', 'Bucket'),
          _gap,
          _input('region', 'Region'),
          const SizedBox(height: 8),
          const HintText(
            'Only required for AWS. Leave it as it is for other providers.',
          ),
        ],
        _gap,
        _input(
          'key',
          _keyLabel,
          placeholder: _storage?.hasKey ?? true
              ? null
              : 'Hidden: the token has no read:sensitive',
        ),
        _gap,
        if (_type == BackupStorageType.sftp) ...[
          ChoiceField<bool>(
            key: const Key('storage-auth'),
            label: 'Authentication',
            value: _withKey,
            options: const [(true, 'Private key'), (false, 'Password')],
            onChanged: (value) => _draft[_withKeyField] = value,
          ),
          _gap,
        ],
        if (_type == BackupStorageType.sftp && _withKey)
          _privateKey()
        else
          _secret(),
        if (_isS3) ...[
          const SizedBox(height: 14),
          if (_storage != null && _takes('use_path_style_endpoint')) ...[
            _switch(
              'use_path_style_endpoint',
              'Use path-style URLs',
              'Off for providers that only accept bucket.endpoint URLs',
            ),
            const SizedBox(height: 14),
          ],
          if (_takes('skip_tls_verification'))
            _switch(
              'skip_tls_verification',
              'Skip TLS certificate verification',
              'Only for a self-signed certificate: others on the network could '
                  'read or change your backups',
            ),
        ],
      ],
    ),
  );

  Widget _input(
    String key,
    String label, {
    String? placeholder,
    TextInputType? keyboardType,
  }) => ShadInputFormField(
    id: key,
    controller: _draft.controller(key),
    label: Text(label),
    placeholder: placeholder == null ? null : Text(placeholder),
    autocorrect: false,
    enableSuggestions: false,
    keyboardType: keyboardType,
  );

  Widget _secret() => ShadInputFormField(
    id: 'secret',
    controller: _draft.controller('secret'),
    label: Text(_secretLabel),
    placeholder: _hasSavedSecret
        ? const Text('Saved. Leave empty to keep it.')
        : null,
    obscureText: !_showSecret,
    autocorrect: false,
    enableSuggestions: false,
    trailing: IconButton(
      tooltip: _showSecret ? 'Hide' : 'Show',
      visualDensity: VisualDensity.compact,
      onPressed: () => setState(() => _showSecret = !_showSecret),
      icon: Icon(
        _showSecret ? LucideIcons.eyeOff : LucideIcons.eye,
        size: 16,
        color: CoolifyTokens.of(context).fgDim,
      ),
    ),
  );

  Widget _privateKey() {
    if (_keysError case final error?) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HintText('Could not load the private keys: $error'),
          const SizedBox(height: 8),
          ShadButton.outline(
            size: ShadButtonSize.sm,
            onPressed: _loadKeys,
            child: const Text('Retry'),
          ),
        ],
      );
    }
    final keys = _keys;
    if (keys == null) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CoolFieldLabel('Private key'),
          SizedBox(height: 8),
          CoolSkeleton(width: double.infinity, height: 40),
        ],
      );
    }
    if (keys.isEmpty) {
      return const HintText(
        'No private keys yet. Add one under Keys & Tokens.',
      );
    }
    final chosen = _draft.text('private_key_uuid');
    final publicKey =
        keys.where((key) => key.uuid == chosen).firstOrNull?.publicKey ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceField<String>(
          key: const Key('storage-private-key'),
          label: 'Private key',
          value: chosen.isEmpty ? null : chosen,
          options: [
            for (final key in keys)
              if (key.uuid case final uuid?) (uuid, key.name ?? uuid),
          ],
          onChanged: (uuid) =>
              setState(() => _draft['private_key_uuid'] = uuid),
        ),
        if (publicKey.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          const HintText(
            'Add its public key to ~/.ssh/authorized_keys of the user on the '
            'SFTP server.',
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: ShadButton.outline(
              size: ShadButtonSize.sm,
              leading: const Icon(LucideIcons.copy, size: 14),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: publicKey.trim()));
                if (mounted) AppToast.success(context, 'Public key copied.');
              },
              child: const Text('Copy public key'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _switch(String key, String title, String subtitle) => Row(
    children: [
      Expanded(
        // Wraps: what skipping the certificate risks must be readable.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoolFieldLabel(title),
            const SizedBox(height: 4),
            HintText(subtitle),
          ],
        ),
      ),
      const SizedBox(width: 12),
      ShadSwitch(
        key: Key(key),
        value: _draft.flag(key),
        onChanged: (value) => setState(() => _draft[key] = value),
      ),
    ],
  );
}
