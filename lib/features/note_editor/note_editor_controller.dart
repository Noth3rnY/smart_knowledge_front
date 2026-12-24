import 'package:get/get.dart' hide Value;
import 'package:drift/drift.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/database/app_database.dart';
import '../../core/embedding/embedding_constants.dart';
import '../../core/embedding/embedding_service.dart';
import '../../core/enum/tag_source.dart';
import '../../core/llm/tag_generation_service.dart';
import '../../shared/utils/vector_utils.dart';
import '../note_list/note_list_controller.dart';

class NoteEditorController extends GetxController {
  final titleController = ''.obs;
  final contentController = ''.obs;
  final _isSaving = false.obs;
  final _noteId = Rxn<int>();
  final _tags = <String>[].obs;
  final _tagSources = <String, String>{};
  final newTagText = ''.obs;
  final _isPreview = false.obs;
  final _isGeneratingTags = false.obs;

  bool get isSaving => _isSaving.value;
  int? get noteId => _noteId.value;
  bool get isEditing => _noteId.value != null;
  List<String> get tags => _tags;
  bool get isPreview => _isPreview.value;
  bool get isGeneratingTags => _isGeneratingTags.value;
  bool get canGenerateTags =>
      Get.isRegistered<TagGenerationService>() && !_isGeneratingTags.value;

  AppDatabase get _db => Get.find<AppDatabase>();

  /// 切换编辑/预览模式
  void togglePreview() => _isPreview.toggle();

  /// 如果是编辑模式，加载已有笔记及其标签（保留原标签来源 manual/llm）。
  Future<void> loadNote(int id) async {
    _noteId.value = id;
    final note = await _db.getNoteById(id);
    if (isClosed) return;
    if (note != null) {
      titleController.value = note.title;
      contentController.value = note.content;
      final existingTags = await _db.getTagsByNoteId(id);
      if (isClosed) return;
      _tagSources
        ..clear()
        ..addEntries(existingTags.map((t) => MapEntry(t.name, t.source)));
      _tags.value = existingTags.map((t) => t.name).toList();
    }
  }

