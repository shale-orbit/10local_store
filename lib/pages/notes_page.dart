import 'package:flutter/material.dart';

import '../data/notes_db.dart';
import '../data/notes_export.dart';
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
  final TextEditingController _searchController = TextEditingController();
  List<Note>? _notes;
  String _keyword = '';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final keyword = _keyword.trim();
    final notes = keyword.isEmpty ? await _db.all() : await _db.search(keyword);
    if (!mounted) return;
    setState(() => _notes = notes);
  }

  void _onKeywordChanged(String value) {
    setState(() => _keyword = value);
    _reload();
  }

  /// 把全部备忘录导出为 JSON 文件，路径通过 SnackBar 告知。
  Future<void> _exportJson() async {
    final notes = await _db.all();
    final file = await exportNotesToFile(notes);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已导出 ${notes.length} 条到 ${file.path}')),
    );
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
      appBar: AppBar(
        title: const Text('备忘录'),
        actions: [
          IconButton(
            tooltip: '导出JSON',
            icon: const Icon(Icons.file_download_outlined),
            onPressed: _exportJson,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onKeywordChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: '按关键词搜索标题或正文',
                isDense: true,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _keyword.isEmpty
                    ? null
                    : IconButton(
                        tooltip: '清空搜索',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onKeywordChanged('');
                        },
                      ),
              ),
            ),
          ),
          Expanded(child: _buildList(notes)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: '新建备忘录',
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList(List<Note>? notes) {
    if (notes == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final keyword = _keyword.trim();
    if (notes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            keyword.isEmpty
                ? '还没有备忘录，点右下角 + 新建一条吧'
                : '没有找到包含「$keyword」的备忘录',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return ListTile(
          leading: Icon(
            note.pinned ? Icons.push_pin : Icons.note_outlined,
            color: note.pinned ? Theme.of(context).colorScheme.primary : null,
          ),
          title: Text(
            note.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: note.pinned ? FontWeight.bold : FontWeight.normal,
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
                  note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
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
    );
  }
}
