part of '../app_database.dart';

/// 本地导出与备份记录数据访问扩展。
extension ExportRecordsDao on AppDatabase {
  /// 记录一次单篇或全库导出行为。
  Future<int> addExportRecord({
    required String exportScope,
    required String fileName,
    required int noteCount,
    required int fileSizeBytes,
    String exportFormat = 'markdown',
  }) {
    final trimmedName = fileName.trim();
    final safeName = trimmedName.isEmpty
        ? 'export.md'
        : TextUtils.safeTruncateUtf16(trimmedName, 255);
    return into(exportRecords).insert(
      ExportRecordsCompanion.insert(
        exportScope: exportScope,
        exportFormat: Value(exportFormat),
        fileName: safeName,
        noteCount: Value(noteCount < 1 ? 1 : noteCount),
        fileSizeBytes: Value(fileSizeBytes < 0 ? 0 : fileSizeBytes),
        exportedAt: Value(DateTime.now()),
      ),
    );
  }

  /// 获取最近的导出记录（按导出时间及 ID 倒序）。
  Future<List<ExportRecord>> getRecentExportRecords({int limit = 50}) {
    return (select(exportRecords)
          ..orderBy([
            (t) => OrderingTerm.desc(t.exportedAt),
            (t) => OrderingTerm.desc(t.id),
          ])
          ..limit(limit))
        .get();
  }

  /// 统计导出记录总数。
  Future<int> getExportRecordCount() async {
    final countExp = exportRecords.id.count();
    final row =
        await (selectOnly(exportRecords)..addColumns([countExp])).getSingle();
    return row.read(countExp) ?? 0;
  }

  /// 清空全部导出记录。
  Future<int> clearExportRecords() {
    return delete(exportRecords).go();
  }
}
