/// What the app shows where the API token may not do something: the action
/// stays visible but locked, and says which permission is missing.
library;

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/credentials_service.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';
import 'browser_link_row.dart';
import 'coolify_scope.dart';
import 'record_dialog.dart';

const _write = [TokenPermission.write];

/// "delete", or "write and deploy".
String _names(List<TokenPermission> permissions) =>
    permissions.map((permission) => permission.value).join(' and ');

/// "the delete permission", or "the write and deploy permissions".
String _named(List<TokenPermission> permissions) =>
    'the ${_names(permissions)} '
    'permission${permissions.length == 1 ? '' : 's'}';

/// Rebuilds with the permissions of [needs] that the token lacks. A Coolify
/// that does not tell the permissions counts as allowing everything: it still
/// refuses the request itself.
class _Missing extends StatelessWidget {
  const _Missing({required this.needs, required this.builder});

  final List<TokenPermission> needs;
  final Widget Function(BuildContext context, List<TokenPermission> missing)
  builder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: CoolifyScope.of(context).token,
    builder: (context, token, _) => builder(context, [
      if (token != null)
        for (final permission in needs)
          if (!token.can(permission)) permission,
    ]),
  );
}

/// Says which permission is missing and where to add it.
Future<void> showMissingPermission(
  BuildContext context,
  List<TokenPermission> missing,
) => showDialog<void>(
  context: context,
  builder: (context) => CoolDialog(
    title: 'Permission missing',
    actions: [
      ShadButton.outline(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Close'),
      ),
      ShadButton(
        onPressed: () => _openApiTokens(context),
        child: const Text('Open API tokens'),
      ),
    ],
    children: [
      Text(
        'This needs ${_named(missing)}, which your API '
        'token does not have. Edit the token in Coolify and come back; you do '
        'not have to log in again.',
        style: TextStyle(
          fontSize: 14,
          height: 1.45,
          color: CoolifyTokens.of(context).fgDim,
        ),
      ),
    ],
  ),
);

/// A button or row that needs a permission. Without it, it is greyed out with
/// a lock, and a tap explains why.
class NeedsPermission extends StatelessWidget {
  const NeedsPermission(this.needs, {super.key, required this.child})
    : _isRow = false,
      _inset = -3;

  const NeedsPermission.write({super.key, required this.child})
    : needs = _write,
      _isRow = false,
      _inset = -3;

  /// For an icon button, whose icon is far from its edges.
  const NeedsPermission.icon(this.needs, {super.key, required this.child})
    : _isRow = false,
      _inset = 5;

  /// For a full-width row: the lock is at its end instead of on its corner.
  const NeedsPermission.row(this.needs, {super.key, required this.child})
    : _isRow = true,
      _inset = 0;

  final List<TokenPermission> needs;
  final Widget child;
  final bool _isRow;
  final double _inset;

