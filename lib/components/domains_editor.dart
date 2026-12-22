/// The domains of an application: a summary field that opens a dialog with
/// one row per domain, as Coolify's Domains page. The API takes and returns
/// them as one comma separated string (`domains` / `fqdn`).
library;

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';

/// The domains in Coolify's comma separated [value], without blanks.
List<String> parseDomains(String value) => value
    .split(',')
    .map((domain) => domain.trim())
    .where((domain) => domain.isNotEmpty)
    .toList();

/// [domains] as the comma separated string the API takes.
String joinDomains(Iterable<String> domains) => domains.join(',');

/// The result of [normalizeDomain]: a URL Coolify accepts, or why not.
typedef DomainCheck = ({String? url, String? error});

final _hostPattern = RegExp(
  r'^(\*\.)?[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)*$',
);

/// Turns what the user typed into a URL as Coolify stores it.
///
/// Coolify only takes http and https URLs; a bare host gets `https://`, as
/// its own domain input defaults to https.
DomainCheck normalizeDomain(String input) {
  var text = input.trim();
  if (text.isEmpty) return (url: null, error: 'Enter a domain.');
  if (text.contains(',') || text.contains(RegExp(r'\s'))) {
    return (url: null, error: 'Add one domain at a time.');
  }
  final schemeMatch = RegExp(r'^([a-zA-Z][a-zA-Z0-9+.-]*)://').firstMatch(text);
  if (schemeMatch == null) {
    text = 'https://$text';
  } else {
    final scheme = schemeMatch.group(1)!.toLowerCase();
    if (scheme != 'http' && scheme != 'https') {
      return (url: null, error: 'Only http:// and https:// are supported.');
    }
  }
  final uri = Uri.tryParse(text);
  if (uri == null || uri.host.isEmpty || !_hostPattern.hasMatch(uri.host)) {
    return (url: null, error: 'This is not a valid domain.');
  }
  if (uri.hasPort && (uri.port < 1 || uri.port > 65535)) {
    return (url: null, error: 'The port must be between 1 and 65535.');
  }
  if (uri.query.isNotEmpty || uri.fragment.isNotEmpty) {
    return (url: null, error: 'Leave out ? and # parts.');
  }
  final port = uri.hasPort ? ':${uri.port}' : '';
  final path = uri.path == '/' ? '' : uri.path;
  return (url: '${uri.scheme}://${uri.host}$port$path', error: null);
}

/// Opens the domains dialog; resolves to the new list, or null on cancel.
Future<List<String>?> showDomainsEditor(
  BuildContext context, {
  required List<String> domains,
  String title = 'Domains',
}) => showDialog<List<String>>(
  context: context,
  builder: (_) => DomainsEditorDialog(domains: domains, title: title),
);

/// The form field: the primary domain and how many more, as the "Public
/// access" row on Coolify's General page. A tap opens [DomainsEditorDialog].
class DomainsField extends StatelessWidget {
  const DomainsField({
    super.key,
    required this.value,
    required this.onChanged,
    this.id = 'domains',
    this.label = 'Domains',
    this.dialogTitle = 'Domains',
    this.enabled = true,
    this.dirty = false,
    this.emptyHint = 'Make this application available from a URL',
    this.disabledHint,
  });

  /// Comma separated, as the API has it.
  final String value;
  final ValueChanged<String> onChanged;
  final String id;
  final String label;
  final String dialogTitle;
  final bool enabled;

  /// Changed but not saved yet.
  final bool dirty;
  final String emptyHint;

  /// Shown in place of the summary when not [enabled].
  final String? disabledHint;

