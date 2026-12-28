import 'dart:isolate';

import 'package:get/get.dart';

import '../../core/database/app_database.dart';
import '../../core/embedding/embedding_service.dart';
import '../../shared/utils/export_helper.dart';
import '../../shared/utils/vector_utils.dart';
import '../note_list/note_list_controller.dart';

/// 语义相关笔记推荐条目。
typedef RelatedNote = ({Note note, double similarity});

/// 笔记详情页控制器——加载笔记、标签、置顶/收藏/文件夹归属、语义相关笔记，并支持移入回收站。
class NoteDetailController extends GetxController {
  final _note = Rxn<Note>();
  final _tags = <Tag>[].obs;
  final _noteMark = Rxn<NoteMark>();
  final _folders = <Folder>[].obs;
  final _relatedNotes = <RelatedNote>[].obs;
  final _revisions = <NoteRevision>[].obs;
  final _revisionCount = 0.obs;
  final _historyIds = <int>[].obs;
  final _isLoading = true.obs;
  final _wordCount = 0.obs;

  int _loadSeq = 0;
  bool _isNavigating = false;
  bool _isDeleting = false;

  static const double _kRelatedThreshold = 0.35;
  static const int _kMaxRelatedNotes = 3;

  /// 当前笔记。
  Note? get note => _note.value;

  /// 是否正在初次加载笔记。
  bool get isLoading => _isLoading.value;

  /// 当前笔记关联的标签列表。
  List<Tag> get tags => _tags;

  /// 当前笔记的归属与标记记录。
  NoteMark? get noteMark => _noteMark.value;

  /// 全部可选文件夹列表。
  List<Folder> get folders => _folders;

  /// 基于本地向量余弦相似度算出的相关笔记（Top 3）。
  List<RelatedNote> get relatedNotes => _relatedNotes;

  /// 当前笔记的本地历史版本列表（点击历史弹窗时按需加载）。
  List<NoteRevision> get revisions => _revisions;

  /// 当前笔记的历史版本数量（进入详情页时仅查聚合 COUNT，不拉大正文）。
  int get revisionCount => _revisionCount.value;

  /// 是否存在页内跳转历史（响应式，用于相关笔记跳转后逐级返回）。
  bool get hasHistory => _historyIds.isNotEmpty;

  /// 当前笔记是否置顶。
  bool get isPinned => _noteMark.value?.isPinned ?? false;

  /// 当前笔记是否收藏。
  bool get isFavorite => _noteMark.value?.isFavorite ?? false;

  /// 当前笔记是否已建立本地语义索引。
  bool get isIndexed {
    final emb = _note.value?.embedding;
    return emb != null && emb.isNotEmpty;
  }

  /// 当前笔记有效字数（在 [loadNote] 时缓存，避免每帧正则扫描）。
  int get wordCount => _wordCount.value;

  /// 预计阅读时长（分钟，按 300 字/分钟估算；空笔记返回 0）。
  int get estimatedReadMinutes =>
      _wordCount.value == 0 ? 0 : (_wordCount.value / 300).ceil().clamp(1, 999);

  /// 当前笔记所属文件夹对象。
  Folder? get currentFolder {
    final folderId = _noteMark.value?.folderId;
    if (folderId == null) return null;
    for (final folder in _folders) {
      if (folder.id == folderId) return folder;
    }
    return null;
  }

  AppDatabase get _db => Get.find<AppDatabase>();

