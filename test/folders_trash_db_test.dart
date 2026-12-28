import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_knowledge_base/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Folders & NoteMarks', () {
    test('创建文件夹并设置笔记归属、置顶与收藏，删文件夹不丢笔记', () async {
      final folderId = await db.createFolder(
        name: '数据库复习',
        description: '期末重点整理',
        colorHex: '#3B82F6',
      );
      final noteId = await db.insertNote(
        NotesCompanion.insert(title: '事务与锁', content: 'ACID 特性笔记'),
      );

      await db.setNoteFolder(noteId: noteId, folderId: folderId);
      final pinned = await db.toggleNotePinned(noteId);
      final fav = await db.toggleNoteFavorite(noteId);

      expect(pinned, isTrue);
      expect(fav, isTrue);

      final mark = await db.getNoteMarkByNoteId(noteId);
      expect(mark, isNotNull);
      expect(mark!.folderId, folderId);
      expect(mark.isPinned, isTrue);
      expect(mark.isFavorite, isTrue);

      // 删除文件夹后，外键 ON DELETE SET NULL 应自动将 folderId 置空，且笔记仍存在
      await db.deleteFolder(folderId);
      final markAfterDelete = await db.getNoteMarkByNoteId(noteId);
      expect(markAfterDelete, isNotNull);
      expect(markAfterDelete!.folderId, isNull);
      expect(await db.getNoteById(noteId), isNotNull);
    });

    test('同名文件夹受 UNIQUE 约束保护，负排序值受 CHECK 约束保护', () async {
      await db.createFolder(name: '工作');
      expect(
        () => db.createFolder(name: '工作'),
        throwsA(isA<Exception>()),
      );
      expect(
        () => db.createFolder(name: '非法排序', sortOrder: -1),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('TrashNotes 事务防误删与无损恢复', () {
    test('单事务移入回收站并无损恢复原编辑时间、向量、标签来源及文件夹/置顶/收藏标记', () async {
      final folderId = await db.createFolder(name: '重要归档');
      final origCreated = DateTime(2026, 11, 10, 9, 30);
      final origUpdated = DateTime(2026, 12, 1, 18, 45);
      final fakeEmbedding = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]);

      final noteId = await db.insertNote(
        NotesCompanion.insert(
          title: '重要资料',
          content: '# 核心内容\n不要误删',
          embedding: Value(fakeEmbedding),
          embeddingBackend: const Value('litert'),
          createdAt: Value(origCreated),
          updatedAt: Value(origUpdated),
        ),
      );
      await db.addTags(noteId, ['课程设计'], source: 'manual');
      await db.addTags(noteId, ['数据库'], source: 'llm');
      await db.setNoteFolder(noteId: noteId, folderId: folderId);
      await db.toggleNotePinned(noteId);
      await db.toggleNoteFavorite(noteId);

      // 移入回收站：原笔记、标签、标记均被原子清理
      final trashId = await db.moveNoteToTrash(noteId);
      expect(trashId, isNotNull);
      expect(await db.getNoteById(noteId), isNull);
      expect(await db.getTagsByNoteId(noteId), isEmpty);
      expect(await db.getNoteMarkByNoteId(noteId), isNull);

      final trashList = await db.getAllTrashNotes();
      expect(trashList.length, 1);
      expect(trashList.first.originalUpdatedAt, origUpdated);
      expect(trashList.first.expireAt.isAfter(trashList.first.deletedAt), isTrue);

      // 一键恢复：原时间、向量、标签来源与标记全部无损还原
      final restoredId = await db.restoreNoteFromTrash(trashId!);
      expect(restoredId, isNotNull);
      expect(await db.getAllTrashNotes(), isEmpty);

      final restoredNote = await db.getNoteById(restoredId!);
      expect(restoredNote, isNotNull);
      expect(restoredNote!.title, '重要资料');
      expect(restoredNote.content, '# 核心内容\n不要误删');
      expect(restoredNote.createdAt, origCreated);
      expect(restoredNote.updatedAt, origUpdated);
      expect(restoredNote.embedding, fakeEmbedding);
      expect(restoredNote.embeddingBackend, 'litert');

      final restoredTags = await db.getTagsByNoteId(restoredId);
      final tagSourceMap = {for (final t in restoredTags) t.name: t.source};
      expect(tagSourceMap['课程设计'], 'manual');
      expect(tagSourceMap['数据库'], 'llm');

      final restoredMark = await db.getNoteMarkByNoteId(restoredId);
      expect(restoredMark, isNotNull);
      expect(restoredMark!.folderId, folderId);
      expect(restoredMark.isPinned, isTrue);
      expect(restoredMark.isFavorite, isTrue);
    });

    test('原文件夹已删除时，回收站恢复仍成功且 folderId 自动回退为空', () async {
      final folderId = await db.createFolder(name: '临时文件夹');
      final noteId = await db.insertNote(
        NotesCompanion.insert(title: '旧笔记', content: '内容'),
      );
      await db.setNoteFolder(noteId: noteId, folderId: folderId);
      await db.toggleNoteFavorite(noteId);

      final trashId = await db.moveNoteToTrash(noteId);
      await db.deleteFolder(folderId);

      final restoredId = await db.restoreNoteFromTrash(trashId!);
      expect(restoredId, isNotNull);

      final mark = await db.getNoteMarkByNoteId(restoredId!);
      expect(mark, isNotNull);
      expect(mark!.folderId, isNull);
      expect(mark.isFavorite, isTrue);
    });

    test('彻底删除、清空回收站与过期清理', () async {
      final n1 = await db.insertNote(
        NotesCompanion.insert(title: '临时笔记1', content: 'A'),
      );
      final n2 = await db.insertNote(
        NotesCompanion.insert(title: '临时笔记2', content: 'B'),
      );
      final t1 = await db.moveNoteToTrash(n1);
      await db.moveNoteToTrash(n2);

      // 手动插入一条已过期快照验证 purgeExpiredTrashNotes
      final pastDeleted = DateTime.now().subtract(const Duration(days: 35));
      final pastExpire = DateTime.now().subtract(const Duration(days: 5));
      await db.into(db.trashNotes).insert(
        TrashNotesCompanion.insert(
          originalNoteId: 999,
          title: '过期快照',
          content: '应被清理',
          originalCreatedAt: pastDeleted,
          originalUpdatedAt: pastDeleted,
          deletedAt: Value(pastDeleted),
          expireAt: pastExpire,
        ),
      );

      expect((await db.getAllTrashNotes()).length, 3);
      final purged = await db.purgeExpiredTrashNotes();
      expect(purged, 1);
      expect((await db.getAllTrashNotes()).length, 2);

      await db.deleteTrashNotePermanently(t1!);
      expect((await db.getAllTrashNotes()).length, 1);

      await db.clearTrash();
      expect(await db.getAllTrashNotes(), isEmpty);
    });
  });
}
