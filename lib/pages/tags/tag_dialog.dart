import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/coolify_api.dart';
import '../../components/record_dialog.dart';
import '../../design/coolify_widgets.dart';

/// Adds a tag, or renames [tag]. Resolves to what was done, or null.
class TagDialog extends StatefulWidget {
  const TagDialog({super.key, this.tag});

  final ResourceTag? tag;

  @override
  State<TagDialog> createState() => _TagDialogState();
}

class _TagDialogState extends State<TagDialog> with RecordDialog {
  late final _name = TextEditingController(text: widget.tag?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // As Coolify stores it.
    final name = _name.text.trim().toLowerCase();
    if (name.length < 2) {
      refuse('The name needs at least 2 characters.');
      return;
    }
    final tag = widget.tag;
    if (name == tag?.name) {
      Navigator.of(context).pop();
      return;
    }
    await submit(
      (api) =>
          tag == null ? api.createTag(name) : api.renameTag(tag.uuid, name),
      tag == null ? '$name added.' : 'Renamed to $name.',
    );
  }

  @override
  Widget build(BuildContext context) => CoolMenuDialog(
    title: widget.tag == null ? 'New tag' : 'Rename tag',
    maxWidth: 440,
    footer: footer(
      label: widget.tag == null ? 'Add tag' : 'Save',
      onSave: _save,
    ),
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
        child: ShadInputFormField(
          id: 'tag_name',
          controller: _name,
          label: const Text('Name'),
          placeholder: const Text('production'),
          autocorrect: false,
          enableSuggestions: false,
        ),
      ),
    ],
  );
}
