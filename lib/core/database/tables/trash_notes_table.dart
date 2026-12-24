import 'package:drift/drift.dart';

/// 本地回收站快照表（12 字段）。
///
/// 删除笔记时通过单事务将正文、原始时间、语义向量、标签及归属标记快照转存至此表，
/// 支持 30 天内无损一键恢复或彻底清空。
@TableIndex(name: 'idx_trash_notes_deleted_at', columns: {#deletedAt})
@TableIndex(name: 'idx_trash_notes_expire_at', columns: {#expireAt})
class TrashNotes extends Table {
  /// 回收站记录自增主键。
  IntColumn get id => integer().autoIncrement()();

  /// 原笔记 ID（追溯用，不建外键因为原记录已移出 notes 表）。
  IntColumn get originalNoteId => integer()();

  /// 删除前笔记标题快照。
  TextColumn get title => text().withLength(min: 1, max: 200)();

  /// 删除前笔记 Markdown 正文快照。
  TextColumn get content => text()();

  /// 删除前语义嵌入向量 BLOB 快照（恢复后可立即继续语义检索）。
  BlobColumn get embedding => blob().nullable()();

  /// 删除前语义嵌入后端标识快照（litert / api）。
  TextColumn get embeddingBackend => text().nullable()();

  /// 删除前关联标签快照 JSON（包含 name 与 source，兼容纯字符串旧格式）。
  TextColumn get tagsSnapshot => text().withDefault(const Constant('[]'))();

  /// 删除前笔记归属与标记快照 JSON（folderId / isPinned / isFavorite / pinnedAt）。
  TextColumn get markSnapshot => text().nullable()();

  /// 原笔记创建时间（恢复时原样还原，避免时间线错乱）。
  DateTimeColumn get originalCreatedAt => dateTime()();

  /// 原笔记最后编辑时间（恢复时原样还原，避免跳到「今天」分组）。
  DateTimeColumn get originalUpdatedAt => dateTime()();

  /// 移入回收站的时间。
  DateTimeColumn get deletedAt =>
      dateTime().withDefault(currentDateAndTime)();

  /// 计划过期清理时间（默认移入后 30 天，必须晚于 deletedAt）。
  DateTimeColumn get expireAt => dateTime()();

  @override
  List<String> get customConstraints => const [
        'CHECK (expire_at > deleted_at)',
      ];
}
