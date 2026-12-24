part of '../app_database.dart';

/// 文件夹与笔记标记（归属/置顶/收藏）数据访问扩展。
extension FoldersDao on AppDatabase {
  /// 默认文件夹标识颜色。
  static const String defaultFolderColorHex = '#6366F1';

  /// 文件夹名称最大长度（与表结构一致）。
  static const int maxFolderNameLength = 50;

  /// 获取全部文件夹（按排序权重升序、创建时间升序）。
  Future<List<Folder>> getAllFolders() {
    return (select(folders)
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .get();
  }

  /// 根据 ID 获取单个文件夹。
  Future<Folder?> getFolderById(int folderId) {
    return (select(folders)..where((t) => t.id.equals(folderId)))
        .getSingleOrNull();
  }

  /// 新建文件夹，返回自增 ID。
  Future<int> createFolder({
    required String name,
    String description = '',
    String colorHex = defaultFolderColorHex,
    String iconName = 'folder',
    int sortOrder = 0,
  }) {
    return into(folders).insert(
      FoldersCompanion.insert(
        name: name.trim(),
        description: Value(description.trim()),
        colorHex: Value(colorHex),
        iconName: Value(iconName),
        sortOrder: Value(sortOrder),
      ),
    );
  }

  /// 更新文件夹名称或简介。
  Future<int> updateFolder({
    required int folderId,
    required String name,
    String? description,
    String? colorHex,
  }) {
    return (update(folders)..where((t) => t.id.equals(folderId))).write(
      FoldersCompanion(
        name: Value(name.trim()),
        description: description != null
            ? Value(description.trim())
            : const Value.absent(),
        colorHex: colorHex != null ? Value(colorHex) : const Value.absent(),
      ),
    );
  }

  /// 删除文件夹（外键 ON DELETE SET NULL 会自动将其下笔记归为未分类）。
  Future<int> deleteFolder(int folderId) {
    return (delete(folders)..where((t) => t.id.equals(folderId))).go();
  }

  /// 获取所有笔记的标记记录。
  Future<List<NoteMark>> getAllNoteMarks() {
    return select(noteMarks).get();
  }

  /// 根据笔记 ID 获取标记记录。
  Future<NoteMark?> getNoteMarkByNoteId(int noteId) {
    return (select(noteMarks)..where((t) => t.noteId.equals(noteId)))
        .getSingleOrNull();
  }

  /// 单事务设置笔记所属文件夹（传 null 表示移出文件夹、归为未分类）。
  Future<void> setNoteFolder({
    required int noteId,
    required int? folderId,
  }) {
    return transaction(() async {
      final existing = await getNoteMarkByNoteId(noteId);
      final now = DateTime.now();
      if (existing == null) {
        await into(noteMarks).insert(
          NoteMarksCompanion.insert(
            noteId: noteId,
            folderId: Value(folderId),
            updatedAt: Value(now),
          ),
        );
      } else {
        await (update(noteMarks)..where((t) => t.noteId.equals(noteId))).write(
          NoteMarksCompanion(
            folderId: Value(folderId),
            updatedAt: Value(now),
          ),
        );
      }
    });
  }

  /// 单事务切换笔记置顶状态，返回切换后的最新置顶状态。
  Future<bool> toggleNotePinned(int noteId) {
    return transaction(() async {
      final existing = await getNoteMarkByNoteId(noteId);
      final now = DateTime.now();
      if (existing == null) {
        await into(noteMarks).insert(
          NoteMarksCompanion.insert(
            noteId: noteId,
            isPinned: const Value(true),
            pinnedAt: Value(now),
            updatedAt: Value(now),
          ),
        );
        return true;
      }

      final nextPinned = !existing.isPinned;
      await (update(noteMarks)..where((t) => t.noteId.equals(noteId))).write(
        NoteMarksCompanion(
          isPinned: Value(nextPinned),
          pinnedAt: Value(nextPinned ? now : null),
          updatedAt: Value(now),
        ),
      );
      return nextPinned;
    });
  }

  /// 单事务切换笔记收藏状态，返回切换后的最新收藏状态。
  Future<bool> toggleNoteFavorite(int noteId) {
    return transaction(() async {
      final existing = await getNoteMarkByNoteId(noteId);
      final now = DateTime.now();
      if (existing == null) {
        await into(noteMarks).insert(
          NoteMarksCompanion.insert(
            noteId: noteId,
            isFavorite: const Value(true),
            updatedAt: Value(now),
          ),
        );
        return true;
      }

      final nextFavorite = !existing.isFavorite;
      await (update(noteMarks)..where((t) => t.noteId.equals(noteId))).write(
        NoteMarksCompanion(
          isFavorite: Value(nextFavorite),
          updatedAt: Value(now),
        ),
      );
      return nextFavorite;
    });
  }
}
