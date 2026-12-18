import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';

class LoadingStateView extends StatelessWidget {
  const LoadingStateView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: CoolifyTokens.accentLight,
        ),
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return Center(
      child: CoolEmptyState(
        title: 'Something went wrong',
        description: message,
        icon: LucideIcons.circleAlert,
        iconColor: t.error,
        action: ShadButton.outline(
          onPressed: onRetry,
          leading: const Icon(LucideIcons.rotateCw, size: 14),
          child: const Text('Retry'),
        ),
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Center(child: CoolEmptyState(title: label, icon: icon));
  }
}
