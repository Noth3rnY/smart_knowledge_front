import 'package:drift/drift.dart';

/// 文件夹分类表（7 字段）。
///
/// 用于将个人笔记按主题归类管理，支持自定义名称、简介、色标、图标与排序。
@TableIndex(name: 'idx_folders_sort', columns: {#sortOrder, #createdAt})
class Folders extends Table {
  /// 文件夹自增主键。
  IntColumn get id => integer().autoIncrement()();

  /// 文件夹名称（唯一、非空，1-50 字符）。
  TextColumn get name => text().withLength(min: 1, max: 50).unique()();

  /// 文件夹简介说明。
  TextColumn get description => text().withDefault(const Constant(''))();

  /// 标识颜色（十六进制色值，如 #6366F1）。
  TextColumn get colorHex => text().withDefault(const Constant('#6366F1'))();

  /// 图标标识名（映射 Lucide 图标）。
  TextColumn get iconName => text().withDefault(const Constant('folder'))();

  /// 排序权重（非负整数，值越小越靠前）。
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// 创建时间。
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => const [
        'CHECK (sort_order >= 0)',
      ];
}
