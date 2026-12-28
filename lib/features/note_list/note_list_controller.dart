import 'package:drift/drift.dart' show Value;
import 'package:get/get.dart' hide Value;

import '../../core/database/app_database.dart';
import '../../core/enum/note_filter_mode.dart';
import '../../core/enum/note_sort_mode.dart';
import '../../shared/utils/text_utils.dart';
import '../../theme/app_theme.dart';

/// 按分组标题聚合的笔记列表记录。
typedef NoteGroup = ({String title, List<Note> notes});

/// 笔记列表页控制器——管理笔记、文件夹筛选、置顶/收藏标记与回收站移入。
class NoteListController extends GetxController {
  final _notes = <Note>[].obs;
  final _isLoading = false.obs;
  final _tagsByNoteId = <int, List<String>>{}.obs;
  final _folders = <Folder>[].obs;
  final _marksByNoteId = <int, NoteMark>{}.obs;
  final _filterMode = NoteFilterMode.all.obs;
  final _selectedFolderId = Rxn<int>();
  final _sortMode = NoteSortMode.updatedAt.obs;
  final _trashCount = 0.obs;
  int _loadSeq = 0;

  static const List<String> _kGroupOrder = ['今天', '昨天', '本周', '本月', '更早'];

  /// 可选文件夹预设颜色。
  static const List<String> folderColorPresets = [
    '#6366F1',
    '#10B981',
    '#F59E0B',
    '#EF4444',
    '#06B6D4',
    '#EC4899',
  ];

  /// 全部笔记列表（未筛选）。
  List<Note> get notes => _notes;

  /// 是否正在加载。
  bool get isLoading => _isLoading.value;

  /// 全部文件夹列表。
  List<Folder> get folders => _folders;

  /// 当前筛选模式。
  NoteFilterMode get filterMode => _filterMode.value;

  /// 当前选中的文件夹 ID（仅在 [NoteFilterMode.folder] 下有效）。
  int? get selectedFolderId => _selectedFolderId.value;

  /// 当前列表排序模式。
  NoteSortMode get sortMode => _sortMode.value;

  /// 当前回收站中的笔记数量。
  int get trashCount => _trashCount.value;

  /// 获取某条笔记的标签列表。
  List<String> tagsForNote(int noteId) => _tagsByNoteId[noteId] ?? const [];

  /// 获取某条笔记的标记信息（文件夹、置顶、收藏）。
  NoteMark? markForNote(int noteId) => _marksByNoteId[noteId];

  /// 判断笔记是否置顶。
  bool isPinned(int noteId) => _marksByNoteId[noteId]?.isPinned ?? false;

  /// 判断笔记是否收藏。
  bool isFavorite(int noteId) => _marksByNoteId[noteId]?.isFavorite ?? false;

  /// 获取笔记所属的文件夹对象。
  Folder? folderForNote(int noteId) {
    final folderId = _marksByNoteId[noteId]?.folderId;
    if (folderId == null) return null;
    for (final folder in _folders) {
      if (folder.id == folderId) return folder;
    }
    return null;
  }

  /// 当前筛选条件下的笔记列表。
  List<Note> get filteredNotes {
    return switch (_filterMode.value) {
      NoteFilterMode.all => _notes.toList(),
      NoteFilterMode.favorites =>
        _notes.where((n) => isFavorite(n.id)).toList(),
      NoteFilterMode.folder => _notes
          .where((n) => _marksByNoteId[n.id]?.folderId == _selectedFolderId.value)
          .toList(),
    };
  }