  @override
  Widget build(BuildContext context) => _Missing(
    needs: needs,
    builder: (context, missing) {
      if (missing.isEmpty) return child;
      final t = CoolifyTokens.of(context);
      return Semantics(
        button: true,
        hint: 'Locked, needs ${_named(missing)}',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showMissingPermission(context, missing),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AbsorbPointer(
                child: ExcludeFocus(
                  child: Opacity(opacity: 0.45, child: child),
                ),
              ),
              if (_isRow)
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 14,
                  child: Icon(LucideIcons.lock, size: 14, color: t.fgFaint),
                )
              else
                Positioned(
                  top: _inset,
                  right: _inset,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: t.cardBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: t.cardBorder),
                    ),
                    child: Icon(LucideIcons.lock, size: 10, color: t.fgDim),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// An area that cannot even be loaded without a permission.
class NeedsPermissionArea extends StatelessWidget {
  const NeedsPermissionArea(
    this.needs, {
    super.key,
    required this.title,
    required this.child,
  });

  final List<TokenPermission> needs;

  /// What is locked, e.g. "Logs are locked".
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => _Missing(
    needs: needs,
    builder: (context, missing) => missing.isEmpty
        ? child
        : CoolCard(
            child: CoolEmptyState(
              icon: LucideIcons.lock,
              title: title,
              description: 'Your API token does not have ${_named(missing)}.',
              action: ShadButton.outline(
                size: ShadButtonSize.sm,
                onPressed: () => showMissingPermission(context, missing),
                child: const Text('How to unlock'),
              ),
            ),
          ),
  );
}

/// Above a form that the token may not save.
class ReadOnlyNotice extends StatelessWidget {
  const ReadOnlyNotice({super.key});

  @override
  Widget build(BuildContext context) => _Missing(
    needs: _write,
    builder: (context, missing) => missing.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: CoolCard(
              flush: true,
              child: CoolListRow(
                leading: Icon(
                  LucideIcons.lock,
                  size: 16,
                  color: CoolifyTokens.of(context).fgDim,
                ),
                title: 'Read-only',
                subtitle: 'Your API token has no write permission.',
                trailing: Icon(
                  LucideIcons.chevronRight,
                  size: 16,
                  color: CoolifyTokens.of(context).fgFaint,
                ),
                showDivider: false,
                onTap: () => showMissingPermission(context, missing),
              ),
            ),
          ),
  );
}

/// The fields of a form, not editable without the write permission. Goes with
/// a [ReadOnlyNotice].
class ReadOnlyFields extends StatelessWidget {
  const ReadOnlyFields({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _Missing(
    needs: _write,
    // The same tree either way, so the fields keep their state.
    builder: (context, missing) => AbsorbPointer(
      absorbing: missing.isNotEmpty,
      child: ExcludeFocus(
        excluding: missing.isNotEmpty,
        child: Opacity(opacity: missing.isEmpty ? 1 : 0.65, child: child),
      ),
    ),
  );
}

Future<void> _openApiTokens(BuildContext context) async {
  final baseUrl = await CredentialsService.instance.getBaseUrl();
  if (!context.mounted) return;
  await openInBrowser(context, '$baseUrl/security/api-tokens');
}

/// A row that opens what the token of the connection may do. Empty where
/// Coolify does not tell.
class TokenPermissionsRow extends StatelessWidget {
  const TokenPermissionsRow({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: CoolifyScope.of(context).token,
    builder: (context, token, _) {
      if (token == null) return const SizedBox.shrink();
      final t = CoolifyTokens.of(context);
      return CoolListRow(
        leading: Icon(LucideIcons.keyRound, size: 18, color: t.fgDim),
        title: 'API token',
        subtitle: 'What this app may do in Coolify.',
        trailing: Icon(LucideIcons.chevronRight, size: 16, color: t.fgFaint),
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => _TokenDialog(token),
        ),
      );
    },
  );
}

/// The name of [token], and that it only covers a part of the team.
String tokenSummary(ApiToken token) => token.isLimited
    ? '${token.name}, limited to some projects, environments or resources'
    : token.name;

class _TokenDialog extends StatelessWidget {
  const _TokenDialog(this.token);

  final ApiToken token;

  @override
  Widget build(BuildContext context) => CoolDialog(
    title: 'API token',
    subtitle: tokenSummary(token),
    actions: const [ChangeTokenButton()],
    children: [TokenPermissionsList(token)],
  );
}

/// Opens the page in Coolify where the token can get other permissions.
class ChangeTokenButton extends StatelessWidget {
  const ChangeTokenButton({super.key});

  @override
  Widget build(BuildContext context) => ShadButton.outline(
    onPressed: () => _openApiTokens(context),
    leading: const Icon(LucideIcons.externalLink, size: 14),
    child: const Text('Change in Coolify'),
  );
}

/// Every permission, with a check or a lock.
class TokenPermissionsList extends StatelessWidget {
  const TokenPermissionsList(this.token, {super.key});

  final ApiToken token;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      for (final permission in TokenPermission.values)
        _row(context, permission, token.can(permission)),
    ],
  );

  Widget _row(BuildContext context, TokenPermission permission, bool granted) {
    final t = CoolifyTokens.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                permission.value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: granted ? t.fg : t.fgFaint,
                ),
              ),
              HintText(permission.description),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Icon(
          granted ? LucideIcons.check : LucideIcons.lock,
          size: 16,
          color: granted ? t.success : t.fgFaint,
          semanticLabel: granted ? 'Granted' : 'Missing',
        ),
      ],
    );
  }
}
