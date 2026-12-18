import 'package:flutter/material.dart';

import '../design/coolify_widgets.dart';

/// A page title with an optional summary and action; see [CoolPageTitle].
class PageTitleBar extends StatelessWidget {
  const PageTitleBar({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) =>
      CoolPageTitle(title: title, summary: subtitle, trailing: trailing);
}