  /// 将筛选后的笔记分组：置顶笔记单独置顶，其余按更新时间分组。
  List<NoteGroup> get noteGroups {
    final visible = filteredNotes;
    if (visible.isEmpty) return const [];

    final List<Note> pinned = [];
    final List<Note> unpinned = [];
    for (final note in visible) {
      if (isPinned(note.id)) {
        pinned.add(note);
      } else {
        unpinned.add(note);
      }
    }

    pinned.sort((a, b) {
      final pa = _marksByNoteId[a.id]?.pinnedAt ?? a.updatedAt;
      final pb = _marksByNoteId[b.id]?.pinnedAt ?? b.updatedAt;
      return pb.compareTo(pa);
    });

    final List<NoteGroup> groups = [];
    if (pinned.isNotEmpty) {
      groups.add((title: '置顶', notes: pinned));
    }

    if (unpinned.isEmpty) {
      return groups;
    }

    if (_sortMode.value == NoteSortMode.createdAt) {
      unpinned.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      groups.add((title: '按创建时间（最新优先）', notes: unpinned));
      return groups;
    }

    if (_sortMode.value == NoteSortMode.title) {
      unpinned.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
      groups.add((title: '按标题排序', notes: unpinned));
      return groups;
    }

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));
    final weekStart = todayStart.subtract(Duration(days: now.weekday - 1));
    final monthStart = DateTime(now.year, now.month, 1);

    final Map<String, List<Note>> rawGroups = {};
    for (final note in unpinned) {
      final noteDay = DateTime(
        note.updatedAt.year,
        note.updatedAt.month,
        note.updatedAt.day,
      );

      final String group;
      if (!noteDay.isBefore(todayStart)) {
        group = '今天';
      } else if (!noteDay.isBefore(yesterdayStart)) {
        group = '昨天';
      } else if (!noteDay.isBefore(weekStart)) {
        group = '本周';
      } else if (!noteDay.isBefore(monthStart)) {
        group = '本月';
      } else {
        group = '更早';
      }

      rawGroups.putIfAbsent(group, () => []).add(note);
    }

    for (final key in _kGroupOrder) {
      if (rawGroups.containsKey(key)) {
        groups.add((title: key, notes: rawGroups[key]!));
      }
    }
    return groups;
  }

  AppDatabase get _db => Get.find<AppDatabase>();

  @override
  void onInit() {
    super.onInit();
    loadNotes(showLoading: true);
  }

  /// 并行加载所有笔记、标签、文件夹、标记与未过期回收站计数，原子提交防并发闪屏。
  ///
  /// [showLoading] 仅在首次冷加载时传 `true`，增量刷新静默更新避免列表闪屏与回顶。
  Future<void> loadNotes({bool showLoading = false}) async {
    final seq = ++_loadSeq;
    if (showLoading) {
      _isLoading.value = true;
    }
    try {
      final results = await Future.wait([
        _db.getAllNotes(),
        _db.getAllTags(),
        _db.getAllFolders(),
        _db.getAllNoteMarks(),
        _db.getActiveTrashCount(),
      ]);
      if (seq != _loadSeq || isClosed) return;

      final notes = results[0] as List<Note>;
      final allTags = results[1] as List<Tag>;
      final folders = results[2] as List<Folder>;
      final allMarks = results[3] as List<NoteMark>;
      final trashCount = results[4] as int;

      final Map<int, List<String>> tagMap = {};
      for (final tag in allTags) {
        tagMap.putIfAbsent(tag.noteId, () => []).add(tag.name);
      }
      final Map<int, NoteMark> markMap = {
        for (final mark in allMarks) mark.noteId: mark,
      };

      // 同一同步块内批量提交，同一帧只触发一次重建
      _notes.value = notes;
      _tagsByNoteId.value = tagMap;
      _folders.value = folders;
      _marksByNoteId.value = markMap;
      _trashCount.value = trashCount;

      if (_filterMode.value == NoteFilterMode.folder &&
          !folders.any((f) => f.id == _selectedFolderId.value)) {
        selectAllFilter();
      }
    } finally {
      if (showLoading && seq == _loadSeq && !isClosed) {
        _isLoading.value = false;
      }
    }
  }

  /// 切换到「全部」筛选。
  void selectAllFilter() {
    _filterMode.value = NoteFilterMode.all;
    _selectedFolderId.value = null;
  }

  /// 切换到「收藏」筛选。
  void selectFavoritesFilter() {
    _filterMode.value = NoteFilterMode.favorites;
    _selectedFolderId.value = null;
  }

  /// 切换到指定文件夹筛选。
  void selectFolderFilter(int folderId) {
    _filterMode.value = NoteFilterMode.folder;
    _selectedFolderId.value = folderId;
  }

  /// 切换列表排序方式。
  void setSortMode(NoteSortMode mode) {
    _sortMode.value = mode;
  }

  /// 创建笔记副本（单事务批量复制正文、向量、标签、所属文件夹与收藏标记）。
  Future<void> duplicateNote(int noteId) async {
    try {
      String? createdTitle;
      await _db.transaction(() async {
        final orig = await _db.getNoteById(noteId);
        if (orig == null) return;

        const suffix = ' (副本)';
        final maxBaseLen = 200 - suffix.length;
        final baseTitle = TextUtils.safeTruncateUtf16(orig.title, maxBaseLen);
        final newTitle = '$baseTitle$suffix';

        final origTags = await _db.getTagsByNoteId(noteId);
        final origMark = await _db.getNoteMarkByNoteId(noteId);

        final now = DateTime.now();
        final newId = await _db.insertNote(
          NotesCompanion(
            title: Value(newTitle),
            content: Value(orig.content),
            embedding: Value(orig.embedding),
            embeddingBackend: Value(orig.embeddingBackend),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

        if (origTags.isNotEmpty) {
          await _db.batch((b) {
            b.insertAll(
              _db.tags,
              origTags
                  .map(
                    (t) => TagsCompanion.insert(
                      noteId: newId,
                      name: t.name,
                      source: Value(t.source),
                    ),
                  )
                  .toList(),
            );
          });
        }

        final rawFolderId = origMark?.folderId;
        final validFolderId = (rawFolderId != null &&
                await _db.getFolderById(rawFolderId) != null)
            ? rawFolderId
            : null;
        final copyFav = origMark?.isFavorite ?? false;
        if (validFolderId != null || copyFav) {
          await _db.into(_db.noteMarks).insert(
                NoteMarksCompanion.insert(
                  noteId: newId,
                  folderId: Value(validFolderId),
                  isFavorite: Value(copyFav),
                  updatedAt: Value(now),
                ),
              );
        }
        createdTitle = newTitle;
      });

      if (createdTitle == null) return;
      await loadNotes();
      Get.snackbar(
        '已创建副本',
        '已复制为「$createdTitle」',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      Get.snackbar(
        '创建副本失败',
        '请稍后重试',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// 新建文件夹。
  Future<bool> createFolder({
    required String name,
    String description = '',
    String colorHex = FoldersDao.defaultFolderColorHex,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      Get.snackbar('提示', '文件夹名称不能为空');
      return false;
    }
    if (trimmed.length > FoldersDao.maxFolderNameLength) {
      Get.snackbar('提示', '文件夹名称不能超过 ${FoldersDao.maxFolderNameLength} 个字符');
      return false;
    }
    try {
      await _db.createFolder(
        name: trimmed,
        description: description,
        colorHex: colorHex,
        sortOrder: _folders.length,
      );
      await loadNotes();
      return true;
    } catch (e) {
      final msg = e.toString().contains('UNIQUE')
          ? '已存在同名文件夹「$trimmed」'
          : '创建文件夹失败，请重试';
      Get.snackbar('创建失败', msg);
      return false;
    }
  }

  /// 重命名文件夹。
  Future<bool> renameFolder({
    required int folderId,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) {
      Get.snackbar('提示', '文件夹名称不能为空');
      return false;
    }
    if (trimmed.length > FoldersDao.maxFolderNameLength) {
      Get.snackbar('提示', '文件夹名称不能超过 ${FoldersDao.maxFolderNameLength} 个字符');
      return false;
    }
    try {
      await _db.updateFolder(folderId: folderId, name: trimmed);
      await loadNotes();
      return true;
    } catch (e) {
      final msg = e.toString().contains('UNIQUE')
          ? '已存在同名文件夹「$trimmed」'
          : '修改文件夹名称失败，请重试';
      Get.snackbar('修改失败', msg);
      return false;
    }
  }

  /// 删除文件夹（笔记自动保留为未分类）。
  Future<void> deleteFolder(int folderId) async {
    await _db.deleteFolder(folderId);
    await loadNotes();
    Get.snackbar('提示', '文件夹已删除，其中笔记保留在「全部」中');
  }

  /// 切换指定笔记的置顶状态。
  Future<void> togglePinned(int noteId) async {
    final pinned = await _db.toggleNotePinned(noteId);
    await loadNotes();
    Get.snackbar(
      '提示',
      pinned ? '笔记已置顶' : '已取消置顶',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// 切换指定笔记的收藏状态。
  Future<void> toggleFavorite(int noteId) async {
    final fav = await _db.toggleNoteFavorite(noteId);
    await loadNotes();
    Get.snackbar(
      '提示',
      fav ? '已加入收藏' : '已取消收藏',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// 设置笔记所属文件夹（传 null 表示移出文件夹）。
  Future<void> assignFolder({
    required int noteId,
    required int? folderId,
  }) async {
    await _db.setNoteFolder(noteId: noteId, folderId: folderId);
    await loadNotes();
  }

  /// 单事务将笔记移入回收站（30 天内可恢复）。
  Future<void> deleteNote(int id) async {
    await _db.moveNoteToTrash(id);
    await loadNotes();
    Get.snackbar(
      '已移入回收站',
      '可在回收站中 30 天内一键恢复',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// 生成笔记内容的 UTF-16 安全预览文字。
  String notePreview(Note note) {
    return TextUtils.buildSafePreview(
      note.content,
      AppTheme.constants.summaryMaxChars,
      emptyFallback: '无内容',
    );
  }
}
