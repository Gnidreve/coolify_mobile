import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../core/services/app_toast.dart';
import '../../components/coolify_scope.dart';
import '../../design/coolify_widgets.dart';
import '../../components/unsaved_changes.dart';

class CreateProjectPage extends StatefulWidget {
  const CreateProjectPage({super.key});

  @override
  State<CreateProjectPage> createState() => _CreateProjectPageState();
}

class _CreateProjectPageState extends State<CreateProjectPage> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      AppToast.error(context, 'Name is required.');
      return;
    }

    if (_saving) return;
    setState(() => _saving = true);

    try {
      final api = await CoolifyScope.of(context).client();
      await api.projects.createProject(
        CreateProjectRequest(
          name: name,
          description: _descriptionController.text.trim(),
        ),
      );
      if (!mounted) return;
      AppToast.success(context, 'Project created.');
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        apiErrorMessage(error),
        title: 'Could not create project',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return UnsavedChanges(
      isDirty: () =>
          _nameController.text.trim().isNotEmpty ||
          _descriptionController.text.trim().isNotEmpty,
      child: Scaffold(
        endDrawer: const AppSidebarDrawer(),
        appBar: const AppPageHeader(),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const CoolPageTitle(title: 'New Project'),
                    const SizedBox(height: 20),
                    CoolCard(
                      title: 'Project',
                      description:
                          'A project groups environments such as production '
                          'and staging.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ShadInputFormField(
                            id: 'name',
                            controller: _nameController,
                            label: const Text('Name'),
                            keyboardType: TextInputType.text,
                          ),
                          const SizedBox(height: 12),
                          ShadInputFormField(
                            id: 'description',
                            controller: _descriptionController,
                            label: const Text('Description'),
                            keyboardType: TextInputType.multiline,
                            minLines: 3,
                            maxLines: 6,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              CoolSaveBar(
                child: ShadButton(
                  enabled: !_saving,
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Create project'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
