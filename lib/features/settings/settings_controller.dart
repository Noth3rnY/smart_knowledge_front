import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/database/app_database.dart';
import '../../core/embedding/embedding_constants.dart';
import '../../core/embedding/embedding_service.dart';
import '../../core/enum/embedding_backend.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../main.dart' show reinitEmbeddingService;
import '../../shared/utils/export_helper.dart';
import '../../shared/utils/vector_utils.dart';

/// 设置页控制器——管理 LLM API 配置、嵌入后端选择、语义索引重建、自动标签与全量导出。
class SettingsController extends GetxController {
  /// 跨页面实例共享的响应式重建互斥锁与进度文案，避免退出重进设置页时按钮永久锁死。
  static final _globalRebuilding = false.obs;
  static final _globalRebuildProgress = ''.obs;

  final apiKeyController = TextEditingController();
  final baseUrlController = TextEditingController();
  final modelNameController = TextEditingController();

  final _embeddingBackend = EmbeddingBackend.auto.value.obs;
  String get embeddingBackend => _embeddingBackend.value;

  final _autoTag = false.obs;
  bool get autoTag => _autoTag.value;

  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  final _activeBackendLabel = '检测中...'.obs;
  String get activeBackendLabel => _activeBackendLabel.value;

  final _isEmbeddingReady = false.obs;
  bool get isEmbeddingReady => _isEmbeddingReady.value;

  final _totalNoteCount = 0.obs;
  int get totalNoteCount => _totalNoteCount.value;

  final _indexedNoteCount = 0.obs;
  int get indexedNoteCount => _indexedNoteCount.value;

  bool get isRebuildingIndex => _globalRebuilding.value;

  final _isSwitchingBackend = false.obs;
  bool get isSwitchingBackend => _isSwitchingBackend.value;

  String get rebuildProgressText => _globalRebuildProgress.value;

  final _isExportingAll = false.obs;
  bool get isExportingAll => _isExportingAll.value;

  final _exportRecords = <ExportRecord>[].obs;
  List<ExportRecord> get exportRecords => _exportRecords;

  final _secureStorage = SecureStorageService();
  final _box = GetStorage();
  Timer? _credentialDebounce;
  bool _cancelRebuildRequested = false;

  AppDatabase get _db => Get.find<AppDatabase>();

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  @override
  void onClose() {
    _cancelRebuildRequested = true;
    _credentialDebounce?.cancel();
    apiKeyController.dispose();
    baseUrlController.dispose();
    modelNameController.dispose();
    super.onClose();
  }

  /// 从存储加载当前设置与索引状态。
  Future<void> loadSettings() async {
    _isLoading.value = true;

    final apiKey = await _secureStorage.getApiKey();
    if (isClosed) return;
    if (apiKey != null) {
      apiKeyController.text = apiKey;
    }

    final baseUrl = await _secureStorage.getBaseUrl();
    if (isClosed) return;
    baseUrlController.text = baseUrl ?? 'https://api.deepseek.com/v1';

    modelNameController.text =
        _box.read<String>(EmbeddingConstants.keyLlmModelName) ?? 'deepseek-v4-flash';

    _embeddingBackend.value =
        _box.read<String>(EmbeddingConstants.keyPreferredBackend) ??
            EmbeddingBackend.auto.value;

    _autoTag.value =
        _box.read<bool>(EmbeddingConstants.keyAutoTag) ?? false;

    await refreshIndexStats();
    if (isClosed) return;
    _isLoading.value = false;
  }

  /// 刷新当前生效的嵌入后端与已建索引统计。
  Future<void> refreshIndexStats() async {
    if (isClosed) return;

    if (Get.isRegistered<EmbeddingService>()) {
      final service = Get.find<EmbeddingService>();
      _isEmbeddingReady.value = service.isAvailable;
      _activeBackendLabel.value = switch (service.backendName) {
        EmbeddingConstants.backendLiteRt when service.isAvailable =>
          'LiteRT 本地离线（EmbeddingGemma-300M）',
        EmbeddingConstants.backendApi when service.isAvailable =>
          '远程 API 嵌入服务',
        _ => '未就绪（仅关键词搜索）',
      };
    } else {
      _isEmbeddingReady.value = false;
      _activeBackendLabel.value = '未初始化';
    }

    final stats = await _db.getNoteIndexStats();
    final recentExports = await _db.getRecentExportRecords();
    if (isClosed) return;
    _totalNoteCount.value = stats.total;
    _indexedNoteCount.value = stats.indexed;
    _exportRecords.value = recentExports;
  }

  /// 清空导出备份记录流水。
  Future<void> clearExportRecords() async {
    await _db.clearExportRecords();
    if (isClosed) return;
    _exportRecords.clear();
    Get.snackbar('提示', '导出记录已清空', snackPosition: SnackPosition.BOTTOM);
  }

