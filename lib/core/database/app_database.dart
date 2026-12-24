import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../shared/utils/text_utils.dart';
import 'tables/export_records_table.dart';
import 'tables/folders_table.dart';
import 'tables/note_marks_table.dart';
import 'tables/note_revisions_table.dart';
import 'tables/notes_table.dart';
import 'tables/search_histories_table.dart';
import 'tables/tags_table.dart';
import 'tables/trash_notes_table.dart';

part 'app_database.g.dart';
part 'daos/export_records_dao.dart';
part 'daos/folders_dao.dart';
part 'daos/note_revisions_dao.dart';
part 'daos/notes_dao.dart';
part 'daos/search_histories_dao.dart';
part 'daos/tags_dao.dart';
part 'daos/trash_notes_dao.dart';

@DriftDatabase(
  tables: [
    Notes,
    Tags,
    Folders,
    NoteMarks,
    TrashNotes,
    NoteRevisions,
    ExportRecords,
    SearchHistories,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// 测试用构造函数，接受外部 QueryExecutor。
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // 清理 v1 未开启外键约束时可能残留的孤儿标签行
            await customStatement(
              'DELETE FROM tags WHERE note_id NOT IN (SELECT id FROM notes)',
            );
            await m.createTable(folders);
            await m.createTable(noteMarks);
            await m.createTable(trashNotes);
            await m.createIndex(idxFoldersSort);
            await m.createIndex(idxNoteMarksFolderPin);
            await m.createIndex(idxTrashNotesDeletedAt);
            await m.createIndex(idxTrashNotesExpireAt);
          }
          if (from < 3) {
            await m.createTable(noteRevisions);
            await m.createTable(exportRecords);
            await m.createTable(searchHistories);
            await m.createIndex(idxNoteRevisionsNoteRev);
            await m.createIndex(idxExportRecordsTime);
            await m.createIndex(idxSearchHistoriesLastAt);
          }
        },
        beforeOpen: (details) async {
          // 显式开启 SQLite 外键约束，确保 CASCADE / SET NULL 生效。
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'smart_knowledge_base.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
