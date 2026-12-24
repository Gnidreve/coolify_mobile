import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/app_page_header.dart';
import '../../components/app_sidebar_drawer.dart';
import '../../design/coolify_widgets.dart';
import '../../components/draft_save.dart';
import '../../core/utils/draft.dart';
import '../../core/utils/draft_editor.dart';

class CreateProjectPage extends StatefulWidget {
  const CreateProjectPage({super.key});

  @override
  State<CreateProjectPage> createState() => _CreateProjectPageState();
}

class _CreateProjectPageState extends State<CreateProjectPage> {
  final _draft = DraftEditor(const [
    DraftField('name', DraftType.text, blank: Blank.error, label: 'Name'),
    DraftField('description', DraftType.text, label: 'Description'),
  ]);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final outcome = await saveDraft(
      context,
      _draft,
      done: 'Project created.',
      failed: 'Could not create project',
      changes: () => _draft.changeSet(creating: true),
      send: (api, body) async {
        await api.projects.createProject(
          CreateProjectRequest(
            name: body['name'] as String,
            description: body['description'] as String? ?? '',
          ),
        );
        return true;
      },
    );
    if (outcome.isSaved && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return DraftForm(
      draft: _draft,
      builder: (context) => Scaffold(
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
                            controller: _draft.controller('name'),
                            label: const Text('Name'),
                            keyboardType: TextInputType.text,
                          ),
                          const SizedBox(height: 12),
                          ShadInputFormField(
                            id: 'description',
                            controller: _draft.controller('description'),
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
              DraftSaveBar(
                draft: _draft,
                onSave: _save,
                create: 'Create project',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
