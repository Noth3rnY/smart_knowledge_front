import 'dart:convert';

import 'package:get/get.dart';

import '../../core/database/app_database.dart';
import '../note_list/note_list_controller.dart';

/// 回收站页面控制器——管理已删除笔记快照的查看、恢复与彻底清理。
class TrashController extends GetxController {
  final _trashNotes = <TrashNote>[].obs;
  final _isLoading = false.obs;
  final _isProcessing = false.obs;

  /// 当前回收站中的所有快照记录。
  List<TrashNote> get trashNotes => _trashNotes;

  /// 是否正在加载数据。
  bool get isLoading => _isLoading.value;

  /// 是否正在执行恢复或清理操作（用于防连点）。
  bool get isProcessing => _isProcessing.value;

  AppDatabase get _db => Get.find<AppDatabase>();

  @override
  void onInit() {
    super.onInit();
    loadTrash();
  }

  /// 清理已过期记录并重新加载回收站列表。
  Future<void> loadTrash() async {
    _isLoading.value = true;
    try {
      await _db.purgeExpiredTrashNotes();
      if (isClosed) return;
      final list = await _db.getAllTrashNotes();
      if (isClosed) return;
      _trashNotes.value = list;
    } finally {
      if (!isClosed) {
        _isLoading.value = false;
      }
    }
  }

  /// 单事务一键无损恢复单条笔记（含原始编辑时间、语义向量、标签及归属标记）。
  Future<void> restoreNote(TrashNote item) async {
    if (_isProcessing.value) return;
    _isProcessing.value = true;
    try {
      final restoredId = await _db.restoreNoteFromTrash(item.id);
      if (restoredId == null) return;

      _refreshNoteList();
      if (isClosed) return;
      _trashNotes.removeWhere((t) => t.id == item.id);
      Get.snackbar(
        '已恢复',
        '「${item.title}」已无损恢复到笔记列表',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (!isClosed) {
        _isProcessing.value = false;
      }
    }
  }

  /// 彻底删除单条回收站记录。
  Future<void> deletePermanently(TrashNote item) async {
    if (_isProcessing.value) return;
    _isProcessing.value = true;
    try {
      await _db.deleteTrashNotePermanently(item.id);
      _refreshNoteList();
      if (isClosed) return;
      _trashNotes.removeWhere((t) => t.id == item.id);
      Get.snackbar(
        '已彻底删除',
        '「${item.title}」已永久移除',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (!isClosed) {
        _isProcessing.value = false;
      }
    }
  }

  /// 清空整个回收站。
  Future<void> clearAll() async {
    if (_isProcessing.value) return;
    _isProcessing.value = true;
    try {
      await _db.clearTrash();
      _refreshNoteList();
      if (isClosed) return;
      _trashNotes.clear();
      Get.snackbar(
        '回收站已清空',
        '所有已删除笔记已永久清理',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (!isClosed) {
        _isProcessing.value = false;
      }
    }
  }

  /// 解析回收站记录中的标签名称列表（兼容对象格式与旧纯字符串数组）。
  List<String> decodeTags(String tagsSnapshot) {
    try {
      final dynamic decoded = jsonDecode(tagsSnapshot);
      if (decoded is! List) return const [];
      final List<String> names = [];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final name = (item['name'] ?? '').toString().trim();
          if (name.isNotEmpty) names.add(name);
        } else {
          final name = item.toString().trim();
          if (name.isNotEmpty) names.add(name);
        }
      }
      return names;
    } catch (_) {
      return const [];
    }
  }

  /// 计算距离过期清理的剩余天数（向上取整，范围 1..30）。
  int remainingDays(DateTime expireAt) {
    final diffSeconds = expireAt.difference(DateTime.now()).inSeconds;
    if (diffSeconds <= 0) return 1;
    final days = (diffSeconds / Duration.secondsPerDay).ceil();
    return days.clamp(1, TrashNotesDao.defaultRetentionDays);
  }

  void _refreshNoteList() {
    if (Get.isRegistered<NoteListController>()) {
      Get.find<NoteListController>().loadNotes();
    }
  }
}