  Future<void> _open(BuildContext context) async {
    final result = await showDomainsEditor(
      context,
      domains: parseDomains(value),
      title: dialogTitle,
    );
    if (result != null) onChanged(joinDomains(result));
  }

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final domains = parseDomains(value);
    final more = domains.length - 1;
    final title = domains.isEmpty ? 'No domain configured' : domains.first;
    final subtitle = !enabled && disabledHint != null
        ? disabledHint!
        : domains.isEmpty
        ? emptyHint
        : more > 0
        ? '+$more more ${more == 1 ? 'domain' : 'domains'}'
        : 'Tap to add or remove domains';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: CoolFieldLabel(label)),
            if (dirty)
              Text(
                'Not saved',
                style: TextStyle(fontSize: 12, color: t.warning),
              ),
          ],
        ),
        const SizedBox(height: 8),
        // Inset as far as ShadInputFormField insets its box from the label.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
            color: t.controlBg,
            shape: RoundedRectangleBorder(
              borderRadius: CoolifyTokens.radiusControl,
              side: BorderSide(color: t.controlBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: Key('$id-field'),
              onTap: enabled ? () => _open(context) : null,
              highlightColor: t.hover.withValues(alpha: 0.5),
              splashColor: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: t.wellBg,
                        borderRadius: CoolifyTokens.radiusControl,
                      ),
                      child: Icon(LucideIcons.globe, size: 16, color: t.fgDim),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: domains.isEmpty ? t.fgDim : t.fg,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: t.fgFaint),
                          ),
                        ],
                      ),
                    ),
                    if (enabled) ...[
                      const SizedBox(width: 8),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 16,
                        color: t.fgFaint,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One row per domain with a remove button, and an input to add one.
/// Nothing is sent to the server here: Apply hands the list back.
class DomainsEditorDialog extends StatefulWidget {
  const DomainsEditorDialog({
    super.key,
    required this.domains,
    this.title = 'Domains',
  });

  final List<String> domains;
  final String title;

  @override
  State<DomainsEditorDialog> createState() => _DomainsEditorDialogState();
}

class _DomainsEditorDialogState extends State<DomainsEditorDialog> {
  late final List<String> _domains = [...widget.domains];
  final _input = TextEditingController();
  final _focus = FocusNode();
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Adds what is in the input; false when it is not a domain Coolify takes.
  bool _add() {
    final check = normalizeDomain(_input.text);
    final url = check.url;
    if (url == null) {
      setState(() => _error = check.error);
      return false;
    }
    if (_domains.any((d) => d.toLowerCase() == url.toLowerCase())) {
      setState(() => _error = 'This domain is already in the list.');
      return false;
    }
    setState(() {
      _domains.add(url);
      _error = null;
      _input.clear();
    });
    return true;
  }

  void _apply() {
    // A domain typed but not added yet is what the user means to keep.
    if (_input.text.trim().isNotEmpty && !_add()) return;
    Navigator.of(context).pop(_domains);
  }

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return CoolMenuDialog(
      title: widget.title,
      maxWidth: 440,
      trailing: Text(
        '${_domains.length}',
        style: TextStyle(fontSize: 13, color: t.fgFaint),
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ShadInput(
                    key: const Key('domain-input'),
                    controller: _input,
                    focusNode: _focus,
                    placeholder: const Text('app.example.com'),
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    onSubmitted: (_) {
                      if (_add()) _focus.requestFocus();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ShadButton.outline(
                  key: const Key('domain-add'),
                  onPressed: _add,
                  leading: const Icon(LucideIcons.plus, size: 16),
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _error ?? 'Without a scheme, https:// is used.',
              style: TextStyle(
                fontSize: 12,
                color: _error != null ? t.error : t.fgFaint,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ShadButton.ghost(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ShadButton(
                  key: const Key('domains-apply'),
                  onPressed: _apply,
                  child: const Text('Apply'),
                ),
              ],
            ),
          ],
        ),
      ),
      children: [
        if (_domains.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
            child: Column(
              children: [
                Icon(LucideIcons.globe, size: 20, color: t.fgFaint),
                const SizedBox(height: 8),
                Text(
                  'No domains configured',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: t.fg,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Add the first one below.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: t.fgFaint),
                ),
              ],
            ),
          )
        else
          for (final (i, domain) in _domains.indexed)
            _DomainRow(
              key: ValueKey('domain-row-$domain'),
              domain: domain,
              primary: i == 0,
              onRemove: () => setState(() => _domains.removeAt(i)),
            ),
      ],
    );
  }
}

class _DomainRow extends StatelessWidget {
  const _DomainRow({
    super.key,
    required this.domain,
    required this.primary,
    required this.onRemove,
  });

  final String domain;
  final bool primary;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    final split = domain.indexOf('://');
    final scheme = split < 0 ? '' : domain.substring(0, split + 3);
    final rest = split < 0 ? domain : domain.substring(split + 3);
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.fromLTRB(10, 4, 2, 4),
      child: Row(
        children: [
          Icon(
            scheme == 'http://' ? LucideIcons.lockOpen : LucideIcons.lock,
            size: 15,
            color: t.fgFaint,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: scheme,
                        style: TextStyle(color: t.fgFaint),
                      ),
                      TextSpan(text: rest),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: CoolifyTokens.fontMono,
                    color: t.fg,
                  ),
                ),
                if (primary) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Primary',
                    style: TextStyle(fontSize: 11, color: t.fgFaint),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove $domain',
            onPressed: onRemove,
            icon: Icon(LucideIcons.trash2, size: 16, color: t.fgDim),
          ),
        ],
      ),
    );
  }
}
