import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../core/services/app_toast.dart';
import '../../core/services/coolify_client_service.dart';
import '../../components/state_views.dart';
import '../../design/coolify_widgets.dart';

class ApplicationLogsPage extends StatefulWidget {
  const ApplicationLogsPage({
    super.key,
    required this.applicationUuid,
    required this.applicationName,
  });

  final String applicationUuid;
  final String applicationName;

  @override
  State<ApplicationLogsPage> createState() => _ApplicationLogsPageState();
}

class _ApplicationLogsPageState extends State<ApplicationLogsPage> {
  bool _loading = true;
  String? _error;
  String _logs = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await CoolifyClientService.createClient();
      final response = await api.applications.getApplicationLogsByUuid(
        widget.applicationUuid,
        lines: '500',
      );
      if (!mounted) return;
      setState(() => _logs = response?.logs ?? '');
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error));
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not load logs',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingStateView();
    if (_error != null) {
      return ErrorStateView(message: _error!, onRetry: _load);
    }

    final lineCount = _logs.isEmpty ? 0 : '\n'.allMatches(_logs).length + 1;

    return CoolLogView(
      title: lineCount == 0
          ? 'Runtime logs'
          : 'Runtime logs · $lineCount lines',
      text: _logs,
      maxHeight: 520,
      startAtEnd: true,
      actions: [
        ShadButton.ghost(
          size: ShadButtonSize.sm,
          enabled: _logs.isNotEmpty,
          onPressed: _logs.isEmpty
              ? null
              : () async {
                  await Clipboard.setData(ClipboardData(text: _logs));
                  if (context.mounted) {
                    AppToast.success(context, 'Logs copied to the clipboard.');
                  }
                },
          child: const Icon(LucideIcons.copy, size: 15),
        ),
        ShadButton.ghost(
          size: ShadButtonSize.sm,
          onPressed: _load,
          child: const Icon(LucideIcons.refreshCw, size: 15),
        ),
      ],
    );
  }
}
