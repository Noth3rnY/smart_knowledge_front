import 'package:drift/drift.dart';

/// 本地导出与备份记录表（记录单篇分享与全库 Markdown 合集导出流水）。
@TableIndex(name: 'idx_export_records_time', columns: {#exportedAt})
class ExportRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get exportScope => text()();
  TextColumn get exportFormat =>
      text().withLength(min: 1, max: 20).withDefault(const Constant('markdown'))();
  TextColumn get fileName => text().withLength(min: 1, max: 255)();
  IntColumn get noteCount => integer().withDefault(const Constant(1))();
  IntColumn get fileSizeBytes => integer().withDefault(const Constant(0))();
  DateTimeColumn get exportedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => const [
        "CHECK (export_scope IN ('single', 'all'))",
        'CHECK (note_count >= 1)',
        'CHECK (file_size_bytes >= 0)',
      ];
}
