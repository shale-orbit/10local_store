/// 备忘录记录，对应 notes 表的一行。
/// JSON/Map 转换统一手写，不依赖代码生成。
class Note {
  const Note({
    this.id,
    required this.title,
    this.body = '',
    this.pinned = false,
    required this.updatedAt,
  });

  final int? id;
  final String title;
  final String body;
  final bool pinned;
  final DateTime updatedAt;

  Note copyWith({
    int? id,
    String? title,
    String? body,
    bool? pinned,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      pinned: pinned ?? this.pinned,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// 写入数据库：bool 存为 INT（0/1），时间存 ISO8601 文本。
  Map<String, Object?> toMap() {
    return {
      'title': title,
      'body': body,
      'pinned': pinned ? 1 : 0,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, Object?> map) {
    return Note(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
      pinned: (map['pinned'] as int? ?? 0) == 1,
      updatedAt:
          DateTime.tryParse((map['updatedAt'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
