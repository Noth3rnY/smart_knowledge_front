import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../core/database/app_database.dart';
import '../../core/embedding/embedding_service.dart';
import '../../shared/utils/vector_utils.dart';
import '../../theme/app_theme.dart';

/// 搜索模式。
enum SearchMode {
  /// 空闲（未搜索）。
  idle,

  /// 语义搜索（嵌入向量可用时）。
  semantic,

  /// 关键词搜索（嵌入不可用时的降级模式）。
  keyword,
}

/// 时间筛选范围。
enum TimeFilter {
  /// 不限制。
  none('不限'),

  /// 昨天。
  yesterday('昨天'),

  /// 过去七天。
  week('过去七天'),

  /// 过去三十天。
  month('过去三十天');

  const TimeFilter(this.label);
  final String label;
}

/// 搜索结果条目。
class SearchResult {
  final Note note;
  final double similarity;
  final List<String> tags;

  SearchResult({
    required this.note,
    this.similarity = 0,
    this.tags = const [],
  });
}

/// 搜索控制器——管理搜索输入、防抖、筛选、语义/关键词搜索逻辑。
class NoteSearchController extends GetxController {
  final queryController = TextEditingController();

  final _queryText = ''.obs;
  String get queryText => _queryText.value;

  final _allResults = <SearchResult>[].obs;
  final _filteredResults = <SearchResult>[].obs;
  List<SearchResult> get results => _filteredResults;

  final _isSearching = false.obs;
  bool get isSearching => _isSearching.value;

  final _searchMode = SearchMode.idle.obs;
  SearchMode get searchMode => _searchMode.value;

  final _hasSearched = false.obs;
  bool get hasSearched => _hasSearched.value;

  final _filterExpanded = false.obs;
  bool get filterExpanded => _filterExpanded.value;

  final _timeFilter = TimeFilter.none.obs;
  TimeFilter get timeFilter => _timeFilter.value;

  final _selectedTags = <String>{}.obs;
  Set<String> get selectedTags => _selectedTags;

  final _allTags = <String>[].obs;
  List<String> get allTags => _allTags;

  final _searchHistories = <SearchHistory>[].obs;
  List<SearchHistory> get searchHistories => _searchHistories;

  final _keywordNoticeText = '关键词搜索模式（语义模型未加载）'.obs;
  String get keywordNoticeText => _keywordNoticeText.value;

  Timer? _debounce;
  int _searchSeq = 0;

  AppDatabase get _db => Get.find<AppDatabase>();

  @override
  void onInit() {
    super.onInit();
    _loadAllTags();
    _loadSearchHistories();
  }

  @override
  void onClose() {
    queryController.dispose();
    _debounce?.cancel();
    super.onClose();
  }

  /// 加载所有已有标签供筛选栏使用。
  Future<void> _loadAllTags() async {
    try {
      final tags = await _db.getAllDistinctTags();
      if (!isClosed) {
        _allTags.value = tags;
      }
    } catch (_) {
      if (!isClosed) {
        _allTags.value = [];
      }
    }
  }

  /// 加载最近搜索历史（`search_histories` 表）。
  Future<void> _loadSearchHistories() async {
    try {
      final list = await _db.getRecentSearchHistories();
      if (!isClosed) {
        _searchHistories.value = list;
      }
    } catch (_) {
      if (!isClosed) {
        _searchHistories.clear();
      }
    }
  }

  /// 点击历史词胶囊立即填充并执行搜索。
  Future<void> applyHistoryQuery(String query) async {
    _debounce?.cancel();
    queryController.text = query;
    queryController.selection = TextSelection.collapsed(offset: query.length);
    _queryText.value = query;
    await search(query);
  }

  /// 删除单条搜索历史。
  Future<void> deleteHistory(int id) async {
    await _db.deleteSearchHistory(id);
    await _loadSearchHistories();
  }

  /// 清空全部搜索历史。
  Future<void> clearHistories() async {
    await _db.clearSearchHistories();
    if (!isClosed) {
      _searchHistories.clear();
    }
  }

