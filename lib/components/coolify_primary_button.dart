import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design/coolify_tokens.dart';
import 'token_permissions.dart';

/// Coolify's accent; prefer [CoolifyTokens.accent].
const coolifyPurple = CoolifyTokens.accent;

/// The primary "+ New ..." button at the top of the list pages. The purple
/// gradient and its bottom edge come from the theme's primary button.
class CoolifyPrimaryButton extends StatelessWidget {
  const CoolifyPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return NeedsPermission.write(
      child: ShadButton(
        onPressed: onPressed,
        leading: const Icon(LucideIcons.plus, size: 16),
        child: Text(label),
      ),
    );
  }
}
