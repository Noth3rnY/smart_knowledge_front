part of '../app_database.dart';

/// 本地搜索历史数据访问扩展。
extension SearchHistoriesDao on AppDatabase {
  /// 最多保留的搜索历史条数。
  static const int maxHistoryCount = 20;

  /// 记录或更新一条搜索历史（同名查询自动累加频次并刷新最近时间）。
  Future<void> recordSearchHistory({
    required String queryText,
    required String searchMode,
    required int resultCount,
  }) {
    final trimmed = queryText.trim();
    if (trimmed.isEmpty) return Future.value();
    final safeQuery = TextUtils.safeTruncateUtf16(trimmed, 200);
    if (safeQuery.isEmpty) return Future.value();
    final safeMode = searchMode == 'keyword' ? 'keyword' : 'semantic';
    final safeCount = resultCount < 0 ? 0 : resultCount;

    return transaction(() async {
      final existing = await (select(searchHistories)
            ..where((t) => t.queryText.equals(safeQuery)))
          .getSingleOrNull();
      final now = DateTime.now();

      if (existing != null) {
        await (update(searchHistories)..where((t) => t.id.equals(existing.id)))
            .write(
          SearchHistoriesCompanion(
            searchMode: Value(safeMode),
            resultCount: Value(safeCount),
            searchCount: Value(existing.searchCount + 1),
            lastSearchedAt: Value(now),
          ),
        );
      } else {
        await into(searchHistories).insert(
          SearchHistoriesCompanion.insert(
            queryText: safeQuery,
            searchMode: Value(safeMode),
            resultCount: Value(safeCount),
            searchCount: const Value(1),
            lastSearchedAt: Value(now),
            createdAt: Value(now),
          ),
        );
      }

      // 超出上限时清理最早未使用的记录
      final all = await getRecentSearchHistories(limit: maxHistoryCount + 50);
      if (all.length > maxHistoryCount) {
        final obsoleteIds =
            all.sublist(maxHistoryCount).map((e) => e.id).toList();
        await (delete(searchHistories)..where((t) => t.id.isIn(obsoleteIds)))
            .go();
      }
    });
  }

  /// 获取最近搜索历史（按最近搜索时间及自增 ID 倒序，确保同秒写入排序确定）。
  Future<List<SearchHistory>> getRecentSearchHistories({
    int limit = maxHistoryCount,
  }) {
    return (select(searchHistories)
          ..orderBy([
            (t) => OrderingTerm.desc(t.lastSearchedAt),
            (t) => OrderingTerm.desc(t.id),
          ])
          ..limit(limit))
        .get();
  }

  /// 删除单条搜索历史。
  Future<int> deleteSearchHistory(int id) {
    return (delete(searchHistories)..where((t) => t.id.equals(id))).go();
  }

  /// 清空全部搜索历史。
  Future<int> clearSearchHistories() {
    return delete(searchHistories).go();
  }
}
