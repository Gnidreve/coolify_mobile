import 'package:flutter/material.dart';

import '../api/coolify_api.dart';
import '../design/coolify_widgets.dart';
import 'coolify_scope.dart';
import 'record_list.dart';

/// Loads something from the instance and shows it: a skeleton first, and a
/// way to retry when it failed. A [GlobalKey] of its state can reload it.
class RecordLoader<T> extends StatefulWidget {
  const RecordLoader({
    super.key,
    required this.load,
    required this.errorTitle,
    required this.builder,
  });

  final Future<T> Function(CoolifyApi api) load;
  final String errorTitle;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<RecordLoader<T>> createState() => RecordLoaderState<T>();
}

class RecordLoaderState<T> extends State<RecordLoader<T>> {
  T? _value;
  String? _error;

  @override
  void initState() {
    super.initState();
    reload();
  }

  /// What is shown stays until the answer is there.
  Future<void> reload() async {
    if (_error != null) setState(() => _error = null);
    try {
      final value = await widget.load(await CoolifyScope.of(context).client());
      if (mounted) setState(() => _value = value);
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      return CoolCard(
        flush: true,
        child: RecordListError(
          title: widget.errorTitle,
          message: error,
          onRetry: reload,
        ),
      );
    }
    if (_value case final value?) return widget.builder(context, value);
    return const CoolCard(flush: true, child: RecordListSkeleton());
  }
}
