import 'package:drift/drift.dart';

import 'folders_table.dart';
import 'notes_table.dart';

/// 笔记标记与归属表（7 字段）。
///
/// 以 1:1 扩展方式关联 [Notes]，记录笔记所属文件夹、置顶状态与收藏状态，
/// 避免直接修改原有 [Notes] 表结构。
@TableIndex(
  name: 'idx_note_marks_folder_pin',
  columns: {#folderId, #isPinned, #isFavorite},
)
class NoteMarks extends Table {
  /// 自增主键。
  IntColumn get id => integer().autoIncrement()();

  /// 关联笔记 ID（唯一外键，删除笔记时自动级联删除本记录）。
  IntColumn get noteId => integer()
      .unique()
      .references(Notes, #id, onDelete: KeyAction.cascade)();

  /// 所属文件夹 ID（可空外键；删除文件夹时自动置空，不丢失笔记）。
  IntColumn get folderId => integer()
      .nullable()
      .references(Folders, #id, onDelete: KeyAction.setNull)();

  /// 是否置顶显示在列表最上方。
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();

  /// 是否加入收藏夹。
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  /// 置顶时间（用于多条置顶笔记按最新置顶排序，未置顶时为空）。
  DateTimeColumn get pinnedAt => dateTime().nullable()();

  /// 标记更新时间。
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}
