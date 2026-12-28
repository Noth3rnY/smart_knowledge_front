import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:get/get.dart' hide Value;

import 'package:smart_knowledge_base/core/database/app_database.dart';
import 'package:smart_knowledge_base/core/embedding/embedding_service.dart';
import 'package:smart_knowledge_base/core/embedding/unavailable_embedding_service.dart';
import 'package:smart_knowledge_base/features/model_download/model_download_page.dart';
import 'package:smart_knowledge_base/features/note_detail/note_detail_page.dart';
import 'package:smart_knowledge_base/features/note_editor/note_editor_page.dart';
import 'package:smart_knowledge_base/features/note_list/note_list_page.dart';
import 'package:smart_knowledge_base/features/search/search_page.dart';
import 'package:smart_knowledge_base/features/settings/settings_page.dart';
import 'package:smart_knowledge_base/features/trash/trash_page.dart';
import 'package:smart_knowledge_base/routes/app_routes.dart';
import 'package:smart_knowledge_base/shared/utils/text_utils.dart';
import 'package:smart_knowledge_base/shared/utils/vector_utils.dart';

void _expectNoExceptions(WidgetTester tester) {
  final err = tester.takeException();
  if (err != null) {
    final detail = err is FlutterError ? err.toStringDeep() : err.toString();
    fail('Unexpected Flutter exception:\n$detail');
  }
}

