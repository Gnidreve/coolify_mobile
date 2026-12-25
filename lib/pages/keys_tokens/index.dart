import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../components/token_permissions.dart';
import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../core/services/app_toast.dart';
import '../../components/coolify_scope.dart';
import '../../components/coolify_primary_button.dart';
import '../../design/coolify_tokens.dart';
import '../../design/coolify_widgets.dart';
import '../../components/state_views.dart';
import '../../components/draft_save.dart';
import '../../core/utils/draft.dart';
import '../../core/utils/draft_editor.dart';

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

    await _reload();
  }

  /// Without the loading view, so the list stays where it is.
  Future<void> _reload() async {
    try {
      final api = await CoolifyScope.of(context).client();
      final keys =
          await api.privateKeys.listPrivateKeys() ?? const <PrivateKey>[];
      if (!mounted) return;
      setState(() => _keys = keys);
    } catch (error) {
      if (!mounted) return;
      if (_loading) setState(() => _error = apiErrorMessage(error));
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
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => PrivateKeyEditorPage(uuid: uuid)),
    );
    if (mounted) await _reload();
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
  late final _draft = DraftEditor([
    const DraftField('name', DraftType.text, blank: Blank.error, label: 'Name'),
    const DraftField('description', DraftType.text, label: 'Description'),
    // Coolify never sends it back.
    const DraftField(
      'private_key',
      DraftType.text,
      blank: Blank.omit,
      label: 'Private key',
    ),
  ]);

  bool _loading = true;
  String? _error;

  /// As saved, so the title does not follow the keyboard.
  String _savedName = '';

  String get _title => !widget.isEditing
      ? 'Add Private Key'
      : _savedName.isEmpty
      ? 'Private Key'
      : _savedName;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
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
      await _fetch(api);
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

  Future<void> _fetch(CoolifyApi api) async {
    final key = await api.privateKeys.getPrivateKeyByUuid(widget.uuid!);
    if (!mounted) return;
    setState(() => _savedName = key?.name ?? '');
    _draft.report({'name': key?.name, 'description': key?.description});
  }

  /// An older Coolify wants the key again with every change.
  bool get _needsKey =>
      !widget.isEditing ||
      CoolifyScope.of(
        context,
      ).server.requires('PATCH', '/security/keys/{}', 'private_key');

  ChangeSet _changes() {
    final changes = _draft.changeSet(creating: !widget.isEditing);
    return ChangeSet(changes.body, [
      ...changes.errors,
      if (changes.body.isNotEmpty &&
          _needsKey &&
          _draft.text('private_key').trim().isEmpty)
        const DraftError('private_key', 'Private key must not be empty.'),
    ]);
  }

  Future<void> _save() async {
    final outcome = await saveDraft(
      context,
      _draft,
      done: widget.isEditing ? 'Private key updated.' : 'Private key created.',
      changes: _changes,
      send: (api, body) async {
        final name = _draft.text('name').trim();
        final description = _draft.text('description').trim();
        final privateKey = body['private_key'] as String?;
        if (widget.isEditing) {
          await api.privateKeys.updatePrivateKey(
            widget.uuid!,
            UpdatePrivateKeyRequest(
              name: name,
              description: description,
              privateKey: privateKey,
            ),
          );
        } else {
          await api.privateKeys.createPrivateKey(
            CreatePrivateKeyRequest(
              name: name,
              description: description,
              privateKey: privateKey!,
            ),
          );
        }
        return true;
      },
      reload: widget.isEditing ? _fetch : null,
    );
    if (!widget.isEditing && outcome.isSaved && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraftForm(
      draft: _draft,
      builder: (context) => Scaffold(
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
                          const ReadOnlyNotice(),
                          ReadOnlyFields(
                            child: CoolCard(
                              title: 'Key',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ShadInputFormField(
                                    id: 'name',
                                    controller: _draft.controller('name'),
                                    label: const Text('Name'),
                                    placeholder: const Text('Private key name'),
                                  ),
                                  const SizedBox(height: 12),
                                  ShadInputFormField(
                                    id: 'description',
                                    controller: _draft.controller(
                                      'description',
                                    ),
                                    label: const Text('Description'),
                                    placeholder: const Text(
                                      'Short description',
                                    ),
                                    keyboardType: TextInputType.multiline,
                                    minLines: 3,
                                    maxLines: 6,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ReadOnlyFields(
                            child: CoolCard(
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
                                controller: _draft.controller('private_key'),
                                autocorrect: false,
                                enableSuggestions: false,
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
                          ),
                        ],
                      ),
                    ),
                    DraftSaveBar(
                      draft: _draft,
                      onSave: _save,
                      create: widget.isEditing ? null : 'Add key',
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
