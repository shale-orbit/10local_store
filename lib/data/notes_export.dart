import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/note.dart';

/// 导出文件名，落在应用私有文档目录（getApplicationDocumentsDirectory）。
const String exportFileName = 'notes_export.json';

/// 把全部备忘录写成 JSON 快照文件。
/// 数据库负责按条查询，文件负责整体备份/导出，两种存储方式同台对比。
Future<File> exportNotesToFile(List<Note> notes) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File(p.join(dir.path, exportFileName));
  final snapshot = <String, Object?>{
    'exportedAt': DateTime.now().toIso8601String(),
    'count': notes.length,
    'notes': notes
        .map((note) => <String, Object?>{
              'id': note.id,
              ...note.toMap(),
              'pinned': note.pinned,
            })
        .toList(),
  };
  const encoder = JsonEncoder.withIndent('  ');
  await file.writeAsString(encoder.convert(snapshot));
  return file;
}
