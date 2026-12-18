import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Coolify's primary action color, as in the web UI's "New ..." buttons.
const coolifyPurple = Color(0xFF6B16ED);

/// The purple "+ New ..." button used at the top of the list pages.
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
    return ShadButton(
      onPressed: onPressed,
      backgroundColor: coolifyPurple,
      hoverBackgroundColor: coolifyPurple.withValues(alpha: 0.9),
      foregroundColor: Colors.white,
      leading: const Icon(LucideIcons.plus, size: 18),
      child: Text(label),
    );
  }
}
