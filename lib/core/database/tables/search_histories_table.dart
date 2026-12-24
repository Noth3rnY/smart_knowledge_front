import 'package:drift/drift.dart';

/// 本地搜索历史表（支持语义/关键词检索复用、频次统计与快速清理）。
@TableIndex(name: 'idx_search_histories_last_at', columns: {#lastSearchedAt})
class SearchHistories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get queryText => text().withLength(min: 1, max: 200).unique()();
  TextColumn get searchMode =>
      text().withDefault(const Constant('semantic'))();
  IntColumn get resultCount => integer().withDefault(const Constant(0))();
  IntColumn get searchCount => integer().withDefault(const Constant(1))();
  DateTimeColumn get lastSearchedAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => const [
        "CHECK (search_mode IN ('semantic', 'keyword'))",
        'CHECK (result_count >= 0)',
        'CHECK (search_count >= 1)',
      ];
}