  /// 根据 ID 加载笔记及其标签、标记、可选文件夹与语义相关推荐。
  ///
  /// 通过递增序列号丢弃过期并发请求，并统一更新响应式字段避免旧标签闪屏。
  Future<void> loadNote(int id) async {
    final seq = ++_loadSeq;
    if (_note.value == null) {
      _isLoading.value = true;
    }

    try {
      final note = await _db.getNoteById(id);
      if (seq != _loadSeq || isClosed) return;

      final folders = await _db.getAllFolders();
      if (seq != _loadSeq || isClosed) return;

      if (note == null) {
        _folders.value = folders;
        _note.value = null;
        _wordCount.value = 0;
        _tags.clear();
        _noteMark.value = null;
        _relatedNotes.clear();
        _revisions.clear();
        _revisionCount.value = 0;
        return;
      }

      final tags = await _db.getTagsByNoteId(note.id);
      final noteMark = await _db.getNoteMarkByNoteId(note.id);
      final revCount = await _db.getRevisionCountForNote(note.id);
      if (seq != _loadSeq || isClosed) return;

      _folders.value = folders;
      _tags.value = tags;
      _noteMark.value = noteMark;
      _revisions.clear();
      _revisionCount.value = revCount;
      _wordCount.value = note.content.replaceAll(RegExp(r'\s+'), '').length;
      _note.value = note;

      final related = await _computeRelatedNotes(note);
      if (seq != _loadSeq || isClosed) return;
      _relatedNotes.value = related;
    } finally {
      if (seq == _loadSeq && !isClosed) {
        _isLoading.value = false;
      }
    }
  }

  /// 从相关笔记卡片跳转到另一篇笔记（保留返回栈，防重入）。
  Future<void> openRelatedNote(int targetId) async {
    if (_isNavigating) return;
    final currentId = _note.value?.id;
    if (currentId == null || currentId == targetId) return;

    _isNavigating = true;
    try {
      _historyIds.add(currentId);
      await loadNote(targetId);
    } finally {
      _isNavigating = false;
    }
  }

  /// 处理返回：若有相关笔记跳转栈则退回上一篇，否则返回 `false` 交由页面退出。
  Future<bool> handleBack() async {
    if (_isNavigating) return true;
    _isNavigating = true;
    try {
      while (_historyIds.isNotEmpty) {
        final prevId = _historyIds.removeLast();
        final existing = await _db.getNoteById(prevId);
        if (isClosed) return false;
        if (existing != null) {
          await loadNote(prevId);
          return true;
        }
      }
      return false;
    } finally {
      _isNavigating = false;
    }
  }