  /// 切换筛选栏展开/收起。
  void toggleFilter() => _filterExpanded.toggle();

  /// 设置时间筛选（再次点击同一项取消选中）。
  void setTimeFilter(TimeFilter filter) {
    _timeFilter.value = _timeFilter.value == filter ? TimeFilter.none : filter;
    _applyFilters();
  }

  /// 切换标签筛选。
  void toggleTag(String tag) {
    if (_selectedTags.contains(tag)) {
      _selectedTags.remove(tag);
    } else {
      _selectedTags.add(tag);
    }
    _applyFilters();
  }

  /// 应用当前筛选条件到全部结果。
  void _applyFilters() {
    var filtered = _allResults.toList();

    if (_timeFilter.value != TimeFilter.none) {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final cutoff = switch (_timeFilter.value) {
        TimeFilter.yesterday =>
          todayStart.subtract(const Duration(days: 1)),
        TimeFilter.week =>
          todayStart.subtract(const Duration(days: 7)),
        TimeFilter.month =>
          todayStart.subtract(const Duration(days: 30)),
        _ => todayStart,
      };
      filtered = filtered.where((r) {
        final noteDay = DateTime(
          r.note.updatedAt.year,
          r.note.updatedAt.month,
          r.note.updatedAt.day,
        );
        return !noteDay.isBefore(cutoff);
      }).toList();
    }

    // 标签筛选（笔记包含任一选中标签即可）
    if (_selectedTags.isNotEmpty) {
      filtered = filtered
          .where((r) => r.tags.any((t) => _selectedTags.contains(t)))
          .toList();
    }

    _filteredResults.value = filtered;
  }

