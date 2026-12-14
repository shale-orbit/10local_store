import 'package:flutter/material.dart';

import '../data/notes_db.dart';
import '../models/note.dart';
import 'note_edit_page.dart';

/// 备忘录列表页：置顶优先、按更新时间倒序。
/// 新增（右下角 FAB）、编辑（点击列表项）、删除（删除按钮）、置顶切换。
class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final NotesDb _db = NotesDb.instance;
  List<Note>? _notes;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final notes = await _db.all();
    if (!mounted) return;
    setState(() => _notes = notes);
  }

  Future<void> _openEditor({Note? note}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => NoteEditPage(note: note)),
    );
    if (saved == true) {
      await _reload();
    }
  }

  Future<void> _togglePin(Note note) async {
    await _db.update(
      note.copyWith(pinned: !note.pinned, updatedAt: note.updatedAt),
    );
    await _reload();
  }

  Future<void> _confirmDelete(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除备忘录'),
        content: Text('确定删除「${note.title}」吗？该操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true && note.id != null) {
      await _db.delete(note.id!);
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final notes = _notes;
    return Scaffold(
      appBar: AppBar(title: const Text('备忘录')),
      body: notes == null
          ? const Center(child: CircularProgressIndicator())
          : notes.isEmpty
          ? const Center(child: Text('还没有备忘录，点右下角 + 新建一条吧'))
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return ListTile(
                  leading: Icon(
                    note.pinned ? Icons.push_pin : Icons.note_outlined,
                    color: note.pinned
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  title: Text(
                    note.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: note.pinned
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    note.body.isEmpty ? '（无正文）' : note.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: note.pinned ? '取消置顶' : '置顶',
                        icon: Icon(
                          note.pinned
                              ? Icons.push_pin
                              : Icons.push_pin_outlined,
                        ),
                        onPressed: () => _togglePin(note),
                      ),
                      IconButton(
                        tooltip: '删除',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(note),
                      ),
                    ],
                  ),
                  onTap: () => _openEditor(note: note),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        tooltip: '新建备忘录',
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