  /// 添加标签
  void addTag(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || _tags.contains(trimmed)) return;
    if (trimmed.length > 50) {
      Get.snackbar('提示', '单个标签长度不能超过 50 个字符');
      return;
    }
    if (_tags.length >= 10) {
      Get.snackbar('提示', '最多添加 10 个标签');
      return;
    }
    _tagSources[trimmed] = TagSource.manual.value;
    _tags.add(trimmed);
    newTagText.value = '';
  }

  /// 移除标签
  void removeTag(String name) {
    _tags.remove(name);
    _tagSources.remove(name);
  }

  /// 调用 LLM 自动生成标签（用户手动点击按钮触发）。
  Future<void> generateTags() async {
    if (!Get.isRegistered<TagGenerationService>()) {
      Get.snackbar('提示', 'LLM 服务未就绪');
      return;
    }

    final title = titleController.value.trim();
    final content = contentController.value.trim();
    if (title.isEmpty && content.isEmpty) {
      Get.snackbar('提示', '请先输入笔记内容');
      return;
    }

    _isGeneratingTags.value = true;
    try {
      final service = Get.find<TagGenerationService>();
      final generated = await service.generateTags(
        title,
        content,
        existingTags: _tags.toList(),
      );
      if (isClosed) return;

      // 合并标签（去重、限长、最多 10 个，并标记为 llm 来源）
      int addedCount = 0;
      for (final tag in generated) {
        final t = tag.trim();
        if (t.isNotEmpty &&
            t.length <= 50 &&
            !_tags.contains(t) &&
            _tags.length < 10) {
          _tagSources[t] = TagSource.llm.value;
          _tags.add(t);
          addedCount++;
        }
      }

      Get.snackbar(
        '标签生成完成',
        addedCount > 0 ? '已新增 $addedCount 个标签' : '现有标签已完整覆盖内容',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      if (!isClosed) {
        Get.snackbar(
          '标签生成失败',
          e.toString().replaceFirst('Exception: ', ''),
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      if (!isClosed) {
        _isGeneratingTags.value = false;
      }
    }
  }

  /// 保存后自动打标签（fire-and-forget，落库事务内重查 DB 现有标签去重并刷新列表）。
  Future<void> _autoGenerateTags(
    int targetNoteId,
    String title,
    String content,
    List<String> initialTags,
  ) async {
    if (!Get.isRegistered<TagGenerationService>()) return;
    final autoTag =
        GetStorage().read<bool>(EmbeddingConstants.keyAutoTag) ?? false;
    if (!autoTag) return;

    try {
      final service = Get.find<TagGenerationService>();
      final generated = await service.generateTags(
        title,
        content,
        existingTags: initialTags,
      );

      final inserted = await _db.transaction(() async {
        // 校验笔记未被移入回收站，避免 PRAGMA foreign_keys = ON 触发外键违例
        if (await _db.getNoteById(targetNoteId) == null) return false;
        final dbTags = await _db.getTagsByNoteId(targetNoteId);
        final existingNames = dbTags.map((t) => t.name).toSet();
        final remainingSlots = (10 - existingNames.length).clamp(0, 10);
        if (remainingSlots == 0) return false;

        final validNew = generated
            .map((e) => e.trim())
            .where((e) =>
                e.isNotEmpty && e.length <= 50 && !existingNames.contains(e))
            .toSet()
            .take(remainingSlots)
            .toList();
        if (validNew.isEmpty) return false;

        await _db.addTags(targetNoteId, validNew, source: TagSource.llm.value);
        return true;
      });

      if (inserted && Get.isRegistered<NoteListController>()) {
        Get.find<NoteListController>().loadNotes();
      }
    } catch (_) {
      // 静默失败——自动标签是增强功能
    }
  }

  /// 保存笔记（单事务原子新建或更新；若原笔记已被删除则转为新建保住内容）。
  Future<void> save() async {
    if (_isSaving.value) return;

    final title = titleController.value.trim();
    final content = contentController.value.trim();

    if (title.isEmpty) {
      Get.snackbar('错误', '标题不能为空');
      return;
    }
    if (title.length > 200) {
      Get.snackbar('错误', '标题不能超过 200 个字符');
      return;
    }

    _isSaving.value = true;
    try {
      final validTags = _tags
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty && t.length <= 50)
          .toList();
      final sourceSnapshot = Map<String, String>.from(_tagSources);

      final savedId = await _db.transaction(() async {
        final entry = NotesCompanion(
          title: Value(title),
          content: Value(content),
          updatedAt: Value(DateTime.now()),
        );

        final int id;
        if (_noteId.value != null) {
          final targetId = _noteId.value!;
          final existing = await _db.getNoteById(targetId);
          if (existing == null) {
            // 原笔记已被移除时转为新建保存，保住用户编辑内容且不违背外键约束
            id = await _db.insertNote(entry);
          } else {
            id = targetId;
            if (existing.title != title || existing.content != content) {
              await _db.insertRevisionSnapshot(
                noteId: id,
                title: existing.title,
                content: existing.content,
              );
            }
            await _db.updateNote(id, entry);
            await _db.removeTagsByNoteId(id);
          }
        } else {
          id = await _db.insertNote(entry);
        }

        if (validTags.isNotEmpty) {
          await _db.batch((b) {
            b.insertAll(
              _db.tags,
              validTags
                  .map(
                    (name) => TagsCompanion.insert(
                      noteId: id,
                      name: name,
                      source: Value(
                        sourceSnapshot[name] ?? TagSource.manual.value,
                      ),
                    ),
                  )
                  .toList(),
            );
          });
        }
        return id;
      });

      if (!isClosed) {
        _noteId.value = savedId;
      }

      // 异步触发嵌入计算与自动标签（fire-and-forget，不阻塞保存返回）
      _computeEmbedding(savedId, title, content);
      _autoGenerateTags(savedId, title, content, validTags);

      if (!isClosed) {
        Get.back(result: true, closeOverlays: true);
      }
    } catch (_) {
      if (!isClosed) {
        Get.snackbar(
          '保存失败',
          '写入本地数据库失败，请重试',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      if (!isClosed) {
        _isSaving.value = false;
      }
    }
  }

  /// 后台计算文本嵌入向量并写入数据库。
  ///
  /// 全程 try/catch，失败静默——嵌入是增强功能，笔记已成功保存。
  Future<void> _computeEmbedding(
    int noteId,
    String title,
    String content,
  ) async {
    try {
      if (!Get.isRegistered<EmbeddingService>()) return;
      final embeddingService = Get.find<EmbeddingService>();
      if (!embeddingService.isAvailable) return;

      // 拼接标题和内容以获取更丰富的语义
      final textToEmbed = '$title\n\n$content';
      if (textToEmbed.trim().isEmpty) return;

      final vector = await embeddingService.embed(textToEmbed);

      final bytes = VectorUtils.encode(vector);
      await _db.updateEmbedding(
        noteId,
        bytes,
        embeddingService.backendName,
      );
    } catch (_) {
      // 静默失败——嵌入仅用于增强语义搜索，不影响基本笔记功能
    }
  }
}