  /// 一键为所有笔记重新计算并写入 768 维语义向量。
  Future<void> rebuildAllEmbeddings() async {
    if (_globalRebuilding.value || _isSwitchingBackend.value) {
      return;
    }

    if (!Get.isRegistered<EmbeddingService>()) {
      Get.snackbar('提示', '语义模型未就绪，请先检查嵌入方案');
      return;
    }
    final service = Get.find<EmbeddingService>();
    if (!service.isAvailable) {
      Get.snackbar('提示', '当前语义模型不可用，无法建立索引');
      return;
    }

    final allNotes = await _db.getAllNotes();
    if (isClosed) return;
    if (allNotes.isEmpty) {
      Get.snackbar('提示', '当前没有可索引的笔记');
      return;
    }

    _globalRebuilding.value = true;
    _cancelRebuildRequested = false;
    int success = 0;
    int failed = 0;
    try {
      for (var i = 0; i < allNotes.length; i++) {
        if (isClosed || _cancelRebuildRequested) break;
        final note = allNotes[i];
        _globalRebuildProgress.value = '正在索引 ${i + 1} / ${allNotes.length}...';
        final text = '${note.title}\n\n${note.content}'.trim();
        if (text.isEmpty) continue;
        try {
          final vector = await service.embed(text);
          final bytes = VectorUtils.encode(vector);
          await _db.updateEmbedding(note.id, bytes, service.backendName);
          success++;
        } catch (_) {
          failed++;
        }
      }
      if (!isClosed && !_cancelRebuildRequested) {
        await refreshIndexStats();
        Get.snackbar(
          '语义索引重建完成',
          failed == 0
              ? '已为全部 $success 篇笔记建立本地语义向量'
              : '成功 $success 篇，失败 $failed 篇',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      _globalRebuilding.value = false;
      _globalRebuildProgress.value = '';
    }
  }

  /// 一键将全部有效笔记汇总导出为 Markdown 合集并唤起分享。
  Future<void> exportAllNotes() async {
    if (_isExportingAll.value) return;
    _isExportingAll.value = true;
    try {
      final notes = await _db.getAllNotes();
      if (isClosed) return;
      if (notes.isEmpty) {
        Get.snackbar('提示', '当前没有可导出的笔记');
        return;
      }
      final allTags = await _db.getAllTags();
      final tagsByNoteId = <int, List<String>>{};
      for (final tag in allTags) {
        tagsByNoteId.putIfAbsent(tag.noteId, () => []).add(tag.name);
      }
      final folders = await _db.getAllFolders();
      final folderMap = {for (final f in folders) f.id: f.name};
      final marks = await _db.getAllNoteMarks();
      final folderNameByNoteId = <int, String>{};
      for (final m in marks) {
        if (m.folderId != null && folderMap.containsKey(m.folderId)) {
          folderNameByNoteId[m.noteId] = folderMap[m.folderId]!;
        }
      }

      final result = await ExportHelper.exportAllNotes(
        notes: notes,
        tagsByNoteId: tagsByNoteId,
        folderNameByNoteId: folderNameByNoteId,
      );
      if (result != null) {
        await _db.addExportRecord(
          exportScope: 'all',
          fileName: result.fileName,
          noteCount: result.noteCount,
          fileSizeBytes: result.fileSizeBytes,
        );
        await refreshIndexStats();
      }
    } catch (_) {
      if (!isClosed) {
        Get.snackbar('导出失败', '无法生成导出文件，请重试');
      }
    } finally {
      if (!isClosed) {
        _isExportingAll.value = false;
      }
    }
  }

  /// 保存 API Key 到安全存储（防抖，并在 API/自动模式下刷新嵌入服务）。
  void saveApiKey(String value) {
    _scheduleCredentialSave(apiKey: value.trim());
  }

  /// 保存 Base URL 到安全存储（防抖，并在 API/自动模式下刷新嵌入服务）。
  void saveBaseUrl(String value) {
    _scheduleCredentialSave(baseUrl: value.trim());
  }

  void _scheduleCredentialSave({String? apiKey, String? baseUrl}) {
    _credentialDebounce?.cancel();
    _credentialDebounce = Timer(const Duration(milliseconds: 500), () async {
      if (apiKey != null) {
        await _secureStorage.setApiKey(apiKey);
      }
      if (baseUrl != null) {
        await _secureStorage.setBaseUrl(baseUrl.isNotEmpty ? baseUrl : null);
      }
      if (isClosed || _globalRebuilding.value) return;
      if (_embeddingBackend.value == EmbeddingBackend.api.value ||
          (_embeddingBackend.value == EmbeddingBackend.auto.value &&
              !_isEmbeddingReady.value)) {
        if (_isSwitchingBackend.value) return;
        _isSwitchingBackend.value = true;
        try {
          await reinitEmbeddingService();
          await refreshIndexStats();
        } finally {
          if (!isClosed) _isSwitchingBackend.value = false;
        }
      }
    });
  }

  /// 保存 LLM 模型名称。
  void saveModelName(String value) {
    _box.write(EmbeddingConstants.keyLlmModelName, value.trim());
  }

  /// 切换嵌入后端方案并重新初始化。
  Future<void> changeEmbeddingBackend(String value) async {
    if (value == _embeddingBackend.value) return;
    if (_globalRebuilding.value) {
      Get.snackbar('提示', '正在重建语义索引，请完成后再切换后端');
      return;
    }
    if (_isSwitchingBackend.value) return;

    _isSwitchingBackend.value = true;
    try {
      _embeddingBackend.value = value;
      _box.write(EmbeddingConstants.keyPreferredBackend, value);
      await reinitEmbeddingService();
      await refreshIndexStats();
    } finally {
      if (!isClosed) {
        _isSwitchingBackend.value = false;
      }
    }
  }

  /// 切换"保存时自动生成标签"开关。
  void toggleAutoTag(bool value) {
    _autoTag.value = value;
    _box.write(EmbeddingConstants.keyAutoTag, value);
  }
}
