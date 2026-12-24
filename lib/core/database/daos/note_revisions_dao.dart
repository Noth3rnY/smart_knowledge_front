part of '../app_database.dart';

/// 笔记历史版本数据访问扩展。
extension NoteRevisionsDao on AppDatabase {
  /// 单篇笔记最多保留的历史版本数。
  static const int maxRevisionsPerNote = 30;

  /// 查询某篇笔记的全部历史版本（按版本号倒序）。
  Future<List<NoteRevision>> getRevisionsForNote(int noteId) {
    return (select(noteRevisions)
          ..where((t) => t.noteId.equals(noteId))
          ..orderBy([(t) => OrderingTerm.desc(t.revisionNo)]))
        .get();
  }

  /// 查询某篇笔记的历史版本数量。
  Future<int> getRevisionCountForNote(int noteId) async {
    final countExp = noteRevisions.id.count();
    final query = selectOnly(noteRevisions)
      ..addColumns([countExp])
      ..where(noteRevisions.noteId.equals(noteId));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  /// 为指定笔记追加一条历史快照（单事务执行，支持独立或嵌套事务调用）。
  ///
  /// 自动递增 revisionNo，并在超出 [maxRevisionsPerNote] 时仅投影 id 清理最旧版本。
  Future<int> insertRevisionSnapshot({
    required int noteId,
    required String title,
    required String content,
    String changeSummary = '编辑更新',
  }) {
    return transaction(() async {
      final maxRevExp = noteRevisions.revisionNo.max();
      final maxRow = await (selectOnly(noteRevisions)
            ..addColumns([maxRevExp])
            ..where(noteRevisions.noteId.equals(noteId)))
          .getSingle();
      final nextRev = (maxRow.read(maxRevExp) ?? 0) + 1;
      final wordCount = content.replaceAll(RegExp(r'\s+'), '').length;

      final insertedId = await into(noteRevisions).insert(
        NoteRevisionsCompanion.insert(
          noteId: noteId,
          revisionNo: nextRev,
          titleSnapshot: title,
          contentSnapshot: content,
          wordCount: Value(wordCount),
          changeSummary: Value(changeSummary),
          createdAt: Value(DateTime.now()),
        ),
      );

      // 仅投影 id 列，避免把最多 31 份完整 Markdown 正文全量读入内存
      final idRows = await (selectOnly(noteRevisions)
            ..addColumns([noteRevisions.id])
            ..where(noteRevisions.noteId.equals(noteId))
            ..orderBy([OrderingTerm.desc(noteRevisions.revisionNo)]))
          .get();
      if (idRows.length > maxRevisionsPerNote) {
        final obsoleteIds = idRows
            .sublist(maxRevisionsPerNote)
            .map((r) => r.read(noteRevisions.id)!)
            .toList();
        await (delete(noteRevisions)..where((t) => t.id.isIn(obsoleteIds)))
            .go();
      }

      return insertedId;
    });
  }

  /// 单事务将笔记回滚到指定历史版本（回滚前先将当前内容留存为一条新快照，防误回滚）。
  ///
  /// 返回回滚是否成功。
  Future<bool> restoreNoteToRevision({
    required int noteId,
    required int revisionId,
  }) {
    return transaction(() async {
      final current = await getNoteById(noteId);
      if (current == null) return false;

      final target = await (select(noteRevisions)
            ..where(
              (t) => t.id.equals(revisionId) & t.noteId.equals(noteId),
            ))
          .getSingleOrNull();
      if (target == null) return false;

      // 先备份当前版本，确保回滚本身可逆
      if (current.title != target.titleSnapshot ||
          current.content != target.contentSnapshot) {
        await insertRevisionSnapshot(
          noteId: noteId,
          title: current.title,
          content: current.content,
          changeSummary: '回滚至 v${target.revisionNo} 前自动备份',
        );
      }

      await updateNote(
        noteId,
        NotesCompanion(
          title: Value(target.titleSnapshot),
          content: Value(target.contentSnapshot),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return true;
    });
  }
}
