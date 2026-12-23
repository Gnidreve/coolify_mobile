import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design/coolify_widgets.dart';
import 'app_page_header.dart';
import 'app_sidebar_drawer.dart';

/// In place of a list that could not be loaded.
class RecordListError extends StatelessWidget {
  const RecordListError({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => CoolEmptyState(
    icon: LucideIcons.triangleAlert,
    title: title,
    description: message,
    action: ShadButton.outline(
      size: ShadButtonSize.sm,
      onPressed: onRetry,
      child: const Text('Retry'),
    ),
  );
}

/// Shaped like the rows that will replace it.
class RecordListSkeleton extends StatelessWidget {
  const RecordListSkeleton({super.key, this.rows = 3});

  final int rows;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < rows; i++)
        const SizedBox(
          height: 56,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CoolSkeleton(width: 160, height: 13),
                  SizedBox(height: 6),
                  CoolSkeleton(width: 96, height: 10),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

/// One section of a resource as a page of its own.
class ResourceSectionPage extends StatelessWidget {
  const ResourceSectionPage({
    super.key,
    required this.title,
    required this.child,
    this.parentCrumbs = const [],
  });

  final String title;
  final Widget child;
  final List<String> parentCrumbs;

  @override
  Widget build(BuildContext context) => Scaffold(
    endDrawer: const AppSidebarDrawer(),
    appBar: const AppPageHeader(),
    body: SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CoolPageTitle(title: title),
          const SizedBox(height: 20),
          child,
        ],
      ),
    ),
  );
}
