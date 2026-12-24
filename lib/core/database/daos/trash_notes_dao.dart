part of '../app_database.dart';

/// 本地回收站数据访问扩展。
///
/// 移入回收站与从回收站恢复均在单个 SQLite 事务内原子执行，
/// 完整保留笔记正文、原始创建/编辑时间、语义向量、标签来源及文件夹/置顶/收藏标记。
extension TrashNotesDao on AppDatabase {
  /// 默认回收站保留天数。
  static const int defaultRetentionDays = 30;

  /// 获取回收站中所有已删除笔记（按删除时间倒序）。
  Future<List<TrashNote>> getAllTrashNotes() {
    return (select(trashNotes)
          ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
        .get();
  }

  /// 统计未过期的有效回收站笔记数量（命中 idx_trash_notes_expire_at，不加载正文与 BLOB）。
  Future<int> getActiveTrashCount() async {
    final now = DateTime.now();
    final countExp = trashNotes.id.count();
    final query = selectOnly(trashNotes)
      ..addColumns([countExp])
      ..where(trashNotes.expireAt.isBiggerThanValue(now));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  /// 单事务：将笔记及其完整元信息快照移入回收站，再清理原表记录。
  ///
  /// 返回新建的回收站记录 ID；若原笔记不存在则返回 `null`。
  Future<int?> moveNoteToTrash(int noteId) {
    return transaction(() async {
      final note = await getNoteById(noteId);
      if (note == null) return null;

      final noteTags = await getTagsByNoteId(noteId);
      final tagEntries = noteTags
          .map((t) => <String, String>{'name': t.name, 'source': t.source})
          .toList();

      final mark = await getNoteMarkByNoteId(noteId);
      final String? markJson = mark == null
          ? null
          : jsonEncode(<String, dynamic>{
              'folderId': mark.folderId,
              'isPinned': mark.isPinned,
              'isFavorite': mark.isFavorite,
              'pinnedAt': mark.pinnedAt?.toIso8601String(),
            });

      final now = DateTime.now();
      final expireAt = now.add(const Duration(days: defaultRetentionDays));

      final trashId = await into(trashNotes).insert(
        TrashNotesCompanion.insert(
          originalNoteId: note.id,
          title: note.title,
          content: note.content,
          embedding: Value(note.embedding),
          embeddingBackend: Value(note.embeddingBackend),
          tagsSnapshot: Value(jsonEncode(tagEntries)),
          markSnapshot: Value(markJson),
          originalCreatedAt: note.createdAt,
          originalUpdatedAt: note.updatedAt,
          deletedAt: Value(now),
          expireAt: expireAt,
        ),
      );

      await (delete(tags)..where((t) => t.noteId.equals(noteId))).go();
      await (delete(notes)..where((t) => t.id.equals(noteId))).go();

      return trashId;
    });
  }

  /// 单事务：从回收站无损一键恢复笔记（含原编辑时间、向量、标签及标记），并移除回收站记录。
  ///
  /// 返回恢复后的新笔记 ID；若回收站记录不存在则返回 `null`。
  Future<int?> restoreNoteFromTrash(int trashId) {
    return transaction(() async {
      final trash = await (select(trashNotes)
            ..where((t) => t.id.equals(trashId)))
          .getSingleOrNull();
      if (trash == null) return null;

      final restoredNoteId = await into(notes).insert(
        NotesCompanion.insert(
          title: trash.title,
          content: trash.content,
          embedding: Value(trash.embedding),
          embeddingBackend: Value(trash.embeddingBackend),
          createdAt: Value(trash.originalCreatedAt),
          updatedAt: Value(trash.originalUpdatedAt),
        ),
      );

      // 还原标签（兼容 {name, source} 对象与纯字符串旧格式，防御损坏 JSON）
      final List<TagsCompanion> tagCompanions = _parseTagCompanions(
        restoredNoteId: restoredNoteId,
        tagsSnapshot: trash.tagsSnapshot,
      );
      if (tagCompanions.isNotEmpty) {
        await batch((b) => b.insertAll(tags, tagCompanions));
      }

      // 还原文件夹/置顶/收藏标记（若原文件夹已被删除则自动置空防外键冲突）
      await _restoreNoteMark(
        restoredNoteId: restoredNoteId,
        markSnapshot: trash.markSnapshot,
      );

      await (delete(trashNotes)..where((t) => t.id.equals(trashId))).go();
      return restoredNoteId;
    });
  }

  /// 彻底删除单条回收站记录（不可恢复）。
  Future<int> deleteTrashNotePermanently(int trashId) {
    return (delete(trashNotes)..where((t) => t.id.equals(trashId))).go();
  }

  /// 清空整个回收站。
  Future<int> clearTrash() {
    return delete(trashNotes).go();
  }

  /// 清理已超过 [expireAt] 的过期回收站记录（命中 idx_trash_notes_expire_at 索引）。
  Future<int> purgeExpiredTrashNotes() {
    final now = DateTime.now();
    return (delete(trashNotes)
          ..where((t) => t.expireAt.isSmallerOrEqualValue(now)))
        .go();
  }

  List<TagsCompanion> _parseTagCompanions({
    required int restoredNoteId,
    required String tagsSnapshot,
  }) {
    try {
      final dynamic decoded = jsonDecode(tagsSnapshot);
      if (decoded is! List) return const [];

      final List<TagsCompanion> result = [];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final name = (item['name'] ?? '').toString().trim();
          final source = (item['source'] ?? 'manual').toString().trim();
          if (name.isNotEmpty && name.length <= 50) {
            result.add(
              TagsCompanion.insert(
                noteId: restoredNoteId,
                name: name,
                source: Value(source.isEmpty ? 'manual' : source),
              ),
            );
          }
        } else {
          final name = item.toString().trim();
          if (name.isNotEmpty && name.length <= 50) {
            result.add(
              TagsCompanion.insert(
                noteId: restoredNoteId,
                name: name,
              ),
            );
          }
        }
      }
      return result;
    } catch (_) {
      return const [];
    }
  }

  Future<void> _restoreNoteMark({
    required int restoredNoteId,
    required String? markSnapshot,
  }) async {
    if (markSnapshot == null || markSnapshot.isEmpty) return;
    try {
      final dynamic decoded = jsonDecode(markSnapshot);
      if (decoded is! Map<String, dynamic>) return;

      final dynamic rawFolderId = decoded['folderId'];
      int? validFolderId;
      if (rawFolderId is int) {
        final existingFolder = await getFolderById(rawFolderId);
        if (existingFolder != null) {
          validFolderId = rawFolderId;
        }
      }

      final bool isPinned = decoded['isPinned'] == true;
      final bool isFavorite = decoded['isFavorite'] == true;
      final String? rawPinnedAt = decoded['pinnedAt'] as String?;
      final DateTime? pinnedAt =
          rawPinnedAt != null ? DateTime.tryParse(rawPinnedAt) : null;

      if (validFolderId == null && !isPinned && !isFavorite) return;

      await into(noteMarks).insert(
        NoteMarksCompanion.insert(
          noteId: restoredNoteId,
          folderId: Value(validFolderId),
          isPinned: Value(isPinned),
          isFavorite: Value(isFavorite),
          pinnedAt: Value(isPinned ? pinnedAt : null),
          updatedAt: Value(DateTime.now()),
        ),
      );
    } catch (_) {
      // 标记快照损坏时静默跳过，不影响正文恢复。
    }
  }
}
