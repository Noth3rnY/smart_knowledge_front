import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Value;
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

import 'package:smart_knowledge_base/core/database/app_database.dart';
import 'package:smart_knowledge_base/core/embedding/embedding_service.dart';
import 'package:smart_knowledge_base/core/embedding/unavailable_embedding_service.dart';
import 'package:smart_knowledge_base/core/enum/tag_source.dart';
import 'package:smart_knowledge_base/features/note_editor/note_editor_controller.dart';
import 'package:smart_knowledge_base/features/note_list/note_list_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;

  setUp(() {
    Get.testMode = true;
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
    Get.reset();
  });

  group('NoteRevisions 历史版本与可逆回滚', () {
    test('保存多版本快照、单事务可逆回滚，且删除笔记时级联清理快照', () async {
      final noteId = await db.insertNote(
        NotesCompanion.insert(title: '初稿标题', content: '第一版正文内容'),
      );

      await db.insertRevisionSnapshot(
        noteId: noteId,
        title: '初稿标题',
        content: '第一版正文内容',
      );
      await db.updateNote(
        noteId,
        const NotesCompanion(
          title: Value('二稿标题'),
          content: Value('第二版正文内容，字数增加'),
        ),
      );
      await db.insertRevisionSnapshot(
        noteId: noteId,
        title: '二稿标题',
        content: '第二版正文内容，字数增加',
      );
      await db.updateNote(
        noteId,
        const NotesCompanion(
          title: Value('三稿标题'),
          content: Value('第三版最终内容'),
        ),
      );

      final revsBefore = await db.getRevisionsForNote(noteId);
      expect(revsBefore.length, 2);
      expect(revsBefore.first.revisionNo, 2);
      expect(revsBefore.last.revisionNo, 1);

      // 回滚至 v1，同时自动把 v3 留档为 v3 快照
      final ok = await db.restoreNoteToRevision(
        noteId: noteId,
        revisionId: revsBefore.last.id,
      );
      expect(ok, isTrue);

      final restored = await db.getNoteById(noteId);
      expect(restored?.title, '初稿标题');
      expect(restored?.content, '第一版正文内容');

      final revsAfter = await db.getRevisionsForNote(noteId);
      expect(revsAfter.length, 3);
      expect(revsAfter.first.revisionNo, 3);
      expect(revsAfter.first.titleSnapshot, '三稿标题');
      expect(revsAfter.first.changeSummary, contains('回滚至 v1'));

      // 二次撤销回滚：回滚到刚自动留档的 v3 备份版，还原三稿内容
      final undoOk = await db.restoreNoteToRevision(
        noteId: noteId,
        revisionId: revsAfter.first.id,
      );
      expect(undoOk, isTrue);
      final undone = await db.getNoteById(noteId);
      expect(undone?.title, '三稿标题');
      expect(undone?.content, '第三版最终内容');

      // 物理删除笔记应触发 ON DELETE CASCADE 清空全部快照
      await db.deleteNote(noteId);
      expect(await db.getRevisionCountForNote(noteId), 0);
    });

    test('连续插入 35 个版本时严格裁剪仅保留最新 30 版 (v6..v35)', () async {
      final noteId = await db.insertNote(
        NotesCompanion.insert(title: '版本上限测试', content: '初始内容'),
      );

      for (var i = 1; i <= 35; i++) {
        await db.insertRevisionSnapshot(
          noteId: noteId,
          title: '标题 v$i',
          content: '第 $i 版正文内容',
        );
      }

      final revs = await db.getRevisionsForNote(noteId);
      expect(revs.length, NoteRevisionsDao.maxRevisionsPerNote);
      expect(revs.first.revisionNo, 35);
      expect(revs.last.revisionNo, 6);
    });
  });

  group('ExportRecords 导出流水与约束校验', () {
    test('记录单篇与全库导出流水、边界文件名安全处理并拦截非法 scope CHECK 约束', () async {
      await db.addExportRecord(
        exportScope: 'single',
        fileName: 'SQLite笔记.md',
        noteCount: 1,
        fileSizeBytes: 2048,
      );
      await db.addExportRecord(
        exportScope: 'all',
        fileName: 'SmartKnowledgeBase_backup_20261224.md',
        noteCount: 6,
        fileSizeBytes: 18432,
      );
      // 空白文件名应回退为默认文件名而非触发 withLength(min: 1) 崩溃
      await db.addExportRecord(
        exportScope: 'single',
        fileName: '   ',
        noteCount: 1,
        fileSizeBytes: 128,
      );
      // 254 位 ASCII + 2 码元 Emoji 截断不得切裂 UTF-16 代理对
      await db.addExportRecord(
        exportScope: 'single',
        fileName: '${'a' * 254}📝.md',
        noteCount: 1,
        fileSizeBytes: 256,
      );

      expect(await db.getExportRecordCount(), 4);
      final list = await db.getRecentExportRecords();
      expect(list.length, 4);
      expect(list.any((r) => r.fileName == 'export.md'), isTrue);
      final emojiRec = list.firstWhere((r) => r.fileName.startsWith('aaaa'));
      expect(emojiRec.fileName.length, 254);
      expect(
        emojiRec.fileName.codeUnitAt(emojiRec.fileName.length - 1),
        isNot(inInclusiveRange(0xD800, 0xDBFF)),
      );

      // 非法 export_scope 必须被 SQLite CHECK 约束拦截
      await expectLater(
        db.addExportRecord(
          exportScope: 'cloud_sync',
          fileName: 'bad.md',
          noteCount: 1,
          fileSizeBytes: 100,
        ),
        throwsException,
      );

      await db.clearExportRecords();
      expect(await db.getExportRecordCount(), 0);
    });
  });

  group('SearchHistories 搜索历史去重、同秒裁剪与 UTF-16 边界', () {
    test('同名搜索自动累加 searchCount、更新结果数并支持单删与清空', () async {
      await db.recordSearchHistory(
        queryText: '数据库事务',
        searchMode: 'semantic',
        resultCount: 4,
      );
      await db.recordSearchHistory(
        queryText: '  数据库事务  ',
        searchMode: 'keyword',
        resultCount: 2,
      );
      await db.recordSearchHistory(
        queryText: 'B+树索引',
        searchMode: 'semantic',
        resultCount: 3,
      );

      final histories = await db.getRecentSearchHistories();
      expect(histories.length, 2);
      final txItem = histories.firstWhere((h) => h.queryText == '数据库事务');
      expect(txItem.searchCount, 2);
      expect(txItem.searchMode, 'keyword');
      expect(txItem.resultCount, 2);

      await db.deleteSearchHistory(txItem.id);
      expect((await db.getRecentSearchHistories()).length, 1);

      await db.clearSearchHistories();
      expect(await db.getRecentSearchHistories(), isEmpty);
    });

    test('同秒连续写入 25 条搜索历史保留最新 20 条，且 200 位 Emoji 不切裂代理对',
        () async {
      for (var i = 1; i <= 25; i++) {
        await db.recordSearchHistory(
          queryText: 'query_$i',
          searchMode: 'semantic',
          resultCount: i,
        );
      }

      final histories = await db.getRecentSearchHistories();
      expect(histories.length, SearchHistoriesDao.maxHistoryCount);
      // 最新的 query_25 必须位于首位，最旧的 query_1..query_5 被裁剪
      expect(histories.first.queryText, 'query_25');
      expect(histories.last.queryText, 'query_6');
      expect(histories.any((h) => h.queryText == 'query_1'), isFalse);

      // 199 位 ASCII + 2 码元 Emoji 边界测试
      await db.recordSearchHistory(
        queryText: '${'x' * 199}📝tail',
        searchMode: 'keyword',
        resultCount: 1,
      );
      final afterEmoji = await db.getRecentSearchHistories();
      final savedEmoji = afterEmoji.first;
      expect(savedEmoji.queryText.length, 199);
      expect(
        savedEmoji.queryText.codeUnitAt(savedEmoji.queryText.length - 1),
        isNot(inInclusiveRange(0xD800, 0xDBFF)),
      );
    });
  });

  group('数据库真实版本升级迁移 (v1 -> v3 & v2 -> v3)', () {
    test('v1 真实库（含孤儿标签）升级到 v3：清理孤儿、保留旧数据、建齐 8 表 7 索引并开启外键',
        () async {
      final tmpDir = await Directory.systemTemp.createTemp('skb_mig_v1_');
      final dbFile = File('${tmpDir.path}/v1_test.sqlite');
      try {
        // 用原生 sqlite3 构造真实 v1 库
        final raw = raw_sqlite.sqlite3.open(dbFile.path);
        raw.execute('''
          CREATE TABLE notes (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL DEFAULT '',
            embedding BLOB NULL,
            embedding_backend TEXT NULL,
            created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
            updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
          );
          CREATE TABLE tags (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            note_id INTEGER NOT NULL REFERENCES notes (id) ON DELETE CASCADE,
            name TEXT NOT NULL,
            source TEXT NOT NULL DEFAULT 'manual'
          );
          INSERT INTO notes (id, title, content) VALUES (1, '旧版笔记', '旧版正文');
          INSERT INTO tags (note_id, name, source) VALUES (1, '有效标签', 'manual');
          INSERT INTO tags (note_id, name, source) VALUES (999, '孤儿标签', 'manual');
          PRAGMA user_version = 1;
        ''');
        raw.close();

        // 通过 AppDatabase 打开触发 onUpgrade(1 -> 3)
        final migrated = AppDatabase.forTesting(NativeDatabase(dbFile));
        try {
          final fkRow =
              await migrated.customSelect('PRAGMA foreign_keys').getSingle();
          expect(fkRow.data.values.first, 1);

          final verRow =
              await migrated.customSelect('PRAGMA user_version').getSingle();
          expect(verRow.data.values.first, 3);

          // 旧笔记完好，孤儿标签被清理
          final allNotes = await migrated.getAllNotes();
          expect(allNotes.length, 1);
          expect(allNotes.first.title, '旧版笔记');
          final allTags = await migrated.getAllTags();
          expect(allTags.length, 1);
          expect(allTags.first.name, '有效标签');

          // 校验全部 8 张表和 7 个显式索引存在
          final tableRows = await migrated.customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
          ).get();
          final tableNames =
              tableRows.map((r) => r.read<String>('name')).toSet();
          expect(
            tableNames,
            containsAll([
              'notes',
              'tags',
              'folders',
              'note_marks',
              'trash_notes',
              'note_revisions',
              'export_records',
              'search_histories',
            ]),
          );

          final indexRows = await migrated.customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
          ).get();
          final indexNames =
              indexRows.map((r) => r.read<String>('name')).toSet();
          expect(
            indexNames,
            containsAll([
              'idx_folders_sort',
              'idx_note_marks_folder_pin',
              'idx_trash_notes_deleted_at',
              'idx_trash_notes_expire_at',
              'idx_note_revisions_note_rev',
              'idx_export_records_time',
              'idx_search_histories_last_at',
            ]),
          );

          // 聚合统计接口正常返回
          final stats = await migrated.getNoteIndexStats();
          expect(stats.total, 1);
          expect(stats.indexed, 0);
        } finally {
          await migrated.close();
        }
      } finally {
        if (await tmpDir.exists()) {
          await tmpDir.delete(recursive: true);
        }
      }
    });

    test('v2 真实库升级到 v3：保留 v2 表数据并补建 v3 三张新表及索引', () async {
      final tmpDir = await Directory.systemTemp.createTemp('skb_mig_v2_');
      final dbFile = File('${tmpDir.path}/v2_test.sqlite');
      try {
        final raw = raw_sqlite.sqlite3.open(dbFile.path);
        raw.execute('''
          CREATE TABLE notes (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL DEFAULT '',
            embedding BLOB NULL,
            embedding_backend TEXT NULL,
            created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
            updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
          );
          CREATE TABLE tags (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            note_id INTEGER NOT NULL REFERENCES notes (id) ON DELETE CASCADE,
            name TEXT NOT NULL,
            source TEXT NOT NULL DEFAULT 'manual'
          );
          CREATE TABLE folders (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE,
            description TEXT NOT NULL DEFAULT '',
            color_hex TEXT NOT NULL DEFAULT '#6366F1',
            icon_name TEXT NOT NULL DEFAULT 'folder',
            sort_order INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
          );
          CREATE TABLE note_marks (
            note_id INTEGER NOT NULL PRIMARY KEY REFERENCES notes (id) ON DELETE CASCADE,
            folder_id INTEGER NULL REFERENCES folders (id) ON DELETE SET NULL,
            is_pinned INTEGER NOT NULL DEFAULT 0,
            pinned_at INTEGER NULL,
            is_favorite INTEGER NOT NULL DEFAULT 0,
            favorite_at INTEGER NULL,
            updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
          );
          CREATE TABLE trash_notes (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            original_note_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            content TEXT NOT NULL DEFAULT '',
            embedding BLOB NULL,
            embedding_backend TEXT NULL,
            tags_snapshot TEXT NOT NULL DEFAULT '[]',
            folder_id INTEGER NULL REFERENCES folders (id) ON DELETE SET NULL,
            was_pinned INTEGER NOT NULL DEFAULT 0,
            was_favorite INTEGER NOT NULL DEFAULT 0,
            original_created_at INTEGER NOT NULL,
            original_updated_at INTEGER NOT NULL,
            deleted_at INTEGER NOT NULL,
            expire_at INTEGER NOT NULL
          );
          INSERT INTO folders (id, name) VALUES (1, 'v2旧文件夹');
          INSERT INTO notes (id, title, content) VALUES (1, 'v2笔记', 'v2内容');
          PRAGMA user_version = 2;
        ''');
        raw.close();

        final migrated = AppDatabase.forTesting(NativeDatabase(dbFile));
        try {
          expect((await migrated.getAllFolders()).single.name, 'v2旧文件夹');
          await migrated.insertRevisionSnapshot(
            noteId: 1,
            title: 'v2笔记',
            content: 'v2内容',
          );
          expect(await migrated.getRevisionCountForNote(1), 1);
          await migrated.addExportRecord(
            exportScope: 'single',
            fileName: 'v2笔记.md',
            noteCount: 1,
            fileSizeBytes: 64,
          );
          expect(await migrated.getExportRecordCount(), 1);
        } finally {
          await migrated.close();
        }
      } finally {
        if (await tmpDir.exists()) {
          await tmpDir.delete(recursive: true);
        }
      }
    });
  });

  group('duplicateNote 与 NoteEditorController 边界行为回归', () {
    testWidgets('duplicateNote 安全截断 200 字 Emoji 标题并原子复制标签/文件夹/收藏状态',
        (tester) async {
      Get.put<AppDatabase>(db, permanent: true);
      Get.put<EmbeddingService>(UnavailableEmbeddingService(), permanent: true);
      await tester.pumpWidget(const GetMaterialApp(home: SizedBox.shrink()));

      final folderId = await db.createFolder(name: '工作流');
      // 194 ASCII + 2-unit emoji + trailing chars = 200 units; suffix ' (副本)' is 5 units -> cut at 195 falls inside emoji!
      final title200 = '${'T' * 194}📝1234';
      expect(title200.length, 200);
      final origId = await db.insertNote(
        NotesCompanion.insert(title: title200, content: '副本正文'),
      );
      await db.addTags(origId, ['手动标签'], source: TagSource.manual.value);
      await db.addTags(origId, ['AI标签'], source: TagSource.llm.value);
      await db.setNoteFolder(noteId: origId, folderId: folderId);
      await db.toggleNoteFavorite(origId);

      final listCtrl = NoteListController();
      await listCtrl.duplicateNote(origId);
      // 等待 Get.snackbar 的 3 秒自动关闭定时器完成
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      final notes = await db.getAllNotes();
      expect(notes.length, 2);
      final copy = notes.firstWhere((n) => n.id != origId);
      expect(copy.title.endsWith(' (副本)'), isTrue);
      expect(copy.title.length, lessThanOrEqualTo(200));
      // 截断边界在 194 位（回退避开高位代理），加上 5 位后缀共 199
      expect(copy.title.length, 199);

      final copyTags = await db.getTagsByNoteId(copy.id);
      expect(copyTags.length, 2);
      expect(
        copyTags.firstWhere((t) => t.name == 'AI标签').source,
        TagSource.llm.value,
      );
      final copyMark = await db.getNoteMarkByNoteId(copy.id);
      expect(copyMark?.folderId, folderId);
      expect(copyMark?.isFavorite, isTrue);
      expect(copyMark?.isPinned, isFalse);
    });

    testWidgets('NoteEditorController.save 编辑已删除笔记时自动转为新建保住内容且保留 llm 标签来源',
        (tester) async {
      Get.put<AppDatabase>(db, permanent: true);
      Get.put<EmbeddingService>(UnavailableEmbeddingService(), permanent: true);
      await tester.pumpWidget(const GetMaterialApp(home: SizedBox.shrink()));

      final origId = await db.insertNote(
        NotesCompanion.insert(title: '原标题', content: '原正文'),
      );
      await db.addTags(origId, ['智能标签'], source: TagSource.llm.value);

      final editor = NoteEditorController();
      await editor.loadNote(origId);
      // 模拟外部已将该笔记移入回收站
      await db.moveNoteToTrash(origId);

      editor.titleController.value = '抢救下来的新标题';
      editor.contentController.value = '用户继续写完的新正文';
      await editor.save();
      await tester.pumpAndSettle();

      // 原笔记虽已移除，但用户编辑内容应自动转为新建笔记成功落库
      final savedId = editor.noteId;
      expect(savedId, isNotNull);
      expect(savedId, isNot(origId));

      final rescued = await db.getNoteById(savedId!);
      expect(rescued?.title, '抢救下来的新标题');
      expect(rescued?.content, '用户继续写完的新正文');

      final rescuedTags = await db.getTagsByNoteId(savedId);
      expect(rescuedTags.length, 1);
      expect(rescuedTags.single.name, '智能标签');
      expect(rescuedTags.single.source, TagSource.llm.value);
    });
  });
}
