import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design/coolify_tokens.dart';
import '../design/coolify_widgets.dart';

/// Keeps the page's [title] in place while its content is not there.
class _Titled extends StatelessWidget {
  const _Titled({required this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) => title == null
      ? child
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: CoolPageTitle(title: title!),
            ),
            Expanded(child: child),
          ],
        );
}

class LoadingStateView extends StatelessWidget {
  const LoadingStateView({super.key, this.title});

  /// The page's title, for a state that fills the whole page.
  final String? title;

  @override
  Widget build(BuildContext context) {
    return _Titled(
      title: title,
      child: const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: CoolifyTokens.accentLight,
          ),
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
    this.title,
  });

  final String message;
  final VoidCallback onRetry;

  /// The page's title, for a state that fills the whole page.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final t = CoolifyTokens.of(context);
    return _Titled(
      title: title,
      child: Center(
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
    return Center(
      child: CoolEmptyState(title: label, icon: icon),
    );
  }
}
