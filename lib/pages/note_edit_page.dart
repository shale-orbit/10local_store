import 'package:flutter/material.dart';

import '../data/notes_db.dart';
import '../models/note.dart';

/// 新增 / 编辑备忘录共用的表单页。
/// 标题必填（复用第8课表单校验），正文可多行。
class NoteEditPage extends StatefulWidget {
  const NoteEditPage({super.key, this.note});

  final Note? note;

  @override
  State<NoteEditPage> createState() => _NoteEditPageState();
}

class _NoteEditPageState extends State<NoteEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  bool _saving = false;

  bool get _isEdit => widget.note != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _bodyController = TextEditingController(text: widget.note?.body ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_saving) return;
    setState(() => _saving = true);

    final now = DateTime.now();
    final note = Note(
      id: widget.note?.id,
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
      pinned: widget.note?.pinned ?? false,
      updatedAt: now,
    );

    final db = NotesDb.instance;
    if (_isEdit) {
      await db.update(note);
    } else {
      await db.insert(note);
    }

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? '编辑备忘录' : '新建备忘录'),
        actions: [
          IconButton(
            tooltip: '保存',
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.check),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              autofocus: !_isEdit,
              maxLength: 50,
              decoration: const InputDecoration(
                labelText: '标题',
                hintText: '必填，最多 50 字',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '标题不能为空';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bodyController,
              minLines: 6,
              maxLines: 12,
              decoration: const InputDecoration(
                labelText: '正文',
                hintText: '选填',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_isEdit ? '保存修改' : '保存'),
            ),
          ],
        ),
      ),
    );
  }
}
