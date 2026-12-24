part of '../app_database.dart';

extension NotesDao on AppDatabase {
  /// 获取所有笔记，按更新时间倒序排列
  Future<List<Note>> getAllNotes() {
    return (select(notes)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  /// 根据 ID 获取单条笔记
  Future<Note?> getNoteById(int id) {
    return (select(notes)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// 插入新笔记，返回自增 ID
  Future<int> insertNote(NotesCompanion entry) {
    return into(notes).insert(entry);
  }

  /// 更新笔记，返回受影响行数
  Future<int> updateNote(int id, NotesCompanion entry) {
    return (update(notes)..where((t) => t.id.equals(id))).write(entry);
  }

  /// 删除笔记（单事务同时删除关联的标签）
  Future<int> deleteNote(int id) {
    return transaction(() async {
      await (delete(tags)..where((t) => t.noteId.equals(id))).go();
      return (delete(notes)..where((t) => t.id.equals(id))).go();
    });
  }

  /// 全文搜索（关键词降级方案）
  Future<List<Note>> searchByKeyword(String keyword) {
    final query = '%$keyword%';
    return (select(notes)
          ..where((t) => t.title.like(query) | t.content.like(query))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  /// 更新笔记的嵌入向量和来源后端。
  ///
  /// [embeddingBytes] — Float64List 编码后的 Uint8List。
  /// [backendName] — 嵌入来源后端，写入 embedding_backend 列。
  ///
  /// 使用 [NotesCompanion] 仅更新 embedding 和 embeddingBackend 两列，
  /// 不覆盖 title、content 等其他字段。
  Future<int> updateEmbedding(
    int noteId,
    Uint8List embeddingBytes,
    String backendName,
  ) {
    return (update(notes)..where((t) => t.id.equals(noteId))).write(
      NotesCompanion(
        embedding: Value(embeddingBytes),
        embeddingBackend: Value(backendName),
      ),
    );
  }

  /// 获取所有尚未计算嵌入向量的笔记。
  Future<List<Note>> getNotesWithoutEmbedding() {
    return (select(notes)..where((t) => t.embedding.isNull())).get();
  }

  /// 获取所有已有嵌入向量的笔记（供语义搜索使用）。
  Future<List<Note>> getNotesWithEmbedding() {
    return (select(notes)..where((t) => t.embedding.isNotNull())).get();
  }

  /// 轻量投影查询：仅读取已建索引笔记的 ID 与向量 BLOB，避免拷贝整表 Markdown 正文。
  Future<List<({int id, Uint8List embedding})>> getNoteEmbeddingIndex() async {
    final query = selectOnly(notes)
      ..addColumns([notes.id, notes.embedding])
      ..where(notes.embedding.isNotNull());
    final rows = await query.get();
    return [
      for (final row in rows)
        if (row.read(notes.embedding) case final emb? when emb.isNotEmpty)
          (id: row.read(notes.id)!, embedding: emb),
    ];
  }

  /// 聚合统计笔记总数与已建语义索引数量（不拉取正文与向量 BLOB）。
  Future<({int total, int indexed})> getNoteIndexStats() async {
    final row = await customSelect(
      'SELECT COUNT(*) AS total, '
      'SUM(CASE WHEN embedding IS NOT NULL AND length(embedding) > 0 THEN 1 ELSE 0 END) AS indexed '
      'FROM notes',
    ).getSingle();
    return (
      total: row.read<int>('total'),
      indexed: row.read<int?>('indexed') ?? 0,
    );
  }

  /// 按 ID 集合批量查询笔记。
  Future<List<Note>> getNotesByIds(Iterable<int> ids) {
    final idList = ids.toList();
    if (idList.isEmpty) return Future.value(const []);
    return (select(notes)..where((t) => t.id.isIn(idList))).get();
  }
}