  /// 在搜索框文本变化时调用，450ms 防抖避免端侧模型高频重复推理。
  void onQueryChanged(String query) {
    _queryText.value = query;
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      _searchSeq++;
      _allResults.clear();
      _filteredResults.clear();
      _searchMode.value = SearchMode.idle;
      _hasSearched.value = false;
      _isSearching.value = false;
      return;
    }
    _debounce = Timer(
      const Duration(milliseconds: 450),
      () => search(query.trim()),
    );
  }

  /// 执行搜索（语义检索优先，未建索引或无语义命中时自动降级/补全关键词搜索）。
  Future<void> search(String query) async {
    if (query.isEmpty) return;

    final seq = ++_searchSeq;
    _isSearching.value = true;
    _hasSearched.value = true;

    try {
      EmbeddingService? embeddingService;
      if (Get.isRegistered<EmbeddingService>()) {
        embeddingService = Get.find<EmbeddingService>();
      }

      if (embeddingService != null && embeddingService.isAvailable) {
        final indexEntries = await _db.getNoteEmbeddingIndex();
        if (seq != _searchSeq || isClosed) return;

        if (indexEntries.isEmpty) {
          _keywordNoticeText.value = '关键词搜索模式（笔记尚未建立语义索引，可到设置页一键重建）';
          await _keywordSearch(query, seq);
        } else {
          await _semanticSearch(query, embeddingService, indexEntries, seq);
        }
      } else {
        _keywordNoticeText.value = '关键词搜索模式（语义模型未加载）';
        await _keywordSearch(query, seq);
      }

      if (seq == _searchSeq &&
          !isClosed &&
          _searchMode.value != SearchMode.idle) {
        final modeStr = _searchMode.value == SearchMode.semantic
            ? 'semantic'
            : 'keyword';
        await _db.recordSearchHistory(
          queryText: query,
          searchMode: modeStr,
          resultCount: _allResults.length,
        );
        await _loadSearchHistories();
      }
    } catch (_) {
      if (seq != _searchSeq || isClosed) return;
      try {
        _keywordNoticeText.value = '关键词搜索模式（语义检索异常，已自动降级）';
        await _keywordSearch(query, seq);
      } catch (_) {
        if (seq != _searchSeq || isClosed) return;
        _allResults.clear();
        _filteredResults.clear();
        _searchMode.value = SearchMode.idle;
      }
    } finally {
      if (seq == _searchSeq && !isClosed) {
        _isSearching.value = false;
      }
    }
  }

  Future<void> _semanticSearch(
    String query,
    EmbeddingService embeddingService,
    List<({int id, Uint8List embedding})> indexEntries,
    int seq,
  ) async {
    final queryVector = await embeddingService.embed(query);
    if (seq != _searchSeq || isClosed) return;

    final threshold = AppTheme.constants.similarityThreshold;
    final topK = AppTheme.constants.topK;

    final rankedHits = await Isolate.run(() {
      final scored = <({int id, double similarity})>[];
      for (final item in indexEntries) {
        try {
          final noteVector = VectorUtils.decodeFloat64(item.embedding);
          if (noteVector.length != queryVector.length) continue;
          final similarity =
              VectorUtils.cosineSimilarity(queryVector, noteVector);
          if (similarity > threshold) {
            scored.add((id: item.id, similarity: similarity));
          }
        } catch (_) {}
      }
      scored.sort((a, b) => b.similarity.compareTo(a.similarity));
      return scored.length > topK ? scored.sublist(0, topK) : scored;
    });
    if (seq != _searchSeq || isClosed) return;

    final fetchedSemantic =
        await _db.getNotesByIds(rankedHits.map((e) => e.id));
    final keywordHits = await _db.searchByKeyword(query);
    final allTags = await _db.getAllTags();
    if (seq != _searchSeq || isClosed) return;

    final noteMap = {for (final n in fetchedSemantic) n.id: n};
    final tagMap = <int, List<String>>{};
    for (final t in allTags) {
      tagMap.putIfAbsent(t.noteId, () => []).add(t.name);
    }

    final scored = <SearchResult>[];
    final matchedIds = <int>{};
    for (final hit in rankedHits) {
      final note = noteMap[hit.id];
      if (note != null) {
        matchedIds.add(note.id);
        scored.add(SearchResult(
          note: note,
          similarity: hit.similarity,
          tags: tagMap[note.id] ?? const [],
        ));
      }
    }

    // 同步补充未建索引笔记的关键词命中，避免新笔记/旧笔记搜不到
    for (final n in keywordHits) {
      if (!matchedIds.contains(n.id)) {
        matchedIds.add(n.id);
        scored.add(SearchResult(
          note: n,
          similarity: 0,
          tags: tagMap[n.id] ?? const [],
        ));
      }
    }

    if (scored.isEmpty) {
      _searchMode.value = SearchMode.semantic;
      _allResults.clear();
      _filteredResults.clear();
      return;
    }

    _searchMode.value = SearchMode.semantic;
    _allResults.value =
        scored.length > topK ? scored.sublist(0, topK) : scored;
    _applyFilters();
  }

  Future<void> _keywordSearch(String query, int seq) async {
    _searchMode.value = SearchMode.keyword;
    final notes = await _db.searchByKeyword(query);
    if (seq != _searchSeq || isClosed) return;
    final allTags = await _db.getAllTags();
    if (seq != _searchSeq || isClosed) return;
    final tagMap = <int, List<String>>{};
    for (final t in allTags) {
      tagMap.putIfAbsent(t.noteId, () => []).add(t.name);
    }
    _allResults.value = notes
        .map((n) => SearchResult(note: n, tags: tagMap[n.id] ?? const []))
        .toList();
    _applyFilters();
  }

  /// 清空搜索结果和输入框（同时取消防抖与在途过期检索）。
  void clear() {
    _debounce?.cancel();
    _searchSeq++;
    _isSearching.value = false;
    queryController.clear();
    _queryText.value = '';
    _allResults.clear();
    _filteredResults.clear();
    _searchMode.value = SearchMode.idle;
    _hasSearched.value = false;
    _timeFilter.value = TimeFilter.none;
    _selectedTags.clear();
    _filterExpanded.value = false;
  }
}
