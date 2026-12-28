import 'package:drift/drift.dart';

import 'notes_table.dart';

/// 笔记本地历史版本快照表（用于编辑追踪与一键回滚）。
@TableIndex(name: 'idx_note_revisions_note_rev', columns: {#noteId, #revisionNo})
class NoteRevisions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get noteId =>
      integer().references(Notes, #id, onDelete: KeyAction.cascade)();
  IntColumn get revisionNo => integer()();
  TextColumn get titleSnapshot => text().withLength(min: 1, max: 200)();
  TextColumn get contentSnapshot => text()();
  IntColumn get wordCount => integer().withDefault(const Constant(0))();
  TextColumn get changeSummary =>
      text().withLength(min: 1, max: 100).withDefault(const Constant('编辑更新'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => const [
        'UNIQUE (note_id, revision_no)',
        'CHECK (revision_no >= 1)',
        'CHECK (word_count >= 0)',
      ];
}
