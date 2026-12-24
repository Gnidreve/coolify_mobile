import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../core/services/app_toast.dart';
import '../../components/coolify_scope.dart';
import '../../components/coolify_primary_button.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import '../../components/state_views.dart';
import '../../components/unsaved_changes.dart';

class KeysTokensPage extends StatefulWidget {
  const KeysTokensPage({super.key});

  @override
  State<KeysTokensPage> createState() => KeysTokensPageState();
}

class KeysTokensPageState extends State<KeysTokensPage> {
  bool _loading = true;
  String? _error;
  List<PrivateKey> _keys = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyScope.of(context).client();
      final keys =
          await api.privateKeys.listPrivateKeys() ?? const <PrivateKey>[];
      if (!mounted) return;
      setState(() => _keys = keys);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not load private keys',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEditor({String? uuid}) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PrivateKeyEditorPage(uuid: uuid)),
    );

    if (changed == true) {
      _load();
    }
  }

  void openAdd() => _openEditor();

  @override
  Widget build(BuildContext context) {
    if (_loading) return LoadingStateView(title: 'Keys & Tokens');
    if (_error != null) {
      return ErrorStateView(
        title: 'Keys & Tokens',
        message: _error!,
        onRetry: _load,
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CoolPageTitle(
          title: 'Keys & Tokens',
          summary: 'SSH keys Coolify uses to reach your servers.',
          trailing: CoolifyPrimaryButton(label: 'New key', onPressed: openAdd),
        ),
        const SizedBox(height: 20),
        if (_keys.isEmpty)
          const CoolCard(
            child: CoolEmptyState(
              icon: LucideIcons.keyRound,
              title: 'No private keys',
              description: 'Add the key Coolify should use for a server.',
            ),
          )
        else
          CoolCard(
            title: 'Private keys',
            flush: true,
            child: Column(
              children: [
                for (final (i, item) in _keys.indexed)
                  CoolListRow(
                    leading: const CoolNavTile(icon: LucideIcons.keyRound),
                    title: _displayTitle(item),
                    subtitle: _displaySubtitle(item),
                    meta: (item.name ?? '').trim().isEmpty
                        ? null
                        : item.fingerprint,
                    trailing: Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: CoolifyTokens.of(context).fgFaint,
                    ),
                    showDivider: i < _keys.length - 1,
                    onTap: () => _openEditor(uuid: item.uuid),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  String _displayTitle(PrivateKey item) {
    final name = (item.name ?? '').trim();
    final fingerprint = (item.fingerprint ?? '').trim();
    final publicKey = (item.publicKey ?? '').trim();
    if (name.isNotEmpty) {
      return name;
    }
    if (fingerprint.isNotEmpty) {
      return fingerprint;
    }
    if (publicKey.isNotEmpty) {
      return publicKey.split('\n').first;
    }
    return 'Unnamed key';
  }

  String _displaySubtitle(PrivateKey item) {
    final description = (item.description ?? '').trim();
    if (description.isNotEmpty) {
      return description;
    }
    return '';
  }
}

class PrivateKeyEditorPage extends StatefulWidget {
  const PrivateKeyEditorPage({super.key, this.uuid});

  final String? uuid;

  bool get isEditing => uuid != null;

  @override
  State<PrivateKeyEditorPage> createState() => _PrivateKeyEditorPageState();
}

class _PrivateKeyEditorPageState extends State<PrivateKeyEditorPage> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _privateKeyController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  String? _error;
  Map<String, String> _initial = const {
    'name': '',
    'description': '',
    'private_key': '',
  };

  String get _title {
    if (!widget.isEditing) return 'Add Private Key';
    final name = _initial['name']!;
    return name.isEmpty ? 'Private Key' : name;
  }

  bool get _isDirty =>
      _nameController.text.trim() != _initial['name'] ||
      _descriptionController.text.trim() != _initial['description'] ||
      _privateKeyController.text.trim() != _initial['private_key'];

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onChanged);
    _descriptionController.addListener(_onChanged);
    _privateKeyController.addListener(_onChanged);
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _privateKeyController.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    if (!widget.isEditing) {
      setState(() => _loading = false);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyScope.of(context).client();
      final key = await api.privateKeys.getPrivateKeyByUuid(widget.uuid!);
      final keyName = key?.name ?? '';
      final keyDescription = key?.description ?? '';
      _initial = {
        'name': keyName,
        'description': keyDescription,
        'private_key': '',
      };
      _nameController.text = keyName;
      _descriptionController.text = keyDescription;
      // Private key is write-only — not pre-populated
    } catch (error) {
      _error = apiErrorMessage(error);
      if (mounted) {
        AppToast.error(
          context,
          apiErrorMessage(error),
          title: 'Could not load private key',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// An older Coolify wants the key again with every change.
  bool get _needsKey =>
      !widget.isEditing ||
      CoolifyScope.of(
        context,
      ).server.requires('PATCH', '/security/keys/{}', 'private_key');

  Future<void> _save() async {
    if (_saving || !_isDirty) return;

    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final privateKey = _privateKeyController.text.trim();

    if (name.isEmpty || (_needsKey && privateKey.isEmpty)) {
      AppToast.error(
        context,
        'Name and private key are required.',
        title: 'Validation failed',
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final api = await CoolifyScope.of(context).client();
      if (widget.isEditing) {
        await api.privateKeys.updatePrivateKey(
          widget.uuid!,
          UpdatePrivateKeyRequest(
            name: name,
            description: description,
            privateKey: privateKey.isEmpty ? null : privateKey,
          ),
        );
      } else {
        await api.privateKeys.createPrivateKey(
          CreatePrivateKeyRequest(
            name: name,
            description: description,
            privateKey: privateKey,
          ),
        );
      }

      if (!mounted) return;
      AppToast.success(
        context,
        widget.isEditing ? 'Private key updated.' : 'Private key created.',
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      AppToast.error(context, apiErrorMessage(error), title: 'Save failed');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return UnsavedChanges(
      isDirty: () => _isDirty,
      child: Scaffold(
        endDrawer: const AppSidebarDrawer(),
        appBar: AppPageHeader(),
        body: SafeArea(
          top: false,
          child: _loading
              ? LoadingStateView(title: _title)
              : _error != null
              ? ErrorStateView(title: _title, message: _error!, onRetry: _load)
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          CoolPageTitle(title: _title),
                          const SizedBox(height: 20),
                          CoolCard(
                            title: 'Key',
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ShadInputFormField(
                                  id: 'name',
                                  controller: _nameController,
                                  label: const Text('Name'),
                                  placeholder: const Text('Private key name'),
                                ),
                                const SizedBox(height: 12),
                                ShadInputFormField(
                                  id: 'description',
                                  controller: _descriptionController,
                                  label: const Text('Description'),
                                  placeholder: const Text('Short description'),
                                  keyboardType: TextInputType.multiline,
                                  minLines: 3,
                                  maxLines: 6,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          CoolCard(
                            title: widget.isEditing
                                ? 'Replace private key'
                                : 'Private key',
                            description: widget.isEditing
                                ? _needsKey
                                      ? 'This version of Coolify needs the key '
                                            'again to save any change.'
                                      : 'Coolify never sends the key back. Leave '
                                            'empty to keep the current one.'
                                : null,
                            child: ShadInputFormField(
                              id: 'private_key',
                              controller: _privateKeyController,
                              placeholder: Text(
                                !_needsKey
                                    ? 'Leave empty to keep unchanged'
                                    : 'Paste the private key',
                              ),
                              style: const TextStyle(
                                fontFamily: CoolifyTokens.fontMono,
                                fontSize: 12,
                              ),
                              maxLines: 12,
                              minLines: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CoolSaveBar(
                      child: ShadButton(
                        enabled: _isDirty && !_saving,
                        onPressed: (!_isDirty || _saving) ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Save'),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
