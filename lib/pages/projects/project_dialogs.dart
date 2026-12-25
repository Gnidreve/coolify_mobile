import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/record_dialog.dart';
import '../../design/coolify_widgets.dart';

/// Renames [project] or changes its description. Resolves to what was done,
/// or null.
class ProjectDialog extends StatefulWidget {
  const ProjectDialog({super.key, required this.project});

  final Project project;

  @override
  State<ProjectDialog> createState() => _ProjectDialogState();
}

class _ProjectDialogState extends State<ProjectDialog> with RecordDialog {
  late final _name = TextEditingController(text: widget.project.displayName);
  late final _description = TextEditingController(
    text: widget.project.descriptionOrEmpty,
  );

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return refuse('Name is required.');
    await submit(
      (api) => api.projects.updateProjectByUuid(
        widget.project.uuid ?? '',
        CreateProjectRequest(name: name, description: _description.text.trim()),
      ),
      'Project saved.',
    );
  }

  @override
  Widget build(BuildContext context) => CoolDialog(
    title: 'Project settings',
    problem: problem,
    actions: [saveButton('Save', _save)],
    children: [
      CoolField(
        label: 'Name',
        child: ShadInput(controller: _name),
      ),
      CoolField(
        label: 'Description',
        child: ShadInput(
          controller: _description,
          placeholder: const Text('Optional'),
        ),
      ),
    ],
  );
}

/// Adds an environment to a project. Resolves to what was done, or null.
class EnvironmentDialog extends StatefulWidget {
  const EnvironmentDialog({super.key, required this.projectUuid});

  final String projectUuid;

  @override
  State<EnvironmentDialog> createState() => _EnvironmentDialogState();
}

class _EnvironmentDialogState extends State<EnvironmentDialog>
    with RecordDialog {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return refuse('Name is required.');
    await submit(
      (api) => api.projects.createEnvironment(
        widget.projectUuid,
        CreateEnvironmentRequest(name: name),
      ),
      'Environment created.',
    );
  }

  @override
  Widget build(BuildContext context) => CoolDialog(
    title: 'New Environment',
    problem: problem,
    actions: [saveButton('Save', _save)],
    children: [
      CoolField(
        label: 'Name',
        child: ShadInput(
          controller: _name,
          autofocus: true,
          placeholder: const Text('staging'),
          onSubmitted: (_) => _save(),
        ),
      ),
    ],
  );
}
