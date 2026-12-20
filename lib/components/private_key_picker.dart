import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../api/coolify_api.dart';
import '../core/services/coolify_client_service.dart';
import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';

/// Picks a private key in a dialog. The keys are fetched when it opens.
/// Returns the picked key, or null when dismissed.
Future<PrivateKey?> showPrivateKeyPicker(
  BuildContext context, {
  String? selectedUuid,
}) {
  return showDialog<PrivateKey>(
    context: context,
    barrierColor: Colors.black54,
    builder: (context) => PrivateKeyPicker(selectedUuid: selectedUuid),
  );
}

class PrivateKeyPicker extends StatefulWidget {
  const PrivateKeyPicker({super.key, this.selectedUuid});

  final String? selectedUuid;

  @override
  State<PrivateKeyPicker> createState() => _PrivateKeyPickerState();
}

class _PrivateKeyPickerState extends State<PrivateKeyPicker> {
  List<PrivateKey>? _keys;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _keys = null;
      _error = null;
    });
    try {
      final api = await CoolifyClientService.createClient();
      final keys = await api.privateKeys.listPrivateKeys() ?? const [];
      if (mounted) setState(() => _keys = keys);
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final keys = _keys;
    final error = _error;
    return CoolMenuDialog(
      title: 'Select a private key',
      children: [
        if (error != null)
          _Message(
            icon: LucideIcons.triangleAlert,
            title: 'Could not load keys',
            description: error,
            action: ShadButton.outline(
              size: ShadButtonSize.sm,
              onPressed: _load,
              child: const Text('Retry'),
            ),
          )
        else if (keys == null)
          // Shaped like the rows that will replace them.
          for (var i = 0; i < 3; i++) const _KeySkeletonRow()
        else if (keys.isEmpty)
          const _Message(
            icon: LucideIcons.keyRound,
            title: 'No private keys',
            description: 'Add a key under Keys & Tokens first.',
          )
        else
          for (final key in keys)
            CoolMenuOption(
              icon: LucideIcons.keyRound,
              label: (key.name ?? '').isNotEmpty ? key.name! : 'Unnamed key',
              subtitle: key.fingerprint,
              selected: key.uuid != null && key.uuid == widget.selectedUuid,
              onTap: () => Navigator.of(context).pop(key),
            ),
      ],
    );
  }
}

/// A loading row with the layout of a [CoolMenuOption] with a subtitle.
class _KeySkeletonRow extends StatelessWidget {
  const _KeySkeletonRow();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 54,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            CoolSkeleton(width: 16, height: 16),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CoolSkeleton(width: 128, height: 13),
                  SizedBox(height: 6),
                  CoolSkeleton(width: 200, height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.description,
    this.action,
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      child: Column(
        children: [
          Icon(icon, size: 20, color: t.fgFaint),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: t.fg,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: t.fgFaint),
          ),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    );
  }
}
