import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/note.dart';

/// notes 表的本地数据库访问层。
/// 全部 API 都是 Future，调用处必须 await，否则拿到的是 Future 而不是结果。
class NotesDb {
  NotesDb._();

  static final NotesDb instance = NotesDb._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    return openDatabase(
      join(await getDatabasesPath(), 'notes.db'),
      version: 1,
      onCreate: (db, v) => db.execute(
        'CREATE TABLE notes('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'title TEXT NOT NULL, '
        'body TEXT, '
        'pinned INT DEFAULT 0, '
        'updatedAt TEXT)',
      ),
    );
  }

  /// 全部备忘录：置顶优先，其余按更新时间倒序。
  Future<List<Note>> all() async {
    final db = await database;
    final rows = await db.query(
      'notes',
      orderBy: 'pinned DESC, updatedAt DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  /// 关键词搜索：标题或正文包含关键词。
  /// 条件用参数化 where/whereArgs，用户输入只是值，不会变成 SQL 代码。
  Future<List<Note>> search(String keyword) async {
    final db = await database;
    final pattern = '%$keyword%';
    final rows = await db.query(
      'notes',
      where: 'title LIKE ? OR body LIKE ?',
      whereArgs: [pattern, pattern],
      orderBy: 'pinned DESC, updatedAt DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<int> insert(Note note) async {
    final db = await database;
    return db.insert('notes', note.toMap());
  }

  Future<int> update(Note note) async {
    final db = await database;
    return db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