  /// 利用轻量投影查询 + 后台 [Isolate.run] 离线计算 Top 3 语义相关笔记，避免阻塞 UI 帧。
  Future<List<RelatedNote>> _computeRelatedNotes(Note current) async {
    final currentEmb = current.embedding;
    if (currentEmb == null || currentEmb.isEmpty) {
      return const [];
    }

    try {
      final candidates = await _db.getNoteEmbeddingIndex();
      if (candidates.length <= 1) return const [];

      final currentId = current.id;
      final topHits = await Isolate.run(() {
        final currentVec = VectorUtils.decodeFloat64(currentEmb);
        final scored = <({int id, double similarity})>[];

        for (final item in candidates) {
          if (item.id == currentId) continue;
          try {
            final otherVec = VectorUtils.decodeFloat64(item.embedding);
            if (otherVec.length != currentVec.length) continue;
            final sim = VectorUtils.cosineSimilarity(currentVec, otherVec);
            if (sim >= _kRelatedThreshold) {
              scored.add((id: item.id, similarity: sim));
            }
          } catch (_) {
            // 跳过格式异常的单条向量
          }
        }

        scored.sort((a, b) => b.similarity.compareTo(a.similarity));
        return scored.length > _kMaxRelatedNotes
            ? scored.sublist(0, _kMaxRelatedNotes)
            : scored;
      });

      if (topHits.isEmpty || isClosed) return const [];
      final fetched = await _db.getNotesByIds(topHits.map((e) => e.id));
      final noteMap = {for (final n in fetched) n.id: n};
      return [
        for (final hit in topHits)
          if (noteMap[hit.id] case final note?)
            (note: note, similarity: hit.similarity),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// 按需加载当前笔记的全部历史版本快照（仅在打开历史弹窗时读取完整正文）。
  Future<List<NoteRevision>> loadRevisionsForCurrentNote() async {
    final id = _note.value?.id;
    if (id == null) return const [];
    final list = await _db.getRevisionsForNote(id);
    if (isClosed) return const [];
    _revisions.value = list;
    _revisionCount.value = list.length;
    return list;
  }

  /// 切换当前笔记置顶状态。
  Future<void> togglePinned() async {
    final id = _note.value?.id;
    if (id == null) return;
    await _db.toggleNotePinned(id);
    if (isClosed) return;
    final updatedMark = await _db.getNoteMarkByNoteId(id);
    if (isClosed) return;
    _noteMark.value = updatedMark;
    _refreshList();
  }

  /// 切换当前笔记收藏状态。
  Future<void> toggleFavorite() async {
    final id = _note.value?.id;
    if (id == null) return;
    await _db.toggleNoteFavorite(id);
    if (isClosed) return;
    final updatedMark = await _db.getNoteMarkByNoteId(id);
    if (isClosed) return;
    _noteMark.value = updatedMark;
    _refreshList();
  }

  /// 设置当前笔记所属文件夹。
  Future<void> assignFolder(int? folderId) async {
    final id = _note.value?.id;
    if (id == null) return;
    await _db.setNoteFolder(noteId: id, folderId: folderId);
    if (isClosed) return;
    final updatedMark = await _db.getNoteMarkByNoteId(id);
    if (isClosed) return;
    _noteMark.value = updatedMark;
    _refreshList();
  }

  /// 单事务回滚当前笔记到指定历史版本，并异步刷新语义向量。
  Future<void> restoreRevision(NoteRevision rev) async {
    final id = _note.value?.id;
    if (id == null) return;
    final ok = await _db.restoreNoteToRevision(
      noteId: id,
      revisionId: rev.id,
    );
    if (!ok || isClosed) return;

    await loadNote(id);
    if (isClosed) return;
    _refreshList();
    _recomputeEmbeddingAsync(id, rev.titleSnapshot, rev.contentSnapshot);

    Get.snackbar(
      '已回滚历史版本',
      '已恢复至 v${rev.revisionNo}（原版本已自动留档备份）',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// 导出当前单篇笔记为 .md 文件并写入 `export_records` 流水表。
  Future<void> exportCurrentNote() async {
    final current = _note.value;
    if (current == null) return;
    try {
      final res = await ExportHelper.exportNote(current.title, current.content);
      await _db.addExportRecord(
        exportScope: 'single',
        fileName: res.fileName,
        noteCount: res.noteCount,
        fileSizeBytes: res.fileSizeBytes,
      );
    } catch (_) {
      if (!isClosed) {
        Get.snackbar('导出失败', '无法生成导出文件，请重试');
      }
    }
  }

  Future<void> _recomputeEmbeddingAsync(
    int noteId,
    String title,
    String content,
  ) async {
    try {
      if (!Get.isRegistered<EmbeddingService>()) return;
      final svc = Get.find<EmbeddingService>();
      if (!svc.isAvailable) return;
      final text = '$title\n\n$content'.trim();
      if (text.isEmpty) return;
      final vec = await svc.embed(text);
      await _db.updateEmbedding(noteId, VectorUtils.encode(vec), svc.backendName);
    } catch (_) {}
  }

  /// 单事务将当前笔记移入回收站，优先退回阅读历史栈，否则安全关闭页面。
  Future<void> deleteNote() async {
    if (_isDeleting) return;
    final id = _note.value?.id;
    if (id == null) return;

    _isDeleting = true;
    try {
      await _db.moveNoteToTrash(id);
      _refreshList();
      if (isClosed) return;
      final backedToPrev = await handleBack();
      if (isClosed) return;
      if (!backedToPrev) {
        Get.back(closeOverlays: true);
      }
      Get.snackbar(
        '已移入回收站',
        '可在回收站中 30 天内一键恢复',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isDeleting = false;
    }
  }

  void _refreshList() {
    if (Get.isRegistered<NoteListController>()) {
      Get.find<NoteListController>().loadNotes();
    }
  }
}