Widget _wrap(Widget child, {double textScale = 1.0}) {
  return GetMaterialApp(
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: FTheme(
        data: FThemes.neutral.dark.touch,
        child: c!,
      ),
    ),
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => null,
    );
    Get.testMode = true;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    Get.put<AppDatabase>(db, permanent: true);
    Get.put<EmbeddingService>(UnavailableEmbeddingService(), permanent: true);
    await db.insertNote(
      NotesCompanion.insert(title: '测试笔记', content: '测试正文内容'),
    );
  });

  tearDown(() async {
    await db.close();
    Get.reset();
  });

  testWidgets('SettingsPage full body renders cleanly at 390x844',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(const SettingsPage()));
    await tester.pumpAndSettle();
    expect(find.text('一键重建全部笔记语义索引'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'NoteListPage renders cleanly at 390x844 with folder, pin & favorite',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fid = await db.createFolder(name: '数据库复习');
    await db.setNoteFolder(noteId: 1, folderId: fid);
    await db.toggleNotePinned(1);
    await db.toggleNoteFavorite(1);

    await tester.pumpWidget(_wrap(const NoteListPage()));
    await tester.pumpAndSettle();
    expect(find.text('笔记'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SearchPage renders and keyword fallback returns hits cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(const SearchPage()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), '测试');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('测试笔记'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('NoteDetailPage renders cleanly at 390x844', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.parameters = {Routes.paramId: '1'};
    await tester.pumpWidget(_wrap(const NoteDetailPage()));
    await tester.pumpAndSettle();
    expect(find.text('测试笔记'), findsAtLeastNWidgets(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('NoteEditorPage renders cleanly at 390x844', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(const NoteEditorPage()));
    await tester.pumpAndSettle();
    expect(find.text('H2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TrashPage renders cleanly at 390x844', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await db.moveNoteToTrash(1);
    await tester.pumpWidget(_wrap(const TrashPage()));
    await tester.pumpAndSettle();
    expect(find.text('一键恢复'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('320px 窄屏 + 1.3x 大字体 + 极长边界输入零溢出回归', () {
    final longFolder50 = '超长文件夹名称测试数据库课程设计离线语义检索与回收站管理模块边界校验' * 2;
    final folder50 = longFolder50.substring(0, 50);
    final tag50 =
        '${'这是一个长度恰好达到五十个字符上限的标签名称用于验证窄屏大字体环境绝对不会横向溢出渲染异常'.substring(0, 44)}123456';
    const emojiTitle = '📝🔥🚀 数据库事务与索引边界测试 📝🔥🚀';
    final emojiContent = '${'a' * 99}📝🔥🚀\n\n## 二级标题\n- 列表内容测试';

    testWidgets('NoteListPage 在 320x568 + 1.3x 字体 + 50 字文件夹无溢出',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final fid = await db.createFolder(name: folder50);
      await db.updateNote(
        1,
        NotesCompanion(
          title: const Value(emojiTitle),
          content: Value(emojiContent),
        ),
      );
      await db.addTags(1, [tag50]);
      await db.setNoteFolder(noteId: 1, folderId: fid);
      await db.toggleNotePinned(1);
      await db.toggleNoteFavorite(1);

      await tester.pumpWidget(_wrap(const NoteListPage(), textScale: 1.3));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('NoteDetailPage 及历史版本弹窗在 320x568 + 1.3x 字体无溢出',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final fid = await db.createFolder(name: folder50);
      final vec = VectorUtils.encode([1.0, 0.0, 0.0]);
      await db.updateNote(
        1,
        NotesCompanion(
          title: const Value(emojiTitle),
          content: Value(emojiContent),
          embedding: Value(vec),
        ),
      );
      final id2 = await db.insertNote(
        NotesCompanion(
          title: const Value('相关笔记标题'),
          content: Value(emojiContent),
          embedding: Value(vec),
        ),
      );
      expect(id2, greaterThan(1));
      await db.addTags(1, [tag50]);
      await db.setNoteFolder(noteId: 1, folderId: fid);
      await db.insertRevisionSnapshot(
        noteId: 1,
        title: emojiTitle,
        content: emojiContent * 20,
      );

      Get.parameters = {Routes.paramId: '1'};
      await tester.pumpWidget(_wrap(const NoteDetailPage(), textScale: 1.3));
      // _computeRelatedNotes 使用 Isolate.run 在后台线程计算余弦相似度，需在 runAsync 中等待真实线程返回
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
      expect(find.text('语义相关笔记（离线 AI 推荐）'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 打开历史版本弹窗验证窄屏大字体下零横向溢出
      await tester.tap(find.byIcon(FLucideIcons.history));
      await tester.pumpAndSettle();
      expect(find.textContaining('历史版本'), findsOneWidget);
      _expectNoExceptions(tester);
    });

    testWidgets('NoteEditorPage 在 320x568 + 1.3x 字体 + 50 字标签无溢出',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await db.addTags(1, [tag50]);
      Get.parameters = {Routes.paramId: '1'};
      await tester.pumpWidget(_wrap(const NoteEditorPage(), textScale: 1.3));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('SearchPage 展开多标签筛选栏及无结果态在 320x568 + 1.3x 字体无溢出',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await db.addTags(1, [
        tag50,
        for (var i = 1; i <= 12; i++) '高频测试标签_$i',
      ]);

      await tester.pumpWidget(_wrap(const SearchPage(), textScale: 1.3));
      await tester.pumpAndSettle();

      // 展开筛选条件
      await tester.tap(find.text('筛选条件'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // 触发无结果态（同时带关键词提示条）
      await tester.enterText(find.byType(EditableText), '不存在的关键词XYZ');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('未找到相关笔记'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SettingsPage 及导出记录弹窗在 320x568 + 1.3x 字体无溢出',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await db.addExportRecord(
        exportScope: 'all',
        fileName: 'SmartKnowledgeBase_full_backup_20261224_extra_long_filename.md',
        noteCount: 128,
        fileSizeBytes: 1024 * 1024,
      );

      await tester.pumpWidget(_wrap(const SettingsPage(), textScale: 1.3));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('导出与备份记录'));
      await tester.tap(find.text('导出与备份记录'));
      await tester.pumpAndSettle();
      expect(find.textContaining('导出与备份记录（1）'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ModelDownloadPage 在 320x568 + 1.3x 字体无溢出',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(const ModelDownloadPage(), textScale: 1.3));
      await tester.pumpAndSettle();
      expect(find.text('下载嵌入模型'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('TrashPage 在 320x568 + 1.3x 字体 + 超长标签无溢出',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await db.updateNote(
        1,
        NotesCompanion(
          title: const Value(emojiTitle),
          content: Value(emojiContent),
        ),
      );
      await db.addTags(1, [tag50]);
      await db.moveNoteToTrash(1);

      await tester.pumpWidget(_wrap(const TrashPage(), textScale: 1.3));
      await tester.pumpAndSettle();
      expect(find.text('一键恢复'), findsOneWidget);
      _expectNoExceptions(tester);
    });
  });

  test('TextUtils.buildSafePreview preserves UTF-16 surrogate pairs at boundary',
      () {
    // 99 ASCII chars + 2-unit emoji 📝 (units 99, 100) + trailing text
    final input = '${'a' * 99}📝尾随内容';
    final preview = TextUtils.buildSafePreview(input, 100);
    // Must not end with lone high surrogate before '...'
    final body = preview.replaceFirst('...', '');
    expect(body.length, 99);
    expect(
      body.codeUnitAt(body.length - 1),
      isNot(inInclusiveRange(0xD800, 0xDBFF)),
    );
  });

  test('VectorUtils.decodeFloat64 handles unaligned non-zero-offset subviews',
      () {
    final encoded = VectorUtils.encode([1.5, -2.25, 3.75]);
    // Wrap inside a larger buffer at unaligned offset 3
    final padded = Uint8List(encoded.length + 5);
    padded.setRange(3, 3 + encoded.length, encoded);
    final subview = Uint8List.sublistView(padded, 3, 3 + encoded.length);
    final decoded = VectorUtils.decodeFloat64(subview);
    expect(decoded, [1.5, -2.25, 3.75]);
  });
}
